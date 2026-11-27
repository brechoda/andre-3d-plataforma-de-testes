extends Node3D
## Port Godot da arena de perseguição do jogo web jogo-palhaco-andre-3d.

const ANDRE_PACKED := preload("res://assets/models/andre_armed_biked.glb")
const CLOWN_PACKED := preload("res://assets/models/clown/scary_clown_rigged.glb")
const JOYSTICK_SCRIPT := preload("res://scripts/virtual_joystick.gd")
const MEDIEVAL_SHOWCASE_SCRIPT := preload("res://scripts/medieval_showcase.gd")
const ARENA := 18.0
const WALK_SPEED := 3.2
const SPRINT_SPEED := 6.0
const CLOWN_SPEED := 4.3
const CLOWN_SPEEDUP := 0.05
const CATCH_DISTANCE := 1.15
const PLAYER_RADIUS := 0.4
const CLOWN_RADIUS := 0.55
const STAMINA_DRAIN := 0.35
const STAMINA_REGEN := 0.2
const OBSTACLES := [
	Vector3(-6.0, 0.0, -4.0), Vector3(5.0, 0.0, -7.0),
	Vector3(8.0, 0.0, 4.0), Vector3(-3.0, 0.0, 7.0),
	Vector3(0.0, 0.0, -12.0), Vector3(-11.0, 0.0, 2.0),
	Vector3(12.0, 0.0, -2.0), Vector3(3.0, 0.0, 11.0),
]
const OBSTACLE_RADII := [1.1, 1.4, 1.1, 1.3, 1.1, 1.4, 1.0, 1.2]
const ANDRE_COLORS := {
	"jbib": Color("#3f5a7a"), "lowr": Color("#2c3a52"),
	"feet": Color("#1c1a18"), "head": Color("#b98463"),
	"ol": Color("#b98463"), "berd": Color("#2a1d14"),
	"hair": Color("#1e1611"),
}

var _player: Node3D
var _clown: Node3D
var _player_model: Node3D
var _clown_model: Node3D
var _clown_model_base_y := 1.38
var _player_floor_lift := 0.0
var _player_skeleton: Skeleton3D
var _andre_skinned_mesh: MeshInstance3D
var _andre_body_copy: MeshInstance3D
var _detached_head_anchor: Node3D
var _head_detached := false
var _head_rip_position := Vector3.ZERO
var _head_hand_offset := Vector3.ZERO
var _blood_drops: Array[Dictionary] = []
var _blood_drop_mesh: SphereMesh
var _blood_material: StandardMaterial3D
var _blood_pool: MeshInstance3D
var _player_anim: AnimationPlayer
var _clown_anim: AnimationPlayer
var _clown_skeleton: Skeleton3D
var _clown_bones: Dictionary = {}
var _clown_arm_data: Dictionary = {}
var _clown_walk_phase := 0.0
var _camera: Camera3D
var _joystick: AndreVirtualJoystick
var _run_button: Button
var _stamina_bar: ProgressBar
var _status_label: Label
var _timer_label: Label
var _game_over_panel: PanelContainer
var _elapsed := 0.0
var _stamina := 1.0
var _caught := false
var _game_over := false
var _death_elapsed := 0.0
var _player_position := Vector3(0.0, 0.0, 4.0)
var _clown_position := Vector3(0.0, 0.0, -15.0)
var _player_yaw := PI
var _clown_yaw := 0.0
var _last_player_animation := ""
var _medieval_showcase: Node3D

func _ready() -> void:
	process_priority = 50
	_build_world()
	_build_arena()
	_medieval_showcase = MEDIEVAL_SHOWCASE_SCRIPT.new()
	_medieval_showcase.name = "MedievalShowcase"
	add_child(_medieval_showcase)
	_medieval_showcase.build(self)
	_spawn_characters()
	_build_hud()
	_update_camera(1.0)
	_play_player_animation("IDLE_stance")
	_play_clown_animation("Clown_Walk", true)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if _camera != null:
		_update_camera(minf(1.0, dt * 5.0))
	if not _caught:
		_clown_walk_phase += dt * TAU * (1.1 + 0.03 * _elapsed)
		_apply_visible_clown_gait()
	if _game_over:
		return
	if _caught:
		_death_elapsed += dt
		_apply_capture_pose()
		_keep_player_feet_on_floor()
		_update_blood(dt)
		if _death_elapsed >= 3.6 and not _game_over:
			_game_over = true
			_game_over_panel.visible = true
			_status_label.text = "FIM DE JOGO"
		return
	_step_game(dt)
	_keep_player_feet_on_floor()
	_update_hud()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#140d12")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#6a5a7a")
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color("#1a1016")
	env.fog_density = 0.018
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.name = "LuzLunar"
	sun.position = Vector3(8.0, 16.0, 6.0)
	sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sun.light_color = Color("#c9b8ff")
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	add_child(sun)

	var camera_holder := Node3D.new()
	camera_holder.name = "CameraRig"
	add_child(camera_holder)
	_camera = Camera3D.new()
	_camera.name = "Camera3D"
	_camera.fov = 50.0
	_camera.near = 0.1
	_camera.far = 120.0
	camera_holder.add_child(_camera)
	_camera.current = true

