# Bangladesh Bus Simulator

An original Godot 4 project for a Bangladesh-focused 3D bus driving game.

## Implemented in this repository
- Godot 4 project and starter 3D bus scene.
- Keyboard driving: W/Up accelerate, S/Down brake, A/Left and D/Right steer.
- Runtime-built Android touch HUD with steering, accelerator, brake, speed and status display.
- Weather presets (clear, cloudy, rain, fog, storm), automatic cycling and a HUD weather button.
- Day/night lighting cycle.
- Passenger count and fare collection foundation (P key).
- Helper session memory: session starts fresh on game launch; app pause/resume retains data for up to 300 seconds; longer absence clears it.
- Bangladesh divisions and 64 district reference list.
- Starter road markings and roadside vegetation for a local prototype scene.

## Controls
- W / Up: accelerate
- S / Down: brake
- A / Left and D / Right: steer
- M: cycle weather
- H: horn placeholder
- P: collect current passenger fares

## Important scope status
This is still a playable prototype foundation, not a completed 100% simulator. The local road and roadside objects are illustrative only. The 64-district JSON is a reference list, not a geographically accurate Bangladesh map. A complete map requires licensed/open geospatial road, river and boundary datasets, conversion into optimized 3D tiles, and extensive asset work. Detailed bus models/interiors, passenger and traffic AI, route GPS, terminals, ferry/bridge gameplay, sounds, fuel/garage/customization, save system and final Android export/testing remain outstanding.

No APK build or Godot editor validation is claimed by this README.