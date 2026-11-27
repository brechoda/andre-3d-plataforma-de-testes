extends Node3D
## Ala medieval integrada ao protótipo existente.
## Os arquivos OBJ são exibidos como peças de inventário; o cavaleiro GLB inclui esqueleto e animação.

const KNIGHT_SCENE := preload("res://assets/medieval_pack/animacoes/elite_swordsman_fra_command_attack_sword.glb")
const FLOOR_Y := 0.04

var _root: Node3D
var _knight_animation_player: AnimationPlayer
var _knight_animation_timer := 0.0
var _knight_animation_index := 0
var _knight_animation_states := ["medieval_idle", "medieval_walk", "medieval_run", "medieval_defend", "command_attack_sword", "medieval_hit", "medieval_death"]

func build(parent: Node3D) -> void:
	if is_instance_valid(_root):
		return
	_root = Node3D.new()
	_root.name = "AlaMedieval"
	parent.add_child(_root)
	_build_header()
	_build_character_row()
	_build_armory_row()
	_build_mount_display()

func _process(delta: float) -> void:
	if _knight_animation_player == null:
		return
	_knight_animation_timer += delta
	if _knight_animation_timer < 3.2:
		return
	_knight_animation_timer = 0.0
	_knight_animation_index = (_knight_animation_index + 1) % _knight_animation_states.size()
	var next_state: String = _knight_animation_states[_knight_animation_index]
	if _knight_animation_player.has_animation(next_state):
		_knight_animation_player.play(next_state)

func _build_header() -> void:
	var title := Label3D.new()
	title.name = "TituloAlaMedieval"
	title.text = "ARSENAL MEDIEVAL"
	title.font_size = 42
	title.outline_size = 8
	title.modulate = Color("#f4d28a")
	title.position = Vector3(0.0, 4.6, -16.2)
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_root.add_child(title)

	var subtitle := Label3D.new()
	subtitle.name = "SubtituloAlaMedieval"
	subtitle.text = "Personagens • Armas • Equipamentos • Montaria"
	subtitle.font_size = 18
	subtitle.outline_size = 5
	subtitle.modulate = Color("#d8c8ab")
	subtitle.position = Vector3(0.0, 4.05, -16.15)
	subtitle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_root.add_child(subtitle)

func _build_character_row() -> void:
	var entries := [
		["Cavaleiro francês", "personagens/elite_swordsman_fra_lod_0-mesh.obj", Vector3(-9.0, FLOOR_Y, -15.0), 1.5, Color.WHITE, "skins/elite_swordsman_fra-mat-_MainTex-atlas1.png"],
		["Cavaleiro inglês", "personagens/elite_swordsman_eng_lod_0-mesh.obj", Vector3(-3.0, FLOOR_Y, -15.0), 1.5, Color.WHITE, "skins/elite_swordsman_eng-mat-_MainTex-atlas0.png"],
		["Arqueira russa", "personagens/elite_archer_rus_lod_0-mesh.obj", Vector3(3.0, FLOOR_Y, -15.0), 1.5, Color.WHITE, "skins/elite_archer_rus-mat-_MainTex-atlas0.png"],
		["Guerreira Mara", "personagens/female_tunic_original.obj", Vector3(9.0, FLOOR_Y, -15.0), 1.7, Color.WHITE, "skins/vc_AngloSaxonWomanTunic1_c.png"],
	]
	for entry in entries:
		_spawn_mesh_display(String(entry[0]), String(entry[1]), entry[2], float(entry[3]), entry[4], String(entry[5]))

	var knight := KNIGHT_SCENE.instantiate() as Node3D
	if knight == null:
		return
	knight.name = "CavaleiroFrancesAnimado"
	knight.position = Vector3(-12.0, FLOOR_Y, -9.0)
	knight.scale = Vector3.ONE * 1.35
	_root.add_child(knight)
	var knight_label := _make_label("Cavaleiro francês • animação de ataque", Vector3(-12.0, 3.25, -9.0))
	_root.add_child(knight_label)
	var player := _find_animation_player(knight)
	_knight_animation_player = player
	var skeleton := knight.find_child("Skeleton3D", true, false) as Skeleton3D
	if player != null and skeleton != null:
		_install_fallback_animations(player, skeleton)
		if player.has_animation("command_attack_sword"):
			player.get_animation("command_attack_sword").loop_mode = Animation.LOOP_LINEAR
			player.play("command_attack_sword")
	_attach_knight_loadout(knight)