func _build_arena() -> void:
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_texture = load("res://assets/web_arena/floor_grunge.png")
	floor_material.roughness = 0.95
	floor_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	floor_material.uv1_scale = Vector3(9.0, 9.0, 1.0)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(56.0, 56.0)
	var floor_instance := MeshInstance3D.new()
	floor_instance.name = "PisoTexturizado"
	floor_instance.mesh = floor_mesh
	floor_instance.material_override = floor_material
	floor_instance.position.y = 0.005
	floor_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_instance)
	var floor_body := StaticBody3D.new()
	floor_body.name = "ColisaoPiso"
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(56.0, 0.5, 56.0)
	floor_shape.shape = floor_box
	floor_shape.position.y = -0.25
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	var stripe_material := StandardMaterial3D.new()
	stripe_material.albedo_texture = load("res://assets/web_arena/stripes_dirty.png")
	stripe_material.roughness = 0.78
	stripe_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	for i in range(OBSTACLES.size()):
		var position: Vector3 = OBSTACLES[i]
		var radius: float = OBSTACLE_RADII[i]
		var drum := StaticBody3D.new()
		drum.name = "Tambor_%02d" % (i + 1)
		drum.position = position
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = radius
		cylinder.bottom_radius = radius * 1.05
		cylinder.height = 1.1
		cylinder.radial_segments = 24
		var body_mesh := MeshInstance3D.new()
		body_mesh.mesh = cylinder
		body_mesh.material_override = stripe_material
		body_mesh.position.y = 0.55
		body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		drum.add_child(body_mesh)
		var lid_mesh := CylinderMesh.new()
		lid_mesh.top_radius = radius * 1.08
		lid_mesh.bottom_radius = radius * 1.08
		lid_mesh.height = 0.08
		lid_mesh.radial_segments = 24
		var lid := MeshInstance3D.new()
		lid.mesh = lid_mesh
		var gold := StandardMaterial3D.new()
		gold.albedo_color = Color("#c9a24a")
		gold.metallic = 0.6
		gold.roughness = 0.35
		lid.material_override = gold
		lid.position.y = 1.12
		drum.add_child(lid)
		var collision := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = 1.1
		collision.shape = shape
		collision.position.y = 0.55
		drum.add_child(collision)
		add_child(drum)

	for i in range(4):
		var wall := StaticBody3D.new()
		wall.name = "Cerca_%d" % (i + 1)
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(36.6, 1.2, 0.2)
		mesh.mesh = box
		mesh.material_override = stripe_material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var collider := CollisionShape3D.new()
		var collision_box := BoxShape3D.new()
		collision_box.size = box.size
		collider.shape = collision_box
		if i == 0:
			wall.position = Vector3(0.0, 0.6, -18.3)
		elif i == 1:
			wall.position = Vector3(18.3, 0.6, 0.0)
			wall.rotation.y = PI * 0.5
		elif i == 2:
			wall.position = Vector3(0.0, 0.6, 18.3)
		else:
			wall.position = Vector3(-18.3, 0.6, 0.0)
			wall.rotation.y = PI * 0.5
		wall.add_child(mesh)
		wall.add_child(collider)
		add_child(wall)

	var lamp_positions := [Vector2(-16, -16), Vector2(16, -16), Vector2(-16, 16), Vector2(16, 16), Vector2(0, 0)]
	for i in range(lamp_positions.size()):
		var xz: Vector2 = lamp_positions[i]
		var lamp := Node3D.new()
		lamp.name = "PosteDeLuz_%d" % (i + 1)
		lamp.position = Vector3(xz.x, 0.0, xz.y)
		var mast_mesh := CylinderMesh.new()
		mast_mesh.top_radius = 0.07
		mast_mesh.bottom_radius = 0.09
		mast_mesh.height = 4.0
		mast_mesh.radial_segments = 8
		var mast := MeshInstance3D.new()
		mast.mesh = mast_mesh
		var mast_mat := StandardMaterial3D.new()
		mast_mat.albedo_color = Color("#2b2320")
		mast_mat.roughness = 0.8
		mast.material_override = mast_mat
		mast.position.y = 2.0
		lamp.add_child(mast)
		var bulb := MeshInstance3D.new()
		var bulb_mesh := SphereMesh.new()
		bulb_mesh.radius = 0.22
		bulb_mesh.height = 0.44
		bulb.mesh = bulb_mesh
		var bulb_mat := StandardMaterial3D.new()
		bulb_mat.albedo_color = Color("#ffd9a0")
		bulb_mat.emission_enabled = true
		bulb_mat.emission = Color("#ffb35c")
		bulb_mat.emission_energy_multiplier = 3.0
		bulb.material_override = bulb_mat
		bulb.position.y = 4.1
		lamp.add_child(bulb)
		var light := OmniLight3D.new()
		light.light_color = Color("#ffb366")
		light.light_energy = 7.0
		light.omni_range = 16.0
		light.position.y = 4.0
		light.shadow_enabled = false
		lamp.add_child(light)
		add_child(lamp)

func _spawn_characters() -> void:
	_player = Node3D.new()
	_player.name = "Andre"
	_player.position = _player_position
	_player.rotation.y = _player_yaw
	_player_model = ANDRE_PACKED.instantiate() as Node3D
	_player_model.name = "ModeloAndre"
	_player_model.scale = Vector3.ONE * 1.48
	_player_model.position.y = 1.03
	_player.add_child(_player_model)
	add_child(_player)
	_fit_model_forward(_player_model, "rfoot", "rtoe0", 0.0)
	_player_skeleton = _player_model.find_child("Skeleton3D", true, false) as Skeleton3D
	_andre_skinned_mesh = _find_skinned_mesh(_player_model)
	_align_skinned_model_to_floor(_player_model, _player_skeleton, _andre_skinned_mesh)
	_apply_andre_palette(_player_model)
	_player_anim = _find_animation_player(_player_model)
	if _player_anim != null:
		for clip in ["IDLE_stance", "WALK_civi", "run_civi", "HIT_front"]:
			if _player_anim.has_animation(clip):
				var animation := _player_anim.get_animation(clip)
				if clip in ["IDLE_stance", "WALK_civi", "run_civi"]:
					animation.loop_mode = Animation.LOOP_LINEAR

	_clown = Node3D.new()
	_clown.name = "Palhaco"
	_clown.position = _clown_position
	_clown.rotation.y = _clown_yaw
	_clown_model = CLOWN_PACKED.instantiate() as Node3D
	_clown_model.name = "ModeloPalhaco"
	_clown_model.scale = Vector3.ONE * 3.0
	_clown_model.position.y = 1.38
	_clown.add_child(_clown_model)
	add_child(_clown)
	_fit_model_forward(_clown_model, "head", "jaw", PI * 0.5)
	_clown_anim = _find_animation_player(_clown_model)
	_clown_skeleton = _clown_model.find_child("Skeleton3D", true, false) as Skeleton3D
	if _clown_skeleton != null:
		for bone_name in ["UpperArm.L", "UpperArm.R", "Thigh.L", "Thigh.R", "Shin.L", "Shin.R"]:
			_clown_bones[bone_name] = _clown_skeleton.find_bone(bone_name)
		_reskin_clown_arms()
		_align_skinned_model_to_floor(_clown_model, _clown_skeleton, _find_skinned_mesh(_clown_model))
		_clown_model_base_y = _clown_model.position.y
		if _clown_anim != null:
			_clown_anim.process_priority = -50
			if _clown_anim.has_animation("Clown_Walk"):
				_clown_anim.get_animation("Clown_Walk").loop_mode = Animation.LOOP_LINEAR
				_clown_anim.speed_scale = 1.45
				if _clown_anim.has_animation("Clown_Grab_And_Eat"):
					_clown_anim.get_animation("Clown_Grab_And_Eat").loop_mode = Animation.LOOP_NONE

