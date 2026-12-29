# Bangladesh Bus Simulator

An original Godot 4 Bangladesh-focused 3D bus simulator prototype.

## Current repository features
- Godot 4 project with a starter 3D bus scene and keyboard driving.
- Runtime Android touch HUD: steering, accelerator, brake, speed, weather, GPS status and garage paint controls.
- Basic bus exterior detailing: side/front glass and wheels.
- Day/night lighting and weather presets: clear, cloudy, rain, fog and storm.
- Passenger count with a 40-seat capacity and fare collection foundation.
- Low-poly roadside passenger placeholders.
- Randomized Bangladesh-style traffic prototypes: CNG auto, rickshaw, motorcycle, private car, pickup, truck, local bus and coach bus.
- Four graphics presets (Low/Medium/High/Ultra) with frame-rate, render-scale, MSAA and shadow adjustments.
- Bangladesh intercity route-selection catalog prototype; actual map scenes and road datasets remain to be built.
- GPS waypoint tracking prototype.
- Garage manager with bus selection data and paint customization.
- Bangladesh divisions and 64-district reference list.
- OSM GeoJSON road-line loader prototype and map data preparation guide.
- Helper session memory: starts fresh per game launch; app pause/resume retains memory for up to 300 seconds; longer absence clears it.
- GitHub Actions headless Godot validation workflow.

## Controls
- W / Up: accelerate
- S / Down: brake
- A / Left and D / Right: steer
- M: cycle weather
- H: horn placeholder
- P: collect current passenger fares
- G: cycle garage paint (desktop)
- Android: on-screen steering, accelerator, brake, weather and garage paint buttons

## Map status — important
A full, geographically accurate Bangladesh 3D map is **not included yet**. The district JSON is a name reference list, not district polygons or connected roads. The OSM GeoJSON loader is a foundation and requires a prepared `data/bangladesh_roads.geojson` dataset. See [docs/REAL_MAP_PIPELINE.md](docs/REAL_MAP_PIPELINE.md). Do not describe the current prototype as a complete all-district map.

## Remaining work before a complete release
- Acquire and attribute verified open geospatial data for all Bangladesh districts.
- Build connected road graph, district boundaries, terrain, rivers, bridges, ferries, towns, terminals and streaming map tiles.
- Replace primitive bus and passenger placeholders with detailed, optimized 3D models, interiors and animations.
- Upgrade prototype traffic to full lane-following, overtaking, signals, collision avoidance and road rules.
- Build actual selectable district map scenes and connect all routes using verified road graph data.
- Implement online multiplayer server, rooms, player synchronization, matchmaking and anti-cheat; no online multiplayer is currently implemented.
- Implement GPS route planning over a real road graph, route stops and destination arrival.
- Complete garage inventory, upgrades, livery editor and persistence.
- Add engine, horn, ambience, rain and traffic audio; real rain particles and wet-road effects.
- Add gameplay progression, ticketing, fuel, missions, complete graphics/audio/accessibility settings and persistence.
- Add a production mod browser/validator and supported mod loaders; current import is only file staging.
- Run Godot validation, fix all reported errors, export Android APK and test on physical devices.

## Build and verification status
GitHub Actions now has a headless Godot validation workflow. A green run is required before calling the project parse-validated. No successful Android APK export or full gameplay test is claimed yet.
