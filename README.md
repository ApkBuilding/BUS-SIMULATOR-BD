# BUS SIMULATOR BD

An original Bangladesh-themed bus simulation project.

## Current development status

This repository was created empty. The first source commit adds the helper-session core and its integration notes. The full 3D driving game, bus assets, maps, audio, traffic, and platform build pipeline are not implemented yet.

## Helper session rule

- Background/pause and return within 5 minutes: keep the current in-memory helper session.
- Return after more than 5 minutes: clear the helper session and start fresh.
- Fully restarting/reloading the game: start a fresh session.
- The helper does not write session memory to persistent storage.

The five-minute rule is based on elapsed wall-clock time while the game is not active, not on a repeating five-minute deletion timer during normal play.

## Integration

Import `HelperSession` from `src/helper-memory.js`. Call `pause()` when the game is backgrounded and `resume()` when it becomes active again. Call `reset()` when starting a new game.

## Planned game systems

- Original 3D Bangladeshi bus and cabin
- Touch steering, accelerator, brake, gear, horn, lights, and camera controls
- Roads, terminals, stops, traffic, passengers, routes, and scenery
- Day/night and weather
- Bus helper with voice/text commands and session memory
- Android and desktop support (engine/platform decision pending)