func _fit_model_forward(model: Node3D, from_name: String, to_name: String, yaw_fix: float) -> void:
	var skeleton := model.find_child("Skeleton3D", true, false) as Skeleton3D
	if skeleton == null:
		return
	var from_id := -1
	var to_id := -1
	for bone_id in range(skeleton.get_bone_count()):
		var normalized_name := skeleton.get_bone_name(bone_id).to_lower().replace(" ", "").replace("_", "").replace(".", "-")
		if normalized_name == from_name.to_lower():
			from_id = bone_id
		if normalized_name == to_name.to_lower():
			to_id = bone_id
	if from_id < 0 or to_id < 0:
		return
	var from_world := skeleton.to_global(skeleton.get_bone_global_pose(from_id).origin)
	var to_world := skeleton.to_global(skeleton.get_bone_global_pose(to_id).origin)
	var forward := model.global_transform.basis.inverse() * (to_world - from_world)
	if forward.length_squared() <= 0.000001:
		return
	model.rotation.y -= atan2(forward.x, forward.z)
	model.rotation.y += yaw_fix

func _find_skinned_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D and node.mesh is ArrayMesh and node.skin != null:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_skinned_mesh(child)
		if found != null:
			return found
	return null

func _normalize_bone_name(value: String) -> String:
	var result := ""
	var lowered := value.to_lower()
	for index in range(lowered.length()):
		var character := lowered.substr(index, 1)
		if (character >= "a" and character <= "z") or (character >= "0" and character <= "9"):
			result += character
	return result

func _find_bone_normalized(skeleton: Skeleton3D, target: String) -> int:
	var normalized_target := _normalize_bone_name(target)
	for bone_id in range(skeleton.get_bone_count()):
		if _normalize_bone_name(skeleton.get_bone_name(bone_id)) == normalized_target:
			return bone_id
	return -1

func _align_skinned_model_to_floor(model: Node3D, skeleton: Skeleton3D, mesh_instance: MeshInstance3D) -> void:
	if skeleton == null or mesh_instance == null or mesh_instance.skin == null or not (mesh_instance.mesh is ArrayMesh):
		return
	var mesh := mesh_instance.mesh as ArrayMesh
	var mesh_to_skeleton := skeleton.global_transform.affine_inverse() * mesh_instance.global_transform
	var lowest_y := INF
	for surface in range(mesh.get_surface_count()):
		var arrays: Array = mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		for vertex_index in range(vertices.size()):
			var skinned_point := Vector3.ZERO
			for influence in range(4):
				var offset := vertex_index * 4 + influence
				if offset >= bones.size() or offset >= weights.size() or weights[offset] <= 0.0:
					continue
				var bind_index: int = bones[offset]
				if bind_index < 0 or bind_index >= mesh_instance.skin.get_bind_count():
					continue
				var bone_id: int = mesh_instance.skin.get_bind_bone(bind_index)
				if bone_id < 0:
					bone_id = _find_bone_normalized(skeleton, mesh_instance.skin.get_bind_name(bind_index))
				if bone_id < 0:
					continue
				var skin_transform := skeleton.get_bone_global_pose(bone_id) * mesh_instance.skin.get_bind_pose(bind_index)
				skinned_point += (skin_transform * (mesh_to_skeleton * vertices[vertex_index])) * weights[offset]
			var world_point := skeleton.global_transform * skinned_point
			lowest_y = minf(lowest_y, world_point.y)
		if lowest_y < INF:
			model.position.y += 0.025 - lowest_y

func _keep_player_feet_on_floor() -> void:
	if _player_model == null or _player_skeleton == null:
		return
	var lowest_y := INF
	for bone_name in ["L Toe0", "R Toe0", "L Foot", "R Foot"]:
		var bone_id := _find_bone_normalized(_player_skeleton, bone_name)
		if bone_id >= 0:
			var foot_world := _player_skeleton.global_transform * _player_skeleton.get_bone_global_pose(bone_id).origin
			lowest_y = minf(lowest_y, foot_world.y)
	if lowest_y >= INF:
		return
	var uncorrected_lowest := lowest_y - _player_floor_lift
	var target_lift := maxf(0.0, 0.025 - uncorrected_lowest)
	_player_model.position.y += target_lift - _player_floor_lift
	_player_floor_lift = target_lift

