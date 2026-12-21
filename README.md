# MOBILE SURVIVAL

An original Godot 4 mobile survival sandbox starter project. No Rust code or protected Rust assets are used.

## Current playable slice
- Procedural 220m terrain arena, forest props, resource nodes, lake and simple abandoned structures.
- Third-person character controller, keyboard fallback, touch camera look, jump and crouch.
- Harvestable wood and stone nodes; inventory counters.
- Crafting recipes for campfire, wall and stone axe; placeable wall.
- Hunger, thirst and health drain; local JSON save/load.
- Day/night directional light cycle, procedural sky, SSAO and glow baseline.
- Quality profile data (LOW through EXTREME) and ENet client/host transport scaffold.

## Requirements
- Godot **4.2+** (4.x recommended).
- Android export templates matching your Godot version.
- Android SDK/JDK configured in Editor Settings for APK export.

## Run on desktop
1. Install Godot 4.2 or newer.
2. Import this folder (`project.godot`).
3. Press F6/F5 or Run Project.
4. WASD moves, mouse looks, Space jumps, E harvests the node in front of you. Use the on-screen buttons for actions.
5. SAVE writes `user://survival_save.json`; the game loads it on next launch.

## Android APK
1. Install matching Godot export templates.
2. Install Android Studio / Android SDK and a compatible JDK (follow the Godot Android export docs for your Godot version).
3. In Godot: Editor > Editor Settings > Export > Android, set SDK/JDK paths.
4. Project > Export > Add… > Android. Set package name (for example `com.studio.mobilesurvival`), version and orientation.
5. For local testing, configure a debug keystore through the export preset. For release, create and protect your own signing key; never commit it.
6. Export APK, install with `adb install -r path/to/mobile-survival.apk`.

## Controls
- Desktop: WASD, mouse, Space, E.
- Touch: drag the right side to look; use HUD buttons for jump, crouch, use, craft, build, save and bag.
- The current HUD is a functional touch-action panel. A left-side drag joystick drives movement; right-side drag rotates the camera. A fully configurable control layout and sensitivity menu remain follow-up work.

## Architecture
- `scripts/core`: bootstrap, save/load, quality settings.
- `scripts/player`: movement, needs, inventory, crafting and placement.
- `scripts/world`: procedural world and harvestable resource nodes.
- `scripts/ui`: runtime HUD.
- `scripts/network`: ENet transport seam.
- `scenes`: entry scene.

## Multiplayer status
`NetworkSession` provides ENet host/join/disconnect entry points. This is not yet a production multiplayer game: there is no authoritative dedicated server, account system, replication schema, anti-cheat, matchmaking, friends/teams/chat or server-side persistence. Do not expose a public server until authoritative validation and security are implemented.

## Graphics reality and roadmap
The project starts with procedural materials and geometry so it imports without paid or third-party assets. The five quality profiles define intended budgets, not a claim that the current art is AAA. True high-end PBR assets, authored terrain/biomes, animated rigs, volumetric weather, water reflections, advanced LOD/occlusion and device-specific dynamic resolution need dedicated art and profiling passes. Mobile renderer uses Compatibility for broad Android reach; a Forward+ desktop showcase renderer can be added separately. ULTRA should only be enabled after measuring target devices.

## Validation
The project was source-checked for structure and packaged. A Godot executable was not available in the build environment, so an actual editor import, runtime playtest and APK build could not be performed here. Validate in Godot 4.2+ before release.

## License
Original project source. Add your own license before public distribution if desired. No third-party game assets included.
