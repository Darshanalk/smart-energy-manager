// Smart Energy Manager frontend.
const API_URL = "https://smart-energy-manager-25547.containers.snapdeploy.app/api/optimize";
const BACKEND_HEALTH_URL = "https://smart-energy-manager-25547.containers.snapdeploy.app/health";

const appliances = [
{name:"Fridge",priority:1,icon:"❄️",watts:300},
{name:"Rice cooker",priority:1,icon:"🍚",watts:700},
{name:"Wifi router",priority:1,icon:"📶",watts:15},
{name:"CCTV system",priority:1,icon:"📹",watts:30},
{name:"Led lights",priority:2,icon:"💡",watts:10},
{name:"Ceiling fan",priority:2,icon:"🌀",watts:75},
{name:"Laptop",priority:2,icon:"💻",watts:65},
{name:"Mobile charging",priority:2,icon:"🔋",watts:15},
{name:"Electric car",priority:2,icon:"🚗",watts:3000},
{name:"Television",priority:3,icon:"📺",watts:100},
{name:"Washing machine",priority:3,icon:"🧺",watts:500},
{name:"Iron",priority:3,icon:"♨️",watts:1000},
{name:"Microwave oven",priority:3,icon:"🍲",watts:1200},
{name:"Blender",priority:3,icon:"🥤",watts:300},
{name:"Hair dryer",priority:3,icon:"💨",watts:1200},
{name:"Air conditioner",priority:3,icon:"❄",watts:1800},
{name:"Electric kettle",priority:3,icon:"🫖",watts:1500},
{name:"Water heater",priority:3,icon:"🚿",watts:2000},
{name:"Vacuum cleaner",priority:3,icon:"🧹",watts:800},
{name:"Water pump",priority:3,icon:"🚰",watts:750}
];

const applianceList=document.getElementById("appliance-list");
const calculateButton=document.getElementById("calculate-button");
const errorMessage=document.getElementById("error-message");
const connectionStatus=document.getElementById("connection-status");
const connectionMessage=document.getElementById("connection-message");
const resultsSection=document.getElementById("results-section");