func _collect_clown_meshes(node: Node, output: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and node.mesh is ArrayMesh and node.skin != null:
		output.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_clown_meshes(child, output)

## Ports the web game's reskinArms(): add real shoulder pivots and weight the sleeves/gloves to them.
func _reskin_clown_arms() -> void:
	if _clown_skeleton == null:
		return
	var meshes: Array[MeshInstance3D] = []
	_collect_clown_meshes(_clown_model, meshes)
	if meshes.is_empty():
		return
	var arm_mesh := meshes[0]
	var source_mesh := arm_mesh.mesh as ArrayMesh
	var source_skin := arm_mesh.skin
	if source_mesh.get_surface_count() == 0 or source_skin == null:
		return
	var arrays: Array = source_mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var vertex_bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var vertex_weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var points: Array[Vector3] = []
	var bbox_min := Vector3.INF
	var bbox_max := -Vector3.INF
	var mesh_to_skeleton := _clown_skeleton.global_transform.affine_inverse() * arm_mesh.global_transform
	for vertex_index in range(vertices.size()):
		var skinned_point := Vector3.ZERO
		for influence_index in range(4):
			var weight: float = vertex_weights[vertex_index * 4 + influence_index]
			if weight <= 0.0:
				continue
			var bind_index: int = vertex_bones[vertex_index * 4 + influence_index]
			if bind_index < 0 or bind_index >= source_skin.get_bind_count():
				continue
			var source_bone_id := _find_bone_normalized(_clown_skeleton, source_skin.get_bind_name(bind_index))
			if source_bone_id < 0:
				continue
			var skin_transform := _clown_skeleton.get_bone_global_pose(source_bone_id) * source_skin.get_bind_pose(bind_index)
			skinned_point += (skin_transform * (mesh_to_skeleton * vertices[vertex_index])) * weight
		var world_point := _clown_skeleton.global_transform * skinned_point
		points.append(world_point)
		bbox_min.x = minf(bbox_min.x, world_point.x)
		bbox_min.y = minf(bbox_min.y, world_point.y)
		bbox_min.z = minf(bbox_min.z, world_point.z)
		bbox_max.x = maxf(bbox_max.x, world_point.x)
		bbox_max.y = maxf(bbox_max.y, world_point.y)
		bbox_max.z = maxf(bbox_max.z, world_point.z)
	var height := bbox_max.y - bbox_min.y
	if height <= 0.001:
		return
	var center := (bbox_min + bbox_max) * 0.5
	var far_point := Vector3.ZERO
	var far_distance := 0.0
	for candidate_point in points:
		if candidate_point.y < bbox_min.y + height * 0.5 or candidate_point.y > bbox_min.y + height * 0.85:
			continue
		var distance_from_axis := Vector2(candidate_point.x - center.x, candidate_point.z - center.z).length()
		if distance_from_axis > far_distance:
			far_distance = distance_from_axis
			far_point = candidate_point
	if far_distance <= 0.001:
		return
	var lateral := Vector3(far_point.x - center.x, 0.0, far_point.z - center.z).normalized()
	var chest_point := Vector3(center.x, far_point.y, center.z)
	var side_extents: Array[float] = [0.0, 0.0]
	var extent_heights: Array[float] = [0.0, 0.0]
	for shoulder_sample in points:
		if absf(shoulder_sample.y - far_point.y) > height * 0.08:
			continue
		var shoulder_distance := (shoulder_sample - chest_point).dot(lateral)
		var shoulder_side := 0 if shoulder_distance > 0.0 else 1
		if absf(shoulder_distance) > side_extents[shoulder_side]:
			side_extents[shoulder_side] = absf(shoulder_distance)
			extent_heights[shoulder_side] = shoulder_sample.y
	var span := minf(side_extents[0], side_extents[1])
	if span <= 0.001:
		return
	var arm_y := (extent_heights[0] + extent_heights[1]) * 0.5
	var shoulder_lateral := span * 0.27
	var shoulder_band := (span - shoulder_lateral) * 0.32
	var chest_id := _find_bone_normalized(_clown_skeleton, "chest")
	var chest_bind := -1
	for chest_bind_index in range(source_skin.get_bind_count()):
		if _normalize_bone_name(source_skin.get_bind_name(chest_bind_index)) == "chest":
			chest_bind = chest_bind_index
			break
	if chest_id < 0 or chest_bind < 0:
		return
	var chest_pose := _clown_skeleton.get_bone_global_pose(chest_id)
	var skeleton_inverse := _clown_skeleton.global_transform.affine_inverse()
	var shoulder_ids: Array[int] = []
	for shoulder_index in range(2):
		var shoulder_sign := 1.0 if shoulder_index == 0 else -1.0
		var shoulder_world := chest_point + lateral * shoulder_sign * shoulder_lateral
		shoulder_world.y = arm_y
		var shoulder_skeleton := skeleton_inverse * shoulder_world
		var shoulder_local := chest_pose.affine_inverse() * shoulder_skeleton
		var shoulder_name := "ShoulderFixL" if shoulder_index == 0 else "ShoulderFixR"
		_clown_skeleton.add_bone(shoulder_name)
		var shoulder_id := _clown_skeleton.get_bone_count() - 1
		_clown_skeleton.set_bone_parent(shoulder_id, chest_id)
		_clown_skeleton.set_bone_rest(shoulder_id, Transform3D(Basis.IDENTITY, shoulder_local))
		_clown_bones[shoulder_name] = shoulder_id
		shoulder_ids.append(shoulder_id)
		_clown_skeleton.force_update_all_bone_transforms()
	var chest_bind_transform := chest_pose * source_skin.get_bind_pose(chest_bind)
	for tip_index in range(2):
		var tip_name := "ShoulderFixL" if tip_index == 0 else "ShoulderFixR"
		var tip_world := chest_point + lateral * (1.0 if tip_index == 0 else -1.0) * span * 0.96
		tip_world.y = arm_y
		var tip_skeleton := skeleton_inverse * tip_world
		var tip_local := _clown_skeleton.get_bone_global_pose(shoulder_ids[tip_index]).affine_inverse() * tip_skeleton
		_clown_arm_data[tip_name] = {"bone_id": shoulder_ids[tip_index], "tip": tip_local}
	var bind_count := source_skin.get_bind_count()
	var fixed_skin := source_skin.duplicate(true) as Skin
	fixed_skin.set_bind_count(bind_count + 2)
	for skin_index in range(2):
		var skin_name := "ShoulderFixL" if skin_index == 0 else "ShoulderFixR"
		fixed_skin.set_bind_name(bind_count + skin_index, skin_name)
		fixed_skin.set_bind_bone(bind_count + skin_index, shoulder_ids[skin_index])
		fixed_skin.set_bind_pose(bind_count + skin_index, _clown_skeleton.get_bone_global_pose(shoulder_ids[skin_index]).affine_inverse() * chest_bind_transform)
	for reskin_vertex in range(vertices.size()):
		var reskin_point := points[reskin_vertex]
		if absf(reskin_point.y - arm_y) > shoulder_band:
			continue
		var side_distance := (reskin_point - chest_point).dot(lateral)
		var side_extent := absf(side_distance)
		if side_extent < shoulder_lateral * 0.75:
			continue
		var arm_weight := _ease(shoulder_lateral * 0.75, shoulder_lateral * 1.35, side_extent)
		var fix_bind := bind_count if side_distance > 0.0 else bind_count + 1
		var weight_offset := reskin_vertex * 4
		vertex_bones[weight_offset] = fix_bind
		vertex_bones[weight_offset + 1] = chest_bind
		vertex_bones[weight_offset + 2] = 0
		vertex_bones[weight_offset + 3] = 0
		vertex_weights[weight_offset] = arm_weight
		vertex_weights[weight_offset + 1] = 1.0 - arm_weight
		vertex_weights[weight_offset + 2] = 0.0
		vertex_weights[weight_offset + 3] = 0.0
	arrays[Mesh.ARRAY_BONES] = vertex_bones
	arrays[Mesh.ARRAY_WEIGHTS] = vertex_weights
	var fixed_mesh := ArrayMesh.new()
	fixed_mesh.add_surface_from_arrays(source_mesh.surface_get_primitive_type(0), arrays)
	var source_material := source_mesh.surface_get_material(0)
	if source_material != null:
		fixed_mesh.surface_set_material(0, source_material)
	arm_mesh.mesh = fixed_mesh
	arm_mesh.skin = fixed_skin
	arm_mesh.extra_cull_margin = 2.0

func _apply_andre_palette(root: Node) -> void:
	for child in root.get_children():
		if child is MeshInstance3D and child.mesh != null:
			var instance := child as MeshInstance3D
			for surface in range(instance.mesh.get_surface_count()):
				var source := instance.mesh.surface_get_material(surface)
				if source == null:
					continue
				var material := source.duplicate() as StandardMaterial3D
				if material == null:
					material = StandardMaterial3D.new()
				var material_name := source.resource_name.to_lower()
				for key in ANDRE_COLORS:
					if material_name.begins_with(key):
						material.albedo_color = ANDRE_COLORS[key]
						break
				material.roughness = 0.75
				material.cull_mode = BaseMaterial3D.CULL_DISABLED
				instance.set_surface_override_material(surface, material)
		for grandchild in child.get_children():
			_apply_andre_palette(grandchild)

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "HUD"
	add_child(canvas)
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)

	_status_label = Label.new()
	_status_label.position = Vector2(24, 20)
	_status_label.add_theme_font_size_override("font_size", 22)
	_status_label.add_theme_color_override("font_color", Color("#f2e6f0"))
	_status_label.text = "SOBREVIVA AO PALHAÇO"
	root.add_child(_status_label)
	_timer_label = Label.new()
	_timer_label.position = Vector2(24, 52)
	_timer_label.add_theme_font_size_override("font_size", 17)
	_timer_label.add_theme_color_override("font_color", Color("#f4bd8b"))
	root.add_child(_timer_label)
	var stamina_label := Label.new()
	stamina_label.position = Vector2(24, 84)
	stamina_label.text = "FÔLEGO"
	stamina_label.add_theme_font_size_override("font_size", 14)
	root.add_child(stamina_label)
	_stamina_bar = ProgressBar.new()
	_stamina_bar.position = Vector2(24, 108)
	_stamina_bar.size = Vector2(240, 16)
	_stamina_bar.max_value = 100.0
	_stamina_bar.value = 100.0
	_stamina_bar.show_percentage = false
	root.add_child(_stamina_bar)

	_joystick = JOYSTICK_SCRIPT.new() as AndreVirtualJoystick
	_joystick.name = "TouchJoystick"
	_joystick.position = Vector2(26, -214)
	_joystick.anchor_top = 1.0
	_joystick.anchor_bottom = 1.0
	_joystick.size = Vector2(190, 190)
	_joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_joystick)

	_run_button = Button.new()
	_run_button.name = "RunButton"
	_run_button.text = "CORRER"
	_run_button.toggle_mode = true
	_run_button.position = Vector2(-218, -112)
	_run_button.anchor_left = 1.0
	_run_button.anchor_right = 1.0
	_run_button.anchor_top = 1.0
	_run_button.anchor_bottom = 1.0
	_run_button.size = Vector2(190, 76)
	_run_button.add_theme_font_size_override("font_size", 22)
	_run_button.add_theme_color_override("font_color", Color("#f5edff"))
	root.add_child(_run_button)

	var help := Label.new()
	help.position = Vector2(24, 142)
	help.text = "WASD / setas para mover · Shift ou botão para correr"
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", Color(0.83, 0.78, 0.85, 0.86))
	root.add_child(help)

	_game_over_panel = PanelContainer.new()
	_game_over_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_game_over_panel.position = Vector2(-180, -90)
	_game_over_panel.size = Vector2(360, 180)
	_game_over_panel.custom_minimum_size = Vector2(360, 180)
	root.add_child(_game_over_panel)
	var panel_vbox := VBoxContainer.new()
	panel_vbox.add_theme_constant_override("separation", 14)
	_game_over_panel.add_child(panel_vbox)
	var over_label := Label.new()
	over_label.text = "ANDRÉ FOI ALCANÇADO"
	over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	over_label.add_theme_font_size_override("font_size", 23)
	panel_vbox.add_child(over_label)
	var result_label := Label.new()
	result_label.text = "Tempo sobrevivido: 0,0 s"
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.name = "Result"
	panel_vbox.add_child(result_label)
	var restart := Button.new()
	restart.text = "TENTAR DE NOVO"
	restart.pressed.connect(_restart_game)
	panel_vbox.add_child(restart)
	_game_over_panel.visible = false

