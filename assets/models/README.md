# Optional `.glb` Model Drop-In Guide

Drop Sketchfab or Blender `.glb` files in this folder to automatically replace the built-in procedural meshes at runtime with automatic bounding-box scale normalization:

- `res://assets/models/shotgun.glb` — First-person shotgun (auto-oriented along `-Z`, normalized to `0.85m` length, muzzle flash aligned to barrel tip, plays embedded reload animation or smooth procedural break-reload motion).
- `res://assets/models/duck.glb` — Flying duck (normalized to `0.90m` wingspan, auto-plays first looping flight animation from embedded `AnimationPlayer`, or binds `LeftWingPivot`/`RightWingPivot`).
- `res://assets/models/boat.glb` — Player hunting boat (normalized to `4.2m` hull length resting in the water under the camera).
- `res://assets/models/hut.glb` — Left mid-ground stilt shack (`~7.5m` normalized footprint).
- `res://assets/models/tree.glb` — Distant shoreline trees (`~10m` tall scattered along the far bank).

*(Note: Do not place a `.gdignore` file in this directory, as `.gdignore` prevents Godot 4 from importing dropped `.glb` files.)*
