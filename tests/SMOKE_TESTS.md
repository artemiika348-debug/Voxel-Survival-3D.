# Manual smoke tests

1. Import project in Godot 4.2+; confirm no parse/import errors.
2. Run main scene; verify ground, lake, trees, resource nodes and player appear.
3. Move with WASD, look with mouse, jump and crouch.
4. Aim at a resource node and press E / USE; confirm wood or stone count rises and node disappears when depleted.
5. Gather 8 wood + 4 stone; press CRAFT; confirm campfire count rises.
6. Gather 10 wood, craft a wall only after extending recipe/UI (currently wall inventory is granted by recipe code only through direct call; HUD craft button crafts campfire).
7. Press SAVE, restart; confirm position, needs and inventory restore.
8. Test touch drag and action buttons on Android device.
9. Test quality profiles and ENet host/join after adding a session UI.