func _step_game(dt: float) -> void:
	_elapsed += dt
	var input_vector := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_vector.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_vector.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_vector.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_vector.y += 1.0
	if _joystick != null and _joystick.value.length() > 0.05:
		input_vector += _joystick.value
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	var moving := input_vector.length() > 0.05
	var sprinting := moving and (Input.is_key_pressed(KEY_SHIFT) or (_run_button != null and _run_button.button_pressed)) and _stamina > 0.02
	_stamina = clampf(_stamina + (-STAMINA_DRAIN if sprinting else STAMINA_REGEN) * dt, 0.0, 1.0)
	if moving:
		var speed := SPRINT_SPEED if sprinting else WALK_SPEED
		_player_position = _collide(_player_position + Vector3(input_vector.x, 0.0, input_vector.y).normalized() * speed * dt, PLAYER_RADIUS)
		_player_yaw = atan2(input_vector.x, input_vector.y)
		_player.rotation.y = _player_yaw
	var distance := Vector2(_player_position.x - _clown_position.x, _player_position.z - _clown_position.z).length()
	if distance > 0.001:
		var direction := Vector3(_player_position.x - _clown_position.x, 0.0, _player_position.z - _clown_position.z).normalized()
		var step := minf((CLOWN_SPEED + CLOWN_SPEEDUP * _elapsed) * dt, maxf(0.0, distance - CATCH_DISTANCE * 0.9))
		_clown_position = _collide(_clown_position + direction * step, CLOWN_RADIUS)
		_clown_yaw = atan2(direction.x, direction.z)
		_clown.rotation.y = _clown_yaw
	_player.position = _player_position
	_clown.position = _clown_position
	if moving:
		_play_player_animation("run_civi" if sprinting else "WALK_civi")
	else:
		_play_player_animation("IDLE_stance")
	if _player_anim != null:
		_player_anim.speed_scale = 1.22 if sprinting else (0.8 if moving else 1.0)
	if _clown_anim != null:
		_clown_anim.speed_scale = 1.0 + 0.03 * _elapsed
	if Vector2(_player_position.x - _clown_position.x, _player_position.z - _clown_position.z).length() <= CATCH_DISTANCE:
		_start_death()

func _collide(position: Vector3, actor_radius: float) -> Vector3:
	var next := position
	for i in range(OBSTACLES.size()):
		var obstacle: Vector3 = OBSTACLES[i]
		var offset := Vector2(next.x - obstacle.x, next.z - obstacle.z)
		var distance := offset.length()
		var minimum: float = float(OBSTACLE_RADII[i]) + actor_radius
		if distance < minimum and distance > 0.0001:
			offset = offset.normalized() * minimum
			next.x = obstacle.x + offset.x
			next.z = obstacle.z + offset.y
	var limit := ARENA - actor_radius
	next.x = clampf(next.x, -limit, limit)
	next.z = clampf(next.z, -limit, limit)
	return next