func _install_fallback_animations(player: AnimationPlayer, skeleton: Skeleton3D) -> void:
	var library := player.get_animation_library("")
	if library == null:
		library = AnimationLibrary.new()
		player.add_animation_library("", library)
	var specs := {
		"medieval_idle": {"duration": 2.4, "pose": "idle", "loop": Animation.LOOP_LINEAR},
		"medieval_walk": {"duration": 0.8, "pose": "walk", "loop": Animation.LOOP_LINEAR},
		"medieval_run": {"duration": 0.55, "pose": "run", "loop": Animation.LOOP_LINEAR},
		"medieval_defend": {"duration": 1.0, "pose": "defend", "loop": Animation.LOOP_LINEAR},
		"medieval_hit": {"duration": 0.5, "pose": "hit", "loop": Animation.LOOP_NONE},
		"medieval_death": {"duration": 1.4, "pose": "death", "loop": Animation.LOOP_NONE},
	}
	for animation_name: String in specs:
		if library.has_animation(animation_name):
			continue
		var spec: Dictionary = specs[animation_name]
		var animation := _make_pose_animation(skeleton, float(spec["duration"]), String(spec["pose"]))
		animation.loop_mode = int(spec["loop"])
		library.add_animation(animation_name, animation)

func _make_pose_animation(skeleton: Skeleton3D, duration: float, pose: String) -> Animation:
	var animation := Animation.new()
	animation.length = duration
	var tracks := {
		1: _pose_quaternions(pose, "right_leg"), 3: _pose_quaternions(pose, "left_leg"),
		8: _pose_quaternions(pose, "right_arm"), 12: _pose_quaternions(pose, "left_arm"),
		5: _pose_quaternions(pose, "spine"), 15: _pose_quaternions(pose, "head"),
	}
	for bone_index: int in tracks:
		var track := animation.add_track(Animation.TYPE_ROTATION_3D)
		var bone_name := skeleton.get_bone_name(bone_index)
		animation.track_set_path(track, NodePath("elite_swordsman_fra/Skeleton3D:%s" % bone_name))
		var keys: Array = tracks[bone_index]
		for key in keys:
			animation.track_insert_key(track, float(key[0]) * duration, key[1])
	return animation

func _pose_quaternions(pose: String, part: String) -> Array:
	var identity := Quaternion.IDENTITY
	var phase := identity
	var end := identity
	match pose:
		"walk":
			if part == "right_leg" or part == "right_arm": phase = Quaternion(Vector3.RIGHT, -0.42)
			if part == "left_leg" or part == "left_arm": phase = Quaternion(Vector3.RIGHT, 0.42)
			end = phase.inverse()
		"run":
			if part == "right_leg" or part == "right_arm": phase = Quaternion(Vector3.RIGHT, -0.72)
			if part == "left_leg" or part == "left_arm": phase = Quaternion(Vector3.RIGHT, 0.72)
			end = phase.inverse()
		"defend":
			if part == "right_arm": phase = Quaternion(Vector3.FORWARD, -0.55) * Quaternion(Vector3.RIGHT, -0.8)
			if part == "left_arm": phase = Quaternion(Vector3.FORWARD, 0.55) * Quaternion(Vector3.RIGHT, -0.8)
			end = phase
		"hit":
			if part == "spine": phase = Quaternion(Vector3.RIGHT, -0.35)
			if part == "head": phase = Quaternion(Vector3.RIGHT, 0.2)
			end = identity
		"death":
			if part == "spine": phase = Quaternion(Vector3.RIGHT, -1.35)
			if part == "head": phase = Quaternion(Vector3.RIGHT, -0.45)
			if part == "right_leg" or part == "left_leg": phase = Quaternion(Vector3.RIGHT, 0.35)
			end = phase
	return [[0.0, identity], [0.5, phase], [1.0, end]]

