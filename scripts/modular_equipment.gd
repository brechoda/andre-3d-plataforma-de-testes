extends Node3D
class_name ModularEquipment

## Equipamento modular por slots. Os presets abaixo são uma primeira troca visual
## sem substituir o personagem; peças 3D separadas podem ser registradas depois.

const ARMOR_PRESETS := ["leather", "steel", "shadow", "gold", "forest", "crimson"]
var _equipped: Dictionary = {}
var _original_surface_materials: Dictionary = {}

func cycle_armor() -> String:
	var current := get_armor_preset()
	var index := ARMOR_PRESETS.find(current)
	var next_index := (index + 1) % ARMOR_PRESETS.size()
	set_armor_preset(ARMOR_PRESETS[next_index])
	return ARMOR_PRESETS[next_index]

func get_armor_preset() -> String:
	return String(_equipped.get("armor", "leather"))

func set_armor_preset(preset: String) -> void:
	if not ARMOR_PRESETS.has(preset):
		preset = "leather"
	_equipped["armor"] = preset
	_apply_armor_materials(preset)

func equip(slot: String, item_name: String) -> void:
	_equipped[slot] = item_name
	_refresh_slot(slot)

func get_equipped(slot: String) -> String:
	return String(_equipped.get(slot, ""))

func unequip(slot: String) -> void:
	_equipped.erase(slot)
	_refresh_slot(slot)

func register_item(slot: String, item_name: String, node: Node3D) -> void:
	if node == null:
		return
	node.set_meta("equipment_slot", slot)
	node.set_meta("equipment_item", item_name)
	node.add_to_group("equipment_%s" % slot)
	_refresh_slot(slot)

func _refresh_slot(slot: String) -> void:
	var selected := String(_equipped.get(slot, ""))
	var group_name := "equipment_%s" % slot
	for item: Node in get_tree().get_nodes_in_group(group_name):
		if not item is Node3D:
			continue
		var item_name := String(item.get_meta("equipment_item", item.name))
		item.visible = selected.is_empty() or item_name == selected

func _apply_armor_materials(preset: String) -> void:
	var visual := _find_character_visual()
	if visual == null:
		return
	for node in _mesh_nodes(visual):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		for surface in range(mesh_instance.mesh.get_surface_count()):
			var key := "%s:%d" % [mesh_instance.get_path(), surface]
			if not _original_surface_materials.has(key):
				var source: Material = mesh_instance.get_surface_override_material(surface)
				if source == null:
					source = mesh_instance.mesh.surface_get_material(surface)
				_original_surface_materials[key] = source
			var original := _original_surface_materials[key] as Material
			if preset == "leather":
				mesh_instance.set_surface_override_material(surface, original)
				continue
			if original == null or not (original is StandardMaterial3D):
				continue
			var tinted := original.duplicate() as StandardMaterial3D
			var tint := _armor_tint(preset)
			tinted.albedo_color = tinted.albedo_color * tint
			tinted.metallic = 0.48 if preset in ["steel", "gold"] else 0.18
			tinted.roughness = 0.42 if preset in ["steel", "gold"] else 0.68
			mesh_instance.set_surface_override_material(surface, tinted)

func _armor_tint(preset: String) -> Color:
	match preset:
		"steel":
			return Color(0.72, 0.78, 0.86)
		"shadow":
			return Color(0.34, 0.24, 0.42)
		"gold":
			return Color(1.0, 0.66, 0.18)
		"forest":
			return Color(0.25, 0.58, 0.30)
		"crimson":
			return Color(0.78, 0.16, 0.18)
		_:
			return Color.WHITE

func _find_character_visual() -> Node3D:
	var owner_node := get_parent()
	if owner_node == null:
		return null
	for child in owner_node.get_children():
		if child is Node3D and String(child.name).ends_with("Visual"):
			return child as Node3D
	return null

func _mesh_nodes(root: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		result.append(root as MeshInstance3D)
	for child in root.get_children():
		result.append_array(_mesh_nodes(child))
	return result