function renderAppliances(){
  applianceList.innerHTML="";
  appliances.forEach((appliance,index)=>{
    const card=document.createElement("article");
    card.className="appliance-card";
    card.dataset.index=index;
    card.innerHTML='<div class="appliance-top"><span class="appliance-icon">'+appliance.icon+'</span><span>Priority '+appliance.priority+'</span></div><p class="appliance-name"></p><label class="watt-label" for="watts-'+index+'">Power consumption (W)</label><input class="watt-input" id="watts-'+index+'" type="number" min="1" step="1" value="'+appliance.watts+'"><label class="select-row" for="select-'+index+'"><input type="checkbox" id="select-'+index+'"><span>Select appliance</span></label>';
    card.querySelector(".appliance-name").textContent=appliance.name;
    const checkbox=card.querySelector('input[type="checkbox"]');
    checkbox.addEventListener("change",()=>{card.classList.toggle("selected",checkbox.checked);updateSummary();});
    card.querySelector('input[type="number"]').addEventListener("input",updateSummary);
    applianceList.appendChild(card);
  });
  updateSummary();
}
function getSelected(){
  const selected=[];
  appliances.forEach((appliance,index)=>{
    if(document.getElementById("select-"+index).checked){
      selected.push({name:appliance.name,watts:Number(document.getElementById("watts-"+index).value)});
    }
  });
  return selected;
}
function updateSummary(){
  const selected=getSelected();
  const total=selected.reduce((sum,item)=>sum+(Number(item.watts)||0),0);
  document.getElementById("selected-total").textContent=total.toLocaleString();
  document.getElementById("selected-count").textContent=selected.length+" appliance"+(selected.length===1?"":"s")+" selected";
}
function showError(message){errorMessage.textContent=message;errorMessage.hidden=false;}
function hideError(){errorMessage.hidden=true;errorMessage.textContent="";}
function showConnectionStatus(message){connectionMessage.textContent=message;connectionStatus.hidden=false;}
function hideConnectionStatus(){connectionStatus.hidden=true;connectionMessage.textContent="";}
function showWakeHelp(message){
  showConnectionStatus(message+" Open the backend health page in a new tab. Wait until it displays status: ok, then return here and click Optimize energy again.");
  document.getElementById("wake-server-link").hidden=false;
}
function renderList(id,items,emptyText){
  const list=document.getElementById(id);list.innerHTML="";
  if(!Array.isArray(items)||items.length===0){const li=document.createElement("li");li.className="empty-result";li.textContent=emptyText;list.appendChild(li);return;}
  items.forEach(item=>{const li=document.createElement("li");const name=document.createElement("span");const watts=document.createElement("span");name.textContent=item.name;watts.className="watts";watts.textContent=Number(item.watts).toLocaleString()+" W";li.append(name,watts);list.appendChild(li);});
}
function displayResults(data){
  document.getElementById("mode-value").textContent=data.mode==="peak"?"PEAK":"NORMAL";
  document.getElementById("mode-note").textContent="Sri Lanka time · backend result";
  document.getElementById("limit-value").textContent=Number(data.limit).toLocaleString();
  document.getElementById("original-total").textContent=Number(data.original_total).toLocaleString();
  document.getElementById("final-total").textContent=Number(data.final_total).toLocaleString();
  document.getElementById("result-limit").textContent=Number(data.limit).toLocaleString();
  const safe=data.status==="safe";const pill=document.getElementById("status-pill");
  pill.textContent=safe?"✓ WITHIN POWER LIMIT":"OVER POWER LIMIT";pill.classList.toggle("warning",!safe);
  renderList("running-list",data.running,"No appliances in the running list.");
  renderList("turned-off-list",data.turned_off,"No appliances need to be turned off.");
  resultsSection.hidden=false;resultsSection.scrollIntoView({behavior:"smooth",block:"start"});
}
async function optimizeEnergy(){
  hideError();hideConnectionStatus();
  const selected=getSelected();
  if(selected.length===0){showError("Please select at least one appliance.");return;}
  const invalid=selected.find(item=>!Number.isFinite(item.watts)||item.watts<=0);
  if(invalid){showError("Enter a wattage greater than zero for "+invalid.name+".");return;}
  calculateButton.disabled=true;calculateButton.textContent="Connecting…";
  showConnectionStatus("Checking the Prolog server…");
  try{
    const response=await fetch(API_URL,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({appliances:selected})});
    if(response.status===503){
      showWakeHelp("Your SnapDeploy backend is sleeping.");
      return;
    }
    if(!response.ok)throw new Error("Backend returned HTTP "+response.status);
    const data=await response.json();
    hideConnectionStatus();
    displayResults(data);
  }catch(error){
    if(error instanceof TypeError || /Failed to fetch|NetworkError/i.test(error.message)){
      showWakeHelp("The Prolog server could not be reached. It may be sleeping, or there may be a network/CORS issue.");
    }else{
      hideConnectionStatus();
      showError("The optimization request failed. "+error.message);
    }
  }finally{
    calculateButton.disabled=false;calculateButton.textContent="Optimize energy →";
  }
}
function clearSelection(){
  appliances.forEach((appliance,index)=>{document.getElementById("select-"+index).checked=false;document.getElementById("watts-"+index).value=appliance.watts;document.querySelector('[data-index="'+index+'"]').classList.remove("selected");});
  resultsSection.hidden=true;hideError();hideConnectionStatus();updateSummary();
}
function updateLocalModePreview(){
  const parts=new Intl.DateTimeFormat("en-GB",{timeZone:"Asia/Colombo",hour:"2-digit",minute:"2-digit",hourCycle:"h23"}).formatToParts(new Date());
  const hour=Number(parts.find(part=>part.type==="hour").value);const minute=Number(parts.find(part=>part.type==="minute").value);const now=hour+minute/60;const peak=now>=18.5&&now<=22.5;
  document.getElementById("mode-value").textContent=peak?"PEAK":"NORMAL";
  document.getElementById("mode-note").textContent="Sri Lanka time · preview";
  document.getElementById("limit-value").textContent=peak?"2,000":"6,900";
}
document.getElementById("clear-button").addEventListener("click",clearSelection);
calculateButton.addEventListener("click",optimizeEnergy);
renderAppliances();updateLocalModePreview();