func _apply_visible_clown_gait() -> void:
	if _clown_skeleton == null or _clown_model == null:
		return
	var phase := _clown_walk_phase
	var swing := sin(phase)
	var forward := Vector3(sin(_clown_yaw), 0.0, cos(_clown_yaw))
	# Match the web gait: a small body bob, opposing hips, and knees bending on the backswing.
	_clown_model.position.y = _clown_model_base_y + absf(cos(phase)) * 0.05
	for pair in [["Thigh.L", 1.0], ["Thigh.R", -1.0]]:
		var thigh_id: int = _clown_bones.get(pair[0], -1)
		if thigh_id >= 0:
			# AnimationPlayer resets tracked bones first, so this remains additive without frame-to-frame drift.
			var clip_pose := _clown_skeleton.get_bone_pose_rotation(thigh_id)
			_clown_skeleton.set_bone_pose_rotation(thigh_id, clip_pose * Quaternion(Vector3.RIGHT, swing * 0.55 * float(pair[1])))
	for pair in [["Shin.L", -1.0], ["Shin.R", 1.0]]:
		var shin_id: int = _clown_bones.get(pair[0], -1)
		if shin_id >= 0:
			var bend := -maxf(0.0, cos(phase) * float(pair[1])) * 0.8
			var shin_rest := _clown_skeleton.get_bone_rest(shin_id).basis.get_rotation_quaternion()
			_clown_skeleton.set_bone_pose_rotation(shin_id, shin_rest * Quaternion(Vector3.RIGHT, bend))
	# The web rig aims its corrected shoulder pivots, not the ineffective imported upper-arm bones.
	for arm in [["ShoulderFixL", -1.0], ["ShoulderFixR", 1.0]]:
		var arm_name: String = arm[0]
		if not _clown_arm_data.has(arm_name):
			continue
		var arm_data: Dictionary = _clown_arm_data[arm_name]
		var bone_id: int = arm_data["bone_id"]
		var tip_local: Vector3 = arm_data["tip"]
		var bone_global := _clown_skeleton.get_bone_global_pose(bone_id)
		var shoulder_world := _clown_skeleton.global_transform * bone_global.origin
		var tip_world := _clown_skeleton.global_transform * (bone_global * tip_local)
		var reach := tip_world.distance_to(shoulder_world)
		var target_world := shoulder_world + forward * (0.12 + float(arm[1]) * swing * 0.45) + Vector3.DOWN * (0.88 * reach)
		_aim_capture_arm(arm_name, target_world, 1.0)

