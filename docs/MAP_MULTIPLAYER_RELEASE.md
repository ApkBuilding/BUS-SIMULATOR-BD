# Bangladesh road data and multiplayer setup

## Real road data
Run **Build Bangladesh road map pack** in GitHub Actions. It downloads the public Geofabrik Bangladesh OpenStreetMap extract, filters highway features and exports a GeoJSON road pack as a workflow artifact. The source extract is about 340 MB and is not committed to Git. OSM-derived data is under ODbL 1.0; keep the included attribution with any redistributed map pack.

The current Godot loader is still a prototype renderer, not a national streaming map engine. Large GeoJSON files must be tiled/simplified and converted to collision/navigation chunks before mobile release.

## Multiplayer server
The Node.js WebSocket server is in `multiplayer/`. A Render Blueprint is supplied in `render.yaml`. Deploy the service on Render, then set the game's `MultiplayerManager.server_url` to its secure `wss://` URL. This initial server supports rooms and basic position relay only. It is not production anti-cheat, persistent accounts, matchmaking, interpolation, or full multiplayer gameplay.

## Android release
The project currently has no verified signed production APK. A debug APK requires a configured Android export template and SDK/Java toolchain. Run the Android export workflow after configuring the Godot Android export template; inspect the workflow artifact and install-test it on target devices before release.
