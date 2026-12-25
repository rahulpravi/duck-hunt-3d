# Optional Sky HDRI Drop-In

Drop a Poly Haven equirectangular `.hdr` (or `.exr`) sky map here named:

- `res://assets/hdri/dawn.hdr`

When present, `DuckSpawner` automatically loads it at startup into a balanced `PanoramaSkyMaterial` (`energy_multiplier = 0.65`) without washing out the lake or center crosshair. When absent, the built-in procedural twilight/dawn shader runs with zero dependencies.

*(Note: Keep this folder free of `.gdignore` so Godot 4 automatically imports files you drop in.)*