func _ease(a: float, b: float, value: float) -> float:
	var t := clampf((value - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _apply_capture_pose() -> void:
	if _clown_skeleton == null or _player_skeleton == null:
		return
	var neck_target := _bone_world_position(_player_skeleton, "neck") + Vector3.DOWN * 0.12
	var head_target := _bone_world_position(_player_skeleton, "head")
	var left_weight := _ease(0.0, 0.45, _death_elapsed) * (1.0 - _ease(1.8, 2.4, _death_elapsed))
	var right_weight := _ease(0.27, 0.95, _death_elapsed)
	var chest_id := _find_bone_normalized(_clown_skeleton, "chest")
	var chest_world := _clown_skeleton.global_transform * _clown_skeleton.get_bone_global_pose(chest_id).origin
	var forward := Vector3(sin(_clown_yaw), 0.0, cos(_clown_yaw))
	var raise_point := chest_world + Vector3.UP * 0.9 + forward * 0.45
	var right_target := head_target
	if _death_elapsed < 1.7:
		var pull := _ease(0.95, 1.7, _death_elapsed)
		right_target = head_target + Vector3.UP * (0.12 * pull) - forward * (0.08 * pull)
	else:
		var rip_origin := _head_rip_position if _head_detached else head_target
		right_target = rip_origin.lerp(raise_point, _ease(1.7, 2.6, _death_elapsed))
	# The left hand holds the neck/shoulder while the right hand tears and raises the head.
	_aim_capture_arm("ShoulderFixL", neck_target, left_weight)
	_aim_capture_arm("ShoulderFixR", right_target, right_weight)
	if _death_elapsed >= 1.7 and not _head_detached:
		_detach_player_head()
	if _head_detached:
		_update_detached_head()

func _bone_world_position(skeleton: Skeleton3D, bone_name: String) -> Vector3:
	var bone_id := _find_bone_normalized(skeleton, bone_name)
	if bone_id < 0:
		return skeleton.global_position
	return skeleton.global_transform * skeleton.get_bone_global_pose(bone_id).origin

func _get_surface_indices(mesh: ArrayMesh, surface: int, vertex_count: int) -> PackedInt32Array:
	var arrays: Array = mesh.surface_get_arrays(surface)
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		indices.resize(vertex_count)
		for index in range(vertex_count):
			indices[index] = index
	return indices

func _head_vertex_flags(skeleton: Skeleton3D, arrays: Array, vertex_count: int) -> PackedByteArray:
	var flags := PackedByteArray()
	flags.resize(vertex_count)
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var head_bones: Dictionary = {}
	for bone_name in ["head", "jaw", "lbrow", "rbrow"]:
		var bone_id := _find_bone_normalized(skeleton, bone_name)
		if bone_id >= 0:
			head_bones[bone_id] = true
	for vertex_index in range(vertex_count):
		var best_weight := -1.0
		var best_bone := -1
		for influence in range(4):
			var offset := vertex_index * 4 + influence
			if offset >= bones.size() or offset >= weights.size():
				continue
			if weights[offset] > best_weight:
				best_weight = weights[offset]
				best_bone = bones[offset]
		flags[vertex_index] = 1 if head_bones.has(best_bone) else 0
	return flags

func _split_head_indices(indices: PackedInt32Array, flags: PackedByteArray, want_head: bool) -> PackedInt32Array:
	var selected := PackedInt32Array()
	for triangle in range(0, indices.size() - 2, 3):
		var a := indices[triangle]
		var b := indices[triangle + 1]
		var c := indices[triangle + 2]
		var triangle_is_head := flags[a] == 1 and flags[b] == 1 and flags[c] == 1
		if triangle_is_head == want_head:
			selected.append(a)
			selected.append(b)
			selected.append(c)
	return selected

func _build_body_mesh_without_head() -> ArrayMesh:
	if _andre_skinned_mesh == null or not (_andre_skinned_mesh.mesh is ArrayMesh):
		return null
	var source_mesh := _andre_skinned_mesh.mesh as ArrayMesh
	var body_mesh := ArrayMesh.new()
	for surface in range(source_mesh.get_surface_count()):
		var arrays: Array = source_mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var flags := _head_vertex_flags(_player_skeleton, arrays, vertices.size())
		var indices := _get_surface_indices(source_mesh, surface, vertices.size())
		var body_indices := _split_head_indices(indices, flags, false)
		if body_indices.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = body_indices
		body_mesh.add_surface_from_arrays(source_mesh.surface_get_primitive_type(surface), arrays)
		var source_material := _andre_skinned_mesh.get_surface_override_material(surface)
		if source_material == null:
			source_material = source_mesh.surface_get_material(surface)
		body_mesh.surface_set_material(body_mesh.get_surface_count() - 1, source_material)
	return body_mesh

func _build_detached_head_mesh(pivot_world: Vector3) -> ArrayMesh:
	if _andre_skinned_mesh == null or not (_andre_skinned_mesh.mesh is ArrayMesh) or _andre_skinned_mesh.skin == null:
		return null
	var source_mesh := _andre_skinned_mesh.mesh as ArrayMesh
	var source_skin := _andre_skinned_mesh.skin
	var head_mesh := ArrayMesh.new()
	var mesh_to_skeleton := _player_skeleton.global_transform.affine_inverse() * _andre_skinned_mesh.global_transform
	for surface in range(source_mesh.get_surface_count()):
		var arrays: Array = source_mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices := _get_surface_indices(source_mesh, surface, vertices.size())
		var flags := _head_vertex_flags(_player_skeleton, arrays, vertices.size())
		var head_indices := _split_head_indices(indices, flags, true)
		if head_indices.is_empty():
			continue
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var baked_positions := PackedVector3Array()
		baked_positions.resize(vertices.size())
		for vertex_index in range(vertices.size()):
			var skinned_point := Vector3.ZERO
			for influence in range(4):
				var offset := vertex_index * 4 + influence
				if offset >= bones.size() or offset >= weights.size() or weights[offset] <= 0.0:
					continue
				var bind_index: int = bones[offset]
				if bind_index < 0 or bind_index >= source_skin.get_bind_count():
					continue
				var bone_id: int = source_skin.get_bind_bone(bind_index)
				if bone_id < 0:
					bone_id = _find_bone_normalized(_player_skeleton, source_skin.get_bind_name(bind_index))
				if bone_id < 0:
					continue
				var skin_transform := _player_skeleton.get_bone_global_pose(bone_id) * source_skin.get_bind_pose(bind_index)
				skinned_point += (skin_transform * (mesh_to_skeleton * vertices[vertex_index])) * weights[offset]
			baked_positions[vertex_index] = _player_skeleton.global_transform * skinned_point - pivot_world
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var surface_tool := SurfaceTool.new()
		surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for vertex_index in head_indices:
			if vertex_index < uvs.size():
				surface_tool.set_uv(uvs[vertex_index])
			surface_tool.add_vertex(baked_positions[vertex_index])
		surface_tool.generate_normals()
		var generated := surface_tool.commit()
		if generated == null or generated.get_surface_count() == 0:
			continue
		head_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, generated.surface_get_arrays(0))
		var source_material := _andre_skinned_mesh.get_surface_override_material(surface)
		if source_material == null:
			source_material = source_mesh.surface_get_material(surface)
		head_mesh.surface_set_material(head_mesh.get_surface_count() - 1, source_material)
	return head_mesh

func _detach_player_head() -> void:
	if _andre_skinned_mesh == null or _player_skeleton == null:
		return
	var body_mesh := _build_body_mesh_without_head()
	var head_bone := _find_bone_normalized(_player_skeleton, "head")
	if body_mesh == null or body_mesh.get_surface_count() == 0 or head_bone < 0:
		return
	_head_rip_position = _player_skeleton.global_transform * _player_skeleton.get_bone_global_pose(head_bone).origin
	var detached_mesh := _build_detached_head_mesh(_head_rip_position)
	if detached_mesh == null or detached_mesh.get_surface_count() == 0:
		return
	_andre_body_copy = _andre_skinned_mesh.duplicate() as MeshInstance3D
	_andre_body_copy.name = "CorpoSemCabeca"
	_andre_body_copy.mesh = body_mesh
	_andre_body_copy.visible = true
	for surface in range(_andre_body_copy.get_surface_override_material_count()):
		_andre_body_copy.set_surface_override_material(surface, null)
	_andre_skinned_mesh.get_parent().add_child(_andre_body_copy)
	_andre_skinned_mesh.visible = false
	_detached_head_anchor = Node3D.new()
	_detached_head_anchor.name = "CabecaArrancada"
	add_child(_detached_head_anchor)
	_detached_head_anchor.global_transform = Transform3D(Basis.IDENTITY, _head_rip_position)
	var head_instance := MeshInstance3D.new()
	head_instance.name = "MalhaCabeca"
	head_instance.mesh = detached_mesh
	head_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_detached_head_anchor.add_child(head_instance)
	var arm_data: Dictionary = _clown_arm_data.get("ShoulderFixR", {})
	if not arm_data.is_empty():
		var bone_id: int = arm_data["bone_id"]
		var tip_local: Vector3 = arm_data["tip"]
		var hand_world := _clown_skeleton.global_transform * (_clown_skeleton.get_bone_global_pose(bone_id) * tip_local)
		_head_hand_offset = _head_rip_position - hand_world
	_head_detached = true
	_status_label.text = "CABEÇA ARRANCADA"
	_create_blood_pool()

func _update_detached_head() -> void:
	if _detached_head_anchor == null:
		return
	var arm_data: Dictionary = _clown_arm_data.get("ShoulderFixR", {})
	if arm_data.is_empty():
		return
	var bone_id: int = arm_data["bone_id"]
	var tip_local: Vector3 = arm_data["tip"]
	var hand_world := _clown_skeleton.global_transform * (_clown_skeleton.get_bone_global_pose(bone_id) * tip_local)
	var attach_weight := _ease(1.7, 2.1, _death_elapsed)
	_detached_head_anchor.global_position = hand_world + _head_hand_offset.lerp(Vector3(0.0, -0.1, 0.0), attach_weight)
	_detached_head_anchor.global_rotation = Vector3(0.0, 0.0, sin(_death_elapsed * 3.0) * 0.08)

func _create_blood_pool() -> void:
	if _blood_pool != null:
		return
	var puddle_mesh := CylinderMesh.new()
	puddle_mesh.top_radius = 0.38
	puddle_mesh.bottom_radius = 0.38
	puddle_mesh.height = 0.012
	puddle_mesh.radial_segments = 32
	var puddle_material := StandardMaterial3D.new()
	puddle_material.albedo_color = Color("#79000c")
	puddle_material.roughness = 0.28
	puddle_material.metallic = 0.05
	_blood_pool = MeshInstance3D.new()
	_blood_pool.name = "PoçaDeSangue"
	_blood_pool.mesh = puddle_mesh
	_blood_pool.material_override = puddle_material
	_blood_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_blood_pool)
	_blood_pool.global_position = Vector3(_player_position.x, 0.018, _player_position.z)

func _ensure_blood_resources() -> void:
	if _blood_drop_mesh == null:
		_blood_drop_mesh = SphereMesh.new()
		_blood_drop_mesh.radius = 0.04
		_blood_drop_mesh.height = 0.08
		_blood_drop_mesh.radial_segments = 8
		_blood_drop_mesh.rings = 6
	if _blood_material == null:
		_blood_material = StandardMaterial3D.new()
		_blood_material.albedo_color = Color("#e0182a")
		_blood_material.roughness = 0.2
		_blood_material.emission_enabled = true
		_blood_material.emission = Color("#85000c")
		_blood_material.emission_energy_multiplier = 0.35

