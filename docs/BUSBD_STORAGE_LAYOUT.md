# BUSBD Android storage layout

The in-game importer copies selected files into the game's private storage:

- `user://BUSBD/Mods/` — ZIP, PAK and PCK mod packages.
- `user://BUSBD/OBB_Import/` — selected OBB files staged for inspection/import.

This is an initial import/staging workflow. It does not yet install or mount arbitrary third-party mod formats; each mod type needs a dedicated loader and validation.

## Android shared storage target

The intended user-visible layout is:

```
Internal storage/
└── BUSBD/
    ├── Mods/
    ├── Skins/
    ├── Buses/
    └── OBB_Import/
Android/obb/
└── com.bussbd/
```

Android 11 and newer restrict ordinary apps from directly creating or writing arbitrary files inside `Android/obb`. The game must use Android's supported storage APIs / system document picker where permitted, or package its own expansion data as part of a properly configured Android build. The current Godot prototype does not claim to create `Android/obb/com.bussbd` or install OBB data automatically.

For a production Android build, set the application ID to `com.bussbd` in the Android export/build configuration and implement a native Storage Access Framework bridge for user-selected shared files. Never request broad storage access just to bypass Android's protected OBB directory.
