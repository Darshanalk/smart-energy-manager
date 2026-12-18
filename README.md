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

## Notes

- The backend calculates time using Sri Lanka's UTC+05:30 offset.
- Appliance wattages are user-provided estimates; actual power use varies.
- This tool is for energy planning and is not a substitute for electrical safety advice.
- The API currently enables cross-origin requests for a public demo. Restrict allowed origins before production use.