func _attach_knight_loadout(knight: Node3D) -> void:
	var skeleton := knight.find_child("Skeleton3D", true, false) as Skeleton3D
	if skeleton == null:
		return
	# O GLB usa exatamente estes nomes de osso. A espada e o escudo acompanham
	# a animação de ataque em vez de ficarem soltos na cena.
	_attach_mesh_to_bone(skeleton, "hand.R", "armas/sword_europ_0_0.6_.obj", "EspadaEquipavel", Transform3D(Basis().scaled(Vector3.ONE * 0.72), Vector3(0.02, 0.02, 0.02)))
	_attach_mesh_to_bone(skeleton, "hand.L", "armas/shield001.obj", "EscudoEquipavel", Transform3D(Basis().scaled(Vector3.ONE * 0.82), Vector3(-0.02, 0.01, 0.02)))
	# O arco e a lança ficam presos ao corpo como equipamento transportado;
	# assim todos os itens têm uma integração real, sem forçar quatro armas na mão.
	_attach_mesh_to_bone(skeleton, "spine", "armas/bow_europ_original.obj", "ArcoNasCostas", Transform3D(Basis().scaled(Vector3.ONE * 0.7), Vector3(-0.28, 0.08, 0.12)))
	_attach_mesh_to_bone(skeleton, "spine", "armas/spear_north_0_1.2_30_.obj", "LancaNasCostas", Transform3D(Basis().scaled(Vector3.ONE * 0.55), Vector3(0.3, 0.04, 0.08)))
	_attach_mesh_to_bone(skeleton, "head", "equipamentos/gear_helmet_new_29.obj", "CapaceteEquipavel", Transform3D(Basis().scaled(Vector3.ONE * 0.82), Vector3(0.0, 0.03, 0.0)))

func _attach_mesh_to_bone(skeleton: Skeleton3D, bone_name: String, relative_path: String, node_name: String, transform: Transform3D) -> void:
	if skeleton.find_bone(bone_name) < 0:
		return
	var mesh_resource := load("res://assets/medieval_pack/" + relative_path) as Mesh
	if mesh_resource == null:
		return
	var attachment := BoneAttachment3D.new()
	attachment.name = node_name
	attachment.bone_name = bone_name
	attachment.override_pose = true
	attachment.transform = transform
	skeleton.add_child(attachment)
	var item := MeshInstance3D.new()
	item.name = node_name + "Mesh"
	item.mesh = mesh_resource
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#b8a477") if relative_path.contains("bow") else Color.WHITE
	material.metallic = 0.3
	material.roughness = 0.5
	item.material_override = material
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	attachment.add_child(item)

func _build_armory_row() -> void:
	var entries := [
		["Espada", "armas/sword_europ_0_0.6_.obj", Vector3(-8.0, 0.8, -5.0), 1.8, Color("#b8c4d2")],
		["Arco", "armas/bow_europ_original.obj", Vector3(-4.0, 0.8, -5.0), 1.8, Color("#8d5a35")],
		["Lança", "armas/spear_north_0_1.2_30_.obj", Vector3(0.0, 0.8, -5.0), 1.8, Color("#b7b2a4")],
		["Escudo", "armas/shield001.obj", Vector3(4.0, 0.8, -5.0), 1.8, Color("#9b443e")],
		["Capacete", "equipamentos/gear_helmet_new_29.obj", Vector3(8.0, 0.8, -5.0), 1.7, Color("#777e8a")],
	]
	for entry in entries:
		_spawn_mesh_display(String(entry[0]), String(entry[1]), entry[2], float(entry[3]), entry[4])

func _build_mount_display() -> void:
	_spawn_mesh_display("Cavalo", "montarias/horse_original.obj", Vector3(11.0, FLOOR_Y, -11.0), 1.4, Color("#6d4b36"))

func _spawn_mesh_display(label: String, relative_path: String, position: Vector3, scale_value: float, color: Color, texture_path: String = "") -> void:
	var mesh_resource := load("res://assets/medieval_pack/" + relative_path) as Mesh
	if mesh_resource == null:
		return
	var pedestal := _make_pedestal(label, position)
	_root.add_child(pedestal)
	var model := MeshInstance3D.new()
	model.name = label.replace(" ", "_")
	model.mesh = mesh_resource
	model.position = position + Vector3.UP * 0.35
	model.scale = Vector3.ONE * scale_value
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if not texture_path.is_empty():
		material.albedo_texture = load("res://assets/medieval_pack/" + texture_path) as Texture2D
	material.roughness = 0.72
	material.metallic = 0.12
	model.material_override = material
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_root.add_child(model)
	_root.add_child(_make_label(label, position + Vector3.UP * 2.65))

func _make_pedestal(label: String, position: Vector3) -> MeshInstance3D:
	var pedestal := MeshInstance3D.new()
	pedestal.name = "Pedestal_" + label.replace(" ", "_")
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.05
	mesh.bottom_radius = 1.15
	mesh.height = 0.35
	mesh.radial_segments = 24
	pedestal.mesh = mesh
	pedestal.position = position + Vector3.UP * 0.18
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#28242a")
	material.roughness = 0.8
	pedestal.material_override = material
	return pedestal

func _make_label(text_value: String, position: Vector3) -> Label3D:
	var label := Label3D.new()
	label.text = text_value
	label.font_size = 20
	label.outline_size = 5
	label.modulate = Color("#eee1c9")
	label.position = position
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return label

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null
