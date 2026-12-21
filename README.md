# MOBILE SURVIVAL

A mobile-first 3D survival prototype built with Godot 4.4 and GDScript.

## Current playable foundation

- Third-person character controller with touch movement and camera look.
- Procedurally placed forest, harvestable trees and stone nodes, water area, and ruins.
- Survival stats: health, hunger, thirst, and stamina.
- Resource inventory, simple recipes, wall placement, berry food item.
- Day/night lighting cycle and local JSON save with periodic autosave.
- Five performance profiles: LOW, MEDIUM, HIGH, ULTRA, EXTREME.
- Android ARM64 debug APK export through GitHub Actions.

## Open in Godot

1. Install Godot 4.4.1 Standard.
2. Import this repository's `project.godot`.
3. Open and run `scenes/main.tscn`.

Desktop controls: WASD to move, Space to jump, E to interact. On Android, the HUD provides touch controls and the right side of the screen controls the camera.

## Android build

Open the repository's Actions tab and run **Build MOBILE SURVIVAL Android APK**. Download the `MOBILE-SURVIVAL-Android-APK` artifact from a successful run.

The workflow creates a debug-signed APK for testing. A release build requires a private release keystore and secure signing secrets.

## Scope

This repository is a playable prototype foundation, not a finished commercial Rust-scale game. It does not yet include authoritative dedicated servers, anti-cheat, persistent multiplayer worlds, advanced character animation, purchased art assets, or production-ready combat.