func _spawn_blood_drop(origin: Vector3) -> void:
	_ensure_blood_resources()
	var drop := MeshInstance3D.new()
	drop.name = "GotaDeSangue"
	drop.mesh = _blood_drop_mesh
	drop.material_override = _blood_material
	drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drop)
	drop.global_position = origin + Vector3(randf_range(-0.055, 0.055), randf_range(-0.025, 0.035), randf_range(-0.055, 0.055))
	var velocity := Vector3(randf_range(-0.55, 0.55), randf_range(0.8, 1.8), randf_range(-0.55, 0.55))
	_blood_drops.append({"node": drop, "velocity": velocity, "life": 1.4})

func _update_blood(delta: float) -> void:
	if not _head_detached:
		return
	var neck_origin := _bone_world_position(_player_skeleton, "neck") + Vector3.DOWN * 0.08
	if _death_elapsed < 3.3:
		for drop_index in range(5):
			var origin := neck_origin
			if drop_index >= 3 and _detached_head_anchor != null:
				origin = _detached_head_anchor.global_position + Vector3.DOWN * 0.12
			_spawn_blood_drop(origin)
	for index in range(_blood_drops.size() - 1, -1, -1):
		var particle: Dictionary = _blood_drops[index]
		var drop := particle["node"] as MeshInstance3D
		if not is_instance_valid(drop):
			_blood_drops.remove_at(index)
			continue
		var velocity: Vector3 = particle["velocity"]
		velocity.y -= 9.8 * delta
		drop.global_position += velocity * delta
		particle["velocity"] = velocity
		particle["life"] = float(particle["life"]) - delta
		if drop.global_position.y <= 0.04 or float(particle["life"]) <= 0.0:
			drop.queue_free()
			_blood_drops.remove_at(index)
		else:
			_blood_drops[index] = particle
	if _blood_pool != null:
		var growth := 0.18 + _ease(1.7, 3.0, _death_elapsed) * 0.82
		_blood_pool.scale = Vector3(growth, 1.0, growth)


func _aim_capture_arm(bone_name: String, target_world: Vector3, weight: float) -> void:
	if weight <= 0.001 or not _clown_arm_data.has(bone_name):
		return
	var arm_data: Dictionary = _clown_arm_data[bone_name]
	var bone_id: int = arm_data["bone_id"]
	var tip_local: Vector3 = arm_data["tip"]
	var bone_global := _clown_skeleton.get_bone_global_pose(bone_id)
	var tip_global := bone_global * tip_local
	var source_dir := (tip_global - bone_global.origin).normalized()
	var target_local := _clown_skeleton.global_transform.affine_inverse() * target_world
	var target_dir := (target_local - bone_global.origin).normalized()
	if source_dir.length_squared() < 0.001 or target_dir.length_squared() < 0.001:
		return
	var delta_rotation := Quaternion(source_dir, target_dir)
	var desired_global := delta_rotation * bone_global.basis.get_rotation_quaternion()
	var parent_id := _clown_skeleton.get_bone_parent(bone_id)
	var parent_rotation := Quaternion.IDENTITY
	if parent_id >= 0:
		parent_rotation = _clown_skeleton.get_bone_global_pose(parent_id).basis.get_rotation_quaternion()
	var desired_local := parent_rotation.inverse() * desired_global
	var current_local := _clown_skeleton.get_bone_pose_rotation(bone_id)
	_clown_skeleton.set_bone_pose_rotation(bone_id, current_local.slerp(desired_local, clampf(weight, 0.0, 1.0)))
	_clown_skeleton.force_update_all_bone_transforms()

func _start_death() -> void:
	_caught = true
	_death_elapsed = 0.0
	var toward_player := Vector3(sin(_clown_yaw), 0.0, cos(_clown_yaw))
	var reach_distance := 0.45
	if _clown_skeleton != null and _clown_arm_data.has("ShoulderFixR"):
		var arm_data: Dictionary = _clown_arm_data["ShoulderFixR"]
		var shoulder_id: int = arm_data["bone_id"]
		var shoulder_pose := _clown_skeleton.get_bone_global_pose(shoulder_id)
		var shoulder_world := _clown_skeleton.global_transform * shoulder_pose.origin
		var hand_world := _clown_skeleton.global_transform * (shoulder_pose * (arm_data["tip"] as Vector3))
		var arm_reach := shoulder_world.distance_to(hand_world)
		var vertical_delta := shoulder_world.y - (_player_position.y + 1.25)
		reach_distance = maxf(0.45, sqrt(maxf(0.0, arm_reach * arm_reach * 0.85 - vertical_delta * vertical_delta)))
	_player_position = _clown_position + toward_player * reach_distance
	_player.position = _player_position
	_player.rotation.y = _clown_yaw + PI
	_clown.rotation.y = _clown_yaw
	_status_label.text = "CAPTURADO"
	_play_player_animation("HIT_front", false)
	_play_clown_animation("Clown_Grab_And_Eat", false)
	if _player_anim != null and _player_anim.has_animation("HIT_front"):
		_player_anim.get_animation("HIT_front").loop_mode = Animation.LOOP_NONE
		_player_anim.speed_scale = 1.0
	if _clown_anim != null and _clown_anim.has_animation("Clown_Grab_And_Eat"):
		_clown_anim.get_animation("Clown_Grab_And_Eat").loop_mode = Animation.LOOP_NONE
		_clown_anim.speed_scale = 0.6

func _play_player_animation(name: String, loop := true) -> void:
	if _player_anim == null or not _player_anim.has_animation(name) or name == _last_player_animation:
		return
	_last_player_animation = name
	var clip := _player_anim.get_animation(name)
	clip.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	_player_anim.play(name, 0.15)

func _play_clown_animation(name: String, loop := true) -> void:
	if _clown_anim == null or not _clown_anim.has_animation(name):
		return
	var clip := _clown_anim.get_animation(name)
	clip.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	_clown_anim.play(name, 0.15)

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _update_camera(weight: float) -> void:
	if _camera == null:
		return
	var target: Vector3
	var desired: Vector3
	if _caught:
		var midpoint := (_player_position + _clown_position) * 0.5
		var lift := _ease(1.7, 2.6, _death_elapsed) * 0.4
		var side := _clown_yaw + PI * 0.5 + _death_elapsed * 0.12
		desired = midpoint + Vector3(sin(side) * 4.8, 2.15 + lift, cos(side) * 4.8)
		target = midpoint + Vector3.UP * (1.6 + lift)
	else:
		target = _player_position + Vector3(0.0, 1.0, 0.0)
		desired = _player_position + Vector3(0.0, 7.0, 12.0)
	_camera.global_position = _camera.global_position.lerp(desired, weight)
	_camera.look_at(target, Vector3.UP)

func _update_hud() -> void:
	if _timer_label != null:
		_timer_label.text = "Sobrevivendo: %.1f s" % _elapsed
	if _stamina_bar != null:
		_stamina_bar.value = _stamina * 100.0

func _restart_game() -> void:
	get_tree().reload_current_scene()
