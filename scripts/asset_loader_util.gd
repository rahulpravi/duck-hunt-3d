extends RefCounted
class_name AssetLoaderUtil

## Shared crash-safe loader and AABB geometry normalization helpers for optional `.hdr` and `.glb` assets.


static func load_hdr_texture(res_path: String) -> Texture2D:
	if ResourceLoader.exists(res_path):
		var res := ResourceLoader.load(res_path)
		if res is Texture2D:
			return res as Texture2D

	# Fallback for unimported local files dropped outside Editor import cycle on desktop.
	if OS.get_name() in ["Windows", "macOS", "Linux"] and FileAccess.file_exists(res_path):
		var abs_path := ProjectSettings.globalize_path(res_path)
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)

	return null


static func instantiate_glb(res_path: String) -> Node3D:
	if ResourceLoader.exists(res_path):
		var packed := ResourceLoader.load(res_path) as PackedScene
		if packed != null:
			var inst := packed.instantiate()
			if inst is Node3D:
				return inst as Node3D
			if inst != null:
				inst.queue_free()

	# Fallback via GLTFDocument if `.glb` was placed directly on disk without pre-importing.
	if OS.get_name() in ["Windows", "macOS", "Linux"] and FileAccess.file_exists(res_path):
		var abs_path := ProjectSettings.globalize_path(res_path)
		var gltf_doc := GLTFDocument.new()
		var gltf_state := GLTFState.new()
		if gltf_doc.append_from_file(abs_path, gltf_state) == OK:
			var scene := gltf_doc.generate_scene(gltf_state)
			if scene is Node3D:
				return scene as Node3D
			if scene != null:
				scene.queue_free()

	return null


## Computes combined AABB of all meshes under `root_node` in `root_node`'s parent-compatible local space.
static func compute_local_aabb(root_node: Node3D) -> AABB:
	return _accum_child_aabb(root_node, Transform3D.IDENTITY)


## Computes a descendant node's combined AABB expressed inside `ancestor`'s local coordinate space.
static func compute_descendant_aabb_in_ancestor(ancestor: Node, descendant: Node) -> AABB:
	var xf := Transform3D.IDENTITY
	var cur := descendant
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	if cur != ancestor:
		return compute_local_aabb(descendant as Node3D) if descendant is Node3D else AABB()
	return _accum_child_aabb(descendant, xf, true)


static func _accum_child_aabb(node: Node, ancestor_xf: Transform3D, skip_self_xf: bool = false) -> AABB:
	var xf := ancestor_xf
	if not skip_self_xf and node is Node3D:
		xf = ancestor_xf * (node as Node3D).transform

	var combined := AABB()
	var has_box := false

	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var box := mi.mesh.get_aabb()
			var corners := [
				box.position,
				box.position + Vector3(box.size.x, 0.0, 0.0),
				box.position + Vector3(0.0, box.size.y, 0.0),
				box.position + Vector3(0.0, 0.0, box.size.z),
				box.position + Vector3(box.size.x, box.size.y, 0.0),
				box.position + Vector3(box.size.x, 0.0, box.size.z),
				box.position + Vector3(0.0, box.size.y, box.size.z),
				box.position + box.size,
			]
			for c in corners:
				var p: Vector3 = xf * c
				if not has_box:
					combined = AABB(p, Vector3.ZERO)
					has_box = true
				else:
					combined = combined.expand(p)

	for child in node.get_children():
		var child_box := _accum_child_aabb(child, xf, false)
		if child_box.size != Vector3.ZERO or child_box.position != Vector3.ZERO:
			if not has_box:
				combined = child_box
				has_box = true
			else:
				combined = combined.merge(child_box)

	return combined


## Returns `true` if descendant transform relative to `ancestor` is needed; returns point in ancestor space.
static func bone_origin_in_ancestor(ancestor: Node, sk: Skeleton3D, bone_idx: int) -> Vector3:
	var xf := Transform3D.IDENTITY
	var cur: Node = sk
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf * sk.get_bone_global_pose(bone_idx).origin


## Returns `{"player": AnimationPlayer, "name": StringName}` for the best matching animation inside `root_node`.
static func find_animation(root_node: Node, preferred_keywords: PackedStringArray, allow_any_non_reset: bool = false) -> Dictionary:
	var players: Array[Node] = root_node.find_children("*", "AnimationPlayer", true, false)
	if root_node is AnimationPlayer:
		players.push_front(root_node)

	for p_node in players:
		var ap := p_node as AnimationPlayer
		if ap == null:
			continue
		var anim_list := ap.get_animation_list()
		for kw in preferred_keywords:
			for anim_name in anim_list:
				if str(anim_name).to_lower().contains(kw.to_lower()):
					return {"player": ap, "name": StringName(anim_name)}

	if allow_any_non_reset:
		for p_node in players:
			var ap := p_node as AnimationPlayer
			if ap == null:
				continue
			for anim_name in ap.get_animation_list():
				if str(anim_name).to_upper() != "RESET":
					return {"player": ap, "name": StringName(anim_name)}

	return {}
