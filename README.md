# Smart Energy Manager

A responsive web application for household energy planning, powered by **SWI-Prolog**. Select appliances, enter their wattage, and receive a recommendation about which appliances to keep running or turn off to stay within the configured power limit.

## Features

- 20 household appliances grouped into three priority levels.
- Select appliances and edit their wattage values.
- Peak and normal modes based on Sri Lankan local time.
- Peak limit: **2,000 W** (6:30 PM–10:30 PM).
- Normal limit: **6,900 W**.
- Prolog optimization removes lower-priority appliances first until the load is within the limit.
- Responsive dashboard for desktop and mobile.

## Technology

- HTML, CSS and JavaScript — frontend.
- SWI-Prolog — energy rules and optimization.
- SWI-Prolog HTTP libraries — JSON API.
- Docker — backend packaging.
- GitHub Pages — static frontend hosting.
- Render — backend hosting.

## Project structure

```text
smart-energy-manager/
├── index.html
├── style.css
├── script.js
├── backend/
│   ├── energy_manager.pl
│   └── server.pl
├── Dockerfile
├── .gitignore
└── README.md
```

## Run the backend locally

1. Install [SWI-Prolog](https://www.swi-prolog.org/Download.html).
2. Open a terminal in the `backend` folder.
3. Run:

```bash
swipl -q -s server.pl
```

The API listens on `http://localhost:8080` by default.

## API

**POST** `/api/optimize`

Example JSON request:

```json
{
  "appliances": [
    {"name": "Fridge", "watts": 300},
    {"name": "Rice cooker", "watts": 1000},
    {"name": "Air conditioner", "watts": 1800}
  ]
}
```

The response contains the mode, power limit, original and recommended load, status, running appliances and appliances to turn off.

## Deploy the backend on Render

1. Connect this GitHub repository to Render.
2. Create a **Web Service** and select **Docker** as the runtime.
3. Leave the root directory blank so Render uses the root `Dockerfile`.
4. Select an available instance plan and deploy.
5. Copy the deployed service URL.

Free services may sleep after inactivity and take time to wake. Plan availability and usage limits can change.

## Connect the frontend to the backend

Open `script.js` and replace the placeholder API URL:

```javascript
const API_URL = "https://YOUR-RENDER-URL.onrender.com/api/optimize";
```

Use your actual Render service URL.

## Publish with GitHub Pages

1. Open repository **Settings → Pages**.
2. Choose **Deploy from a branch**.
3. Select branch `main` and folder `/(root)`.
4. Save and wait for deployment.

GitHub Pages hosts the static frontend. The Prolog API must run separately on a backend host.

## Notes

- The backend calculates time using Sri Lanka's UTC+05:30 offset.
- Appliance wattages are user-provided estimates; actual power use varies.
- This tool is for energy planning and is not a substitute for electrical safety advice.
- The API currently enables cross-origin requests for a public demo. Restrict allowed origins before production use.
