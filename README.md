# THE DARK MAZE
## Episode 1 — The Abandoned Hospital

An offline, first-person 3D horror maze prototype for Android, built with Godot 4.

### Current prototype
- First-person movement and mouse-look (keyboard/mouse for desktop testing)
- Flashlight toggle
- Lightweight procedural hospital corridor with branching side rooms
- Simple interactable exit door
- Mobile renderer configuration
- No network connection or online services

### Requirements
- Godot 4.3 or newer
- Renderer: Mobile
- Android export templates only when you are ready to build an APK

### Run
1. Extract this archive.
2. Open the extracted `THE-DARK-MAZE/project.godot` in Godot.
3. Press F6/F5 or click Run Project.
4. Desktop controls: WASD move, mouse look, F flashlight, E interact, Esc release mouse.

### Android performance notes
This is a lightweight starting point, not a verified performance guarantee. Test on the target 2 GB RAM phone. The scene uses primitive geometry and a limited number of lights; avoid adding many real-time shadows, high-resolution textures, or large simultaneous scenes.

### Planned next steps
1. Add touch joystick and on-screen buttons.
2. Add keys, locked doors, and puzzles.
3. Add monster AI and hiding spots.
4. Add checkpoints, save system, and episode ending.
5. Profile and export an Android APK.
