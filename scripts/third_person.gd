extends CharacterBody3D

const MOVE_SPEED := 4.4
const RUN_MULTIPLIER := 1.55
const FOLLOW_RUN_DISTANCE := 6.0
const FOLLOW_WALK_DISTANCE := 4.5
const ACCELERATION := 18.0
const DECELERATION := 22.0
const AIR_DRAG := 0.55
const GRAVITY := 18.0
const CAMERA_DISTANCE := 5.4
const CAMERA_TARGET_HEIGHT := 0.92
const CAMERA_HEIGHT := 1.75
const MODEL_YAW_OFFSET := 0.0
const WALK_ANIMATION := "WALK_civi"
const RUN_ANIMATION := "run_civi"
const CROUCH_ANIMATION := "Player_Sneak"
const JUMP_ANIMATION := "JUMP_launch"
const IDLE_ANIMATION := "IDLE_stance"
const PUNCH_ANIMATION := "FightA_1"
const ANDRE_AXE_SCENE := "res://assets/models/weapons/quaternius_survival/Axe.fbx"
## Full GTA SA unarmed combo chain from ped.ifp (FightA_1 -> FightA_2 -> FightA_3).
const COMBO_ANIMATIONS := ["FightA_1", "FightA_2", "FightA_3"]
const HIT_REACTION_ANIMATIONS := ["HIT_front", "HIT_back", "HIT_L", "HIT_R", "HitA_1", "HitA_2", "HitA_3"]
const MELEE_REACH := 1.65
## Fraction of the current clip after which a new press queues the next hit.
const COMBO_QUEUE_FROM := 0.28
## Extra seconds after a clip ends where a late press still starts the next hit.
const COMBO_GRACE := 0.22
const AXE_CLIP := "AxeChop"
## Golpe de machado do André (duas mãos no cabo), gerado a partir das poses validadas fora do Godot.
const AXE_CLIP_LENGTH := 0.9
## Instante do impacto dentro do clip (o machado chega à frente aqui).
const AXE_IMPACT_TIME := 0.45
## Comprimento final do machado em metros e ponto do cabo (0 = ponta do cabo, 1 = topo da cabeça) que fica na palma.
const AXE_TARGET_LENGTH := 1.05
const AXE_GRIP_FRACTION := 0.28
## Chaves [tempo, x, y, z, w] de rotação local por osso (base: IDLE_stance). Braço direito, esquerdo e coluna.
const AXE_BONE_KEYS := {
    " Spine": [
        [0.00, 0.00073, -0.00146, 0.04639, 0.99892],
        [0.12, 0.00120, -0.00177, 0.03333, 0.99944],
        [0.24, 0.00172, -0.00212, 0.01880, 0.99982],
        [0.30, 0.00197, -0.00229, 0.01153, 0.99993],
        [0.34, 0.00115, -0.00174, 0.03478, 0.99939],
        [0.38, 0.00011, -0.00105, 0.06380, 0.99796],
        [0.42, -0.00101, -0.00031, 0.09509, 0.99547],
        [0.45, -0.00175, 0.00019, 0.11590, 0.99326],
        [0.50, -0.00206, 0.00039, 0.12455, 0.99221],
        [0.56, -0.00225, 0.00052, 0.12974, 0.99155],
        [0.70, -0.00051, -0.00064, 0.08120, 0.99670],
        [0.90, 0.00073, -0.00146, 0.04639, 0.99892]
    ],
    " Spine1": [
        [0.00, 0.02149, 0.02881, -0.05493, 0.99784],
        [0.12, 0.02231, 0.02821, -0.06796, 0.99704],
        [0.24, 0.02322, 0.02754, -0.08242, 0.99595],
        [0.30, 0.02367, 0.02720, -0.08964, 0.99532],
        [0.34, 0.02222, 0.02828, -0.06651, 0.99714],
        [0.38, 0.02038, 0.02960, -0.03755, 0.99865],
        [0.42, 0.01838, 0.03100, -0.00624, 0.99933],
        [0.45, 0.01703, 0.03191, 0.01464, 0.99924],
        [0.50, 0.01647, 0.03229, 0.02334, 0.99907],
        [0.56, 0.01613, 0.03252, 0.02856, 0.99893],
        [0.70, 0.01927, 0.03038, -0.02016, 0.99915],
        [0.90, 0.02149, 0.02881, -0.05493, 0.99784]
    ],
    "Bip01 R Clavicle": [
        [0.00, 0.60592, -0.39023, -0.67763, 0.14629],
        [0.12, 0.60261, -0.44860, -0.61723, 0.23377],
        [0.24, 0.47526, -0.57954, -0.62201, 0.22665],
        [0.30, 0.29283, -0.62553, -0.72263, 0.02785],
        [0.34, 0.30167, -0.64380, -0.70319, 0.00730],
        [0.38, 0.44554, -0.70864, -0.53128, 0.13062],
        [0.42, 0.65224, -0.61924, -0.41446, 0.13907],
        [0.45, 0.72292, -0.54719, -0.42043, 0.03474],
        [0.50, 0.76374, -0.47270, -0.43883, 0.02617],
        [0.56, 0.76192, -0.40055, -0.50894, 0.00405],
        [0.70, 0.70249, -0.41543, -0.55352, 0.16597],
        [0.90, 0.60592, -0.39023, -0.67763, 0.14629]
    ],
    " R UpperArm": [
        [0.00, -0.15611, -0.65338, -0.41527, 0.61341],
        [0.12, -0.14918, -0.66427, -0.45039, 0.57761],
        [0.24, -0.06101, -0.65658, -0.52895, 0.53422],
        [0.30, 0.04831, -0.63850, -0.64044, 0.42404],
        [0.34, 0.08307, -0.63220, -0.65110, 0.41170],
        [0.38, 0.12770, -0.61048, -0.57021, 0.53466],
        [0.42, 0.10847, -0.61085, -0.50706, 0.59832],
        [0.45, 0.13383, -0.62940, -0.50764, 0.57292],
        [0.50, 0.09007, -0.65491, -0.48178, 0.57521],
        [0.56, 0.03895, -0.68334, -0.46113, 0.56470],
        [0.70, -0.07951, -0.69163, -0.45060, 0.55882],
        [0.90, -0.15612, -0.65338, -0.41527, 0.61341]
    ],
    " R ForeArm": [
        [0.00, -0.02332, -0.00402, -0.52706, 0.84950],
        [0.12, -0.02776, -0.06887, -0.76328, 0.64178],
        [0.24, -0.00365, -0.14880, -0.89823, 0.41356],
        [0.30, -0.01868, -0.12865, -0.82271, 0.55339],
        [0.34, -0.00766, -0.15380, -0.74055, 0.65411],
        [0.38, 0.09251, -0.42614, -0.65502, 0.61709],
        [0.42, 0.12605, -0.56230, -0.44448, 0.68583],
        [0.45, 0.14327, -0.49836, -0.16157, 0.83965],
        [0.50, 0.13201, -0.44854, -0.10436, 0.87778],
        [0.56, 0.10708, -0.29139, -0.05376, 0.94907],
        [0.70, 0.02296, -0.17455, -0.43928, 0.88093],
        [0.90, -0.02332, -0.00401, -0.52706, 0.84950]
    ],
    " R Hand": [
        [0.00, 0.74023, 0.10976, -0.00734, 0.66329],
        [0.12, 0.70114, 0.28335, 0.16195, 0.63395],
        [0.24, 0.65619, 0.41697, 0.29221, 0.55693],
        [0.30, 0.59210, 0.47109, 0.41457, 0.50558],
        [0.34, 0.56866, 0.52275, 0.44210, 0.45597],
        [0.38, 0.64842, 0.59438, 0.30851, 0.36205],
        [0.42, 0.70758, 0.57361, 0.22071, 0.34870],
        [0.45, 0.72714, 0.51816, 0.29023, 0.34430],
        [0.50, 0.73667, 0.49011, 0.28003, 0.37242],
        [0.56, 0.72307, 0.45433, 0.31964, 0.41058],
        [0.70, 0.71089, 0.40018, 0.21582, 0.53658],
        [0.90, 0.74023, 0.10975, -0.00734, 0.66329]
    ],
    "Bip01 L Clavicle": [
        [0.00, -0.39124, 0.09877, -0.90912, -0.10333],
        [0.12, -0.58705, 0.17738, -0.78966, 0.01864],
        [0.24, -0.58986, 0.22736, -0.77370, 0.04190],
        [0.30, -0.50035, 0.25929, -0.82588, -0.01866],
        [0.34, -0.51357, 0.23838, -0.82425, -0.00586],
        [0.38, -0.61906, 0.15935, -0.76776, 0.04372],
        [0.42, -0.67218, 0.09853, -0.73230, 0.04690],
        [0.45, -0.61798, 0.14713, -0.77145, 0.03633],
        [0.50, -0.65918, 0.13715, -0.73686, 0.06091],
        [0.56, -0.67963, 0.13981, -0.71562, 0.08021],
        [0.70, -0.66697, 0.12349, -0.73001, 0.08356],
        [0.90, -0.39124, 0.09877, -0.90912, -0.10333]
    ],
    " L UpperArm": [
        [0.00, 0.24543, 0.50534, -0.37477, 0.73753],
        [0.12, 0.24142, 0.61118, -0.47296, 0.58693],
        [0.24, 0.23820, 0.59795, -0.53571, 0.54656],
        [0.30, 0.18716, 0.60149, -0.59535, 0.49874],
        [0.34, 0.21063, 0.60287, -0.58652, 0.49817],
        [0.38, 0.29663, 0.59237, -0.52724, 0.53210],
        [0.42, 0.33975, 0.58867, -0.49545, 0.54090],
        [0.45, 0.30157, 0.59415, -0.52823, 0.52632],
        [0.50, 0.31968, 0.58762, -0.50221, 0.54799],
        [0.56, 0.32116, 0.59059, -0.48174, 0.56213],
        [0.70, 0.30786, 0.62118, -0.43352, 0.57569],
        [0.90, 0.24543, 0.50534, -0.37477, 0.73753]
    ],
    " L ForeArm": [
        [0.00, 0.05208, -0.01472, -0.20712, 0.97682],
        [0.12, 0.06280, 0.04468, -0.48180, 0.87288],
        [0.24, 0.06316, 0.04690, -0.73936, 0.66869],
        [0.30, 0.06056, 0.02588, -0.78717, 0.61321],
        [0.34, 0.06119, 0.04451, -0.82352, 0.56222],
        [0.38, 0.06502, 0.11063, -0.86229, 0.48989],
        [0.42, 0.06911, 0.16325, -0.85943, 0.47953],
        [0.45, 0.06543, 0.12098, -0.87050, 0.47255],
        [0.50, 0.06713, 0.13006, -0.84736, 0.51045],
        [0.56, 0.06852, 0.12658, -0.79438, 0.59013],
        [0.70, 0.06917, 0.11272, -0.56625, 0.81356],
        [0.90, 0.05208, -0.01472, -0.20712, 0.97682]
    ],
    " L Hand": [
        [0.00, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.12, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.24, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.30, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.34, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.38, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.42, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.45, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.50, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.56, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.70, -0.70227, 0.07008, 0.08571, 0.70325],
        [0.90, -0.70227, 0.07008, 0.08571, 0.70325]
    ]
}
## Machado guardado: transformação (espaço do quadril) do sistema de eixos da mão para o osso ' Pelvis'.
const AXE_WAIST_TRANSFORM := Transform3D(Basis(Vector3(-0.18199, 0.98167, -0.05656), Vector3(0.24087, -0.01126, -0.97049), Vector3(-0.95334, -0.19024, -0.23440)), Vector3(0.02353, -0.17299, -0.19390))
const JUMP_VELOCITY := 7.0
const JUMP_FORWARD_IMPULSE := 3.0
const JUMP_BUFFER_SECONDS := 0.14
const COYOTE_SECONDS := 0.12
const ANALOG_DEADZONE := 0.05
const MIN_ANALOG_SPEED := 0.18
const ANALOG_RUN_ON_THRESHOLD := 0.84
const ANALOG_RUN_OFF_THRESHOLD := 0.72
const NPC_SIMULATION_DISTANCE := 90.0
const VEHICLE_SIMULATION_DISTANCE := 120.0
const DISTANCE_LOD_INTERVAL := 0.5
const LOADING_ART_PATH := "res://assets/template/ui/loading_gta.png"
const MAP_READY_HOLD_SECONDS := 0.8
const CAMERA_FOV_DEFAULT := 58.0
const CAMERA_FOV_AIM := 36.0
const CAMERA_FOV_LERP_SPEED := 12.0
const CAMERA_AIM_DISTANCE := 1.85
const CAMERA_AIM_HEIGHT := 1.55
const CAMERA_AIM_SHOULDER_OFFSET := 0.72
const CAMERA_AIM_LOOK_AHEAD := 8.0
const CAMERA_AIM_LERP_SPEED := 9.0

@onready var andre_visual: Node3D = $AndreVisual
@onready var dg_actor: CharacterBody3D = get_node_or_null("../DGCharacter") as CharacterBody3D
@onready var dg_visual: Node3D = null
var visual: Node3D
@onready var camera: Camera3D = $Camera3D
@onready var joystick: AndreVirtualJoystick = $"../HUD/Root/TouchJoystick"
@onready var movement_label: Label = get_node_or_null("../HUD/Root/MovementLabel") as Label
@onready var coordinates_label: Label = $"../HUD/Root/CoordinatesLabel"
@onready var run_button: Button = $"../HUD/Root/RunButton"
@onready var crouch_button: Button = $"../HUD/Root/CrouchButton"
@onready var jump_button: Button = $"../HUD/Root/JumpButton"
@onready var action_button: Button = $"../HUD/Root/ActionButton"
@onready var wolf_button: Button = get_node_or_null("../HUD/Root/WolfButton") as Button
@onready var armor_button: Button = get_node_or_null("../HUD/Root/ArmorButton") as Button
var follow_button: Button = null
@onready var ride_button: Button = get_node_or_null("../HUD/Root/RideButton") as Button
@onready var fps_label: Label = $"../HUD/Root/FPSCounter"
@onready var gorece: GoreceNpc = get_node_or_null("../GoreceNPC") as GoreceNpc
@onready var casual_woman: CharacterBody3D = get_node_or_null("../CasualWomanNPC") as CharacterBody3D
@onready var knight_warrior: CharacterBody3D = get_node_or_null("../KnightWarriorNPC") as CharacterBody3D
@onready var archer_warrior: CharacterBody3D = get_node_or_null("../ArcherWarriorNPC") as CharacterBody3D
@onready var modular_ranger: CharacterBody3D = get_node_or_null("../ModularRangerNPC") as CharacterBody3D
@onready var horse: CharacterBody3D = get_node_or_null("../HorseMount") as CharacterBody3D

var _crosshair: Control
var _level_up_button: Button
var _level_up_panel: PanelContainer
var _level_up_points_label: Label
var _level_up_rows: Dictionary = {}  # skill_key -> {label, button}
var _joystick_value := Vector2.ZERO
var _camera_yaw := 0.0
var _camera_pitch := 0.16
var _aim_fov_active := false
var _rotating_mouse := false
var _camera_touch_id := -1
var _last_camera_touch := Vector2.ZERO
var _running := false
var _analog_sprinting := false
var _crouching := false
var _jump_requested := false
var _jumping := false
var _spawn_grounded := false
var _spawn_wait_elapsed := 0.0
const SPAWN_MAP_WAIT_SECONDS := 3.0
var _jump_buffer_remaining := 0.0
var _coyote_remaining := 0.0
var _animation_player: AnimationPlayer
var _neck_skeleton: Skeleton3D
var _neck_bone := -1
var _neck_look_angle := 0.0
var _was_walking := false
var _playing_animation := ""
var _action_busy := false
var _dead := false
var _grabbed_by_clown := false
var _combo_index := 0
var _combo_queued := false
var _combo_holding := false
var _combo_clip_length := 0.0
var _combo_elapsed := 0.0
var _combo_tween: Tween
var _combo_strike_resolved := false
var _axe_attachment: BoneAttachment3D
var _axe_node: Node3D
var _axe_fit_transform := Transform3D.IDENTITY
var _axe_stowed := false
var _axe_waist_attachment: BoneAttachment3D
var _stow_button: Button
var _carried_wood: MeshInstance3D
var _wood_button: Button
var _active_character := 0 # 0 Andre, 1 Gorece, 2 DG, 3 mulher, 4 guerreiro, 5 arqueiro, 6 Ranger modular
var _mounted_horse: Node3D
var _follow_enabled := false
var _auto_mount_hilux_armed := false
var _mic_toggle_in_progress := false
var _follow_bike_target: Node3D
var _follow_vehicle: Node3D
var _online_mode := false
var _distance_lod_elapsed := DISTANCE_LOD_INTERVAL
var _map_loading_layer: CanvasLayer
var _map_loading_status: Label
var _map_loading_progress: ProgressBar
var _map_loading_percent: Label
var _map_ready_elapsed := 0.0
var _stuck_elapsed := 0.0
var _stuck_probe_position := Vector3.ZERO
var _fps_elapsed := 0.0

func _ready() -> void:
    process_priority = 100
    visual = andre_visual
    visible = true
    if andre_visual != null:
        andre_visual.visible = true
    if movement_label != null:
        movement_label.visible = false
        movement_label.text = ""
    if joystick != null:
        joystick.changed.connect(_on_joystick_changed)
    if run_button != null:
        run_button.toggle_mode = true
        run_button.set_pressed_no_signal(false)
        run_button.text = "CORRER"
        run_button.toggled.connect(_on_run_button_toggled)
    if crouch_button != null:
        crouch_button.toggled.connect(_on_crouch_toggled)
    if jump_button != null:
        jump_button.button_down.connect(_on_jump_button_down)
    if action_button != null:
        action_button.button_down.connect(_on_action_button_down)
        action_button.button_up.connect(_on_action_button_up)
        action_button.pressed.connect(_on_action_button_pressed)
    _setup_archer_crosshair()
    _setup_level_up_ui()
    _setup_stow_ui()
    _setup_wood_ui()
    _refresh_fps_label()
    _register_remote_hud_elements()
    if camera != null:
        camera.current = true
        camera.add_to_group("graphics_camera")
    GraphicsSettings.apply()
    _animation_player = _find_animation_player(visual)
    _setup_andre_axe()
    _apply_black_shoes()
    _apply_orange_clothes()
    _apply_dark_skin()
    _apply_black_beard()
    _apply_black_hair()
    _create_blue_eyes()
    _setup_neck_look()
    _configure_player_animations()
    _apply_session_settings()
    _apply_selected_map_spawn()
    _update_camera()

func _register_remote_hud_elements() -> void:
    var scene_root := get_parent()
    if scene_root == null:
        return
    var hud_root := scene_root.get_node_or_null("HUD/Root") as Control
    if hud_root == null:
        return
    RemoteUIConfig.register_element("hud.root", hud_root)
    var elements := {
        "hud.vehicle_panel": hud_root.get_node_or_null("VehiclePanel"),
        "hud.coordinates": hud_root.get_node_or_null("CoordinatesLabel"),
        "hud.camera_hint": hud_root.get_node_or_null("CameraHint"),
        "hud.touch_joystick": hud_root.get_node_or_null("TouchJoystick"),
        "hud.touch_label": hud_root.get_node_or_null("TouchJoystick/TouchLabel"),
        "hud.run": hud_root.get_node_or_null("RunButton"),
        "hud.crouch": hud_root.get_node_or_null("CrouchButton"),
        "hud.jump": hud_root.get_node_or_null("JumpButton"),
        "hud.action": hud_root.get_node_or_null("ActionButton"),
        "hud.wolf": hud_root.get_node_or_null("WolfButton"),
        "hud.armor": hud_root.get_node_or_null("ArmorButton"),
        "hud.ride": hud_root.get_node_or_null("RideButton"),
        "hud.gps": hud_root.get_node_or_null("GPSAutopilot"),
    }
    for element_id: String in elements:
        var element_node := elements[element_id] as Node
        if element_node != null:
            RemoteUIConfig.register_element(element_id, element_node)

func _update_ride_interaction_button() -> void:
    if not is_instance_valid(ride_button):
        return
    var scene_root := get_parent()
    if scene_root == null:
        ride_button.visible = false
        ride_button.disabled = true
        return

    # Já montado no cavalo: botão fica visível para descer.
    if is_instance_valid(_mounted_horse):
        ride_button.text = "DESCER DO CAVALO"
        ride_button.disabled = false
        ride_button.visible = true
        return

    var active_position := _active_position()
    var selected_vehicle: Node3D
    var selected_is_ridden := false
    var nearest_distance := INF
    for candidate: Node in scene_root.get_children():
        if candidate == self or not candidate.has_method("is_riding"):
            continue
        # Veiculos estacionados fora do mapa (invisiveis) nao devem gerar botao.
        if candidate is Node3D and not (candidate as Node3D).visible:
            continue
        if candidate.has_method("is_ai_following") and bool(candidate.call("is_ai_following")):
            continue
        var is_ridden := bool(candidate.call("is_riding"))
        if is_ridden:
            selected_vehicle = candidate as Node3D
            selected_is_ridden = true
            break
        # Distância direta (fallback) além de is_near_player — evita sumir o botão
        # se o avatar ativo (arqueiro/guerreiro) tiver posição atrasada um frame.
        var vehicle_node := candidate as Node3D
        if vehicle_node == null:
            continue
        var near := false
        if candidate.has_method("is_near_player"):
            near = bool(candidate.call("is_near_player"))
        var distance := active_position.distance_to(vehicle_node.global_position)
        if not near:
            # Raio generoso para o cavalo e veículos (~12 m no plano XZ).
            var flat := Vector3(active_position.x - vehicle_node.global_position.x, 0.0, active_position.z - vehicle_node.global_position.z)
            near = flat.length() <= 12.0
        if not near:
            continue
        if distance < nearest_distance:
            nearest_distance = distance
            selected_vehicle = vehicle_node

    if selected_vehicle == null:
        if _horse_ride_candidate():
            ride_button.text = "MONTAR CAVALO"
            ride_button.disabled = false
            ride_button.visible = true
            return
        ride_button.visible = false
        ride_button.disabled = true
        return

    var vehicle_name := String(selected_vehicle.get("vehicle_display_name")).strip_edges()
    if vehicle_name.is_empty():
        vehicle_name = String(selected_vehicle.name)
    if selected_is_ridden:
        if vehicle_name.to_upper().contains("CAVALO"):
            ride_button.text = "DESCER DO CAVALO"
        else:
            ride_button.text = "SAIR DA " + vehicle_name
    else:
        if vehicle_name.to_upper().contains("CAVALO"):
            ride_button.text = "MONTAR CAVALO"
        else:
            ride_button.text = "DIRIGIR " + vehicle_name
    ride_button.disabled = false
    ride_button.visible = true

const HORSE_RIDE_DISTANCE := 10.0

# Cavalo livre e personagem ativo a menos de HORSE_RIDE_DISTANCE no plano XZ.
func _horse_ride_candidate() -> bool:
    if not is_instance_valid(horse):
        return false
    if bool(horse.call("is_riding")):
        return false
    var actor := get_network_avatar()
    if actor == null:
        actor = self
    var flat := Vector3(actor.global_position.x - horse.global_position.x, 0.0, actor.global_position.z - horse.global_position.z)
    return flat.length() <= HORSE_RIDE_DISTANCE

func _on_shared_ride_button_pressed() -> void:
    var scene_root := get_parent()
    if scene_root == null:
        return
    # Primeiro procura uma viatura já ocupada: este é o caminho de saída e
    # não depende da distância depois que o veículo começou a mover-se.
    for candidate: Node in scene_root.get_children():
        if candidate == self or not candidate.has_method("is_riding") or not candidate.has_method("toggle_riding_from_universal"):
            continue
        if bool(candidate.call("is_riding")):
            candidate.call("toggle_riding_from_universal")
            return
    if _horse_ride_candidate():
        var rider := get_network_avatar()
        if rider == null:
            rider = self
        if horse.call("mount_actor", rider):
            return
    var active_position := _active_position()
    var nearest: Node3D
    var nearest_distance := INF
    for candidate: Node in scene_root.get_children():
        if candidate == self or not candidate.has_method("is_near_player") or not candidate.has_method("toggle_riding_from_universal"):
            continue
        if not bool(candidate.call("is_near_player")):
            continue
        var vehicle := candidate as Node3D
        if vehicle == null:
            continue
        var distance := active_position.distance_to(vehicle.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = vehicle
    if nearest != null:
        nearest.call("toggle_riding_from_universal")

func _apply_selected_map_spawn() -> void:
    global_position = Vector3(0.0, 1.2, 0.0)
    velocity = Vector3.ZERO
    _spawn_grounded = true
    _spawn_wait_elapsed = 0.0

func restore_vehicle_exit_pose(heading: float) -> void:
    # O Player permanece sem rotação durante o gameplay; somente o visual
    # aponta para a direção de saída. Isso evita que a pose de desembarque da
    # moto seja reaplicada pelo AnimationPlayer no primeiro passo.
    global_rotation = Vector3.ZERO
    velocity = Vector3.ZERO
    if visual != null:
        visual.global_rotation = Vector3(0.0, heading, 0.0)
    _camera_yaw = heading
    _playing_animation = ""
    if _animation_player != null:
        _animation_player.stop()
        _play_animation(IDLE_ANIMATION)

func _find_spawn_vehicle(vehicle_id: String) -> Node3D:
    for child: Node in get_parent().get_children():
        if child is Node3D and str(child.get("network_vehicle_id")) == vehicle_id:
            return child as Node3D
    return null

func _apply_session_settings() -> void:
    _online_mode = false
    _active_character = 0

func set_active_character(_character_index: int) -> void:
    _active_character = 0
    _running = false
    _analog_sprinting = false
    _crouching = false
    visual = andre_visual
    _animation_player = _find_animation_player(visual)
    _configure_player_animations()
    if andre_visual != null:
        andre_visual.visible = true
    if run_button != null:
        run_button.set_pressed_no_signal(false)
        run_button.text = "CORRER"
    if action_button != null:
        action_button.text = "ATACAR"
    _update_camera()

func _set_only_selected_character_visible() -> void:
    _active_character = 0
    visible = true
    if andre_visual != null:
        andre_visual.visible = true

func _configure_player_animations() -> void:
    if _animation_player == null:
        return
    for animation_name in [WALK_ANIMATION, RUN_ANIMATION, CROUCH_ANIMATION, IDLE_ANIMATION]:
        if _animation_player.has_animation(animation_name):
            _animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
    if _animation_player.has_animation(JUMP_ANIMATION):
        _animation_player.get_animation(JUMP_ANIMATION).loop_mode = Animation.LOOP_NONE
    for punch_name in COMBO_ANIMATIONS:
        if _animation_player.has_animation(punch_name):
            _animation_player.get_animation(punch_name).loop_mode = Animation.LOOP_NONE

func _active_control_actor() -> Node3D:
    match _active_character:
        3:
            return casual_woman
        4:
            return knight_warrior
        5:
            return archer_warrior
        6:
            return modular_ranger
    return null

func _active_actor_visual() -> Node3D:
    var actor := _active_control_actor()
    if actor == null:
        return null
    if actor == casual_woman and actor.has_method("is_wolf_form") and bool(actor.call("is_wolf_form")):
        var transformed_visual := actor.get("visual") as Node3D
        if transformed_visual != null:
            return transformed_visual
    for child: Node in actor.get_children():
        if child is Node3D and String(child.name).ends_with("Visual"):
            return child as Node3D
    return actor.get_node_or_null("Visual") as Node3D

func _active_position() -> Vector3:
    var actor := get_network_avatar()
    return actor.global_position if actor != null else global_position

func get_network_avatar() -> Node3D:
    if _active_character == 1:
        return gorece
    if _active_character == 2 and dg_actor != null:
        return dg_actor
    if _active_character >= 3:
        return _active_control_actor()
    return self

func get_network_character_id() -> String:
    if _active_character == 1:
        return "gorece"
    if _active_character == 2:
        return "dg"
    if _active_character == 3:
        return "wolf" if casual_woman != null and casual_woman.has_method("is_wolf_form") and bool(casual_woman.call("is_wolf_form")) else "woman"
    if _active_character == 4:
        return "warrior"
    if _active_character == 5:
        return "archer"
    if _active_character == 6:
        return "ranger"
    return "andre"

func set_horse_mount_state(mount: Node3D, mounted: bool) -> void:
    if mounted:
        _mounted_horse = mount
        if _mounted_horse.has_method("set_joystick_value"):
            _mounted_horse.call("set_joystick_value", _joystick_value)
        if _mounted_horse.has_method("set_camera_yaw"):
            _mounted_horse.call("set_camera_yaw", _camera_yaw)
        if _mounted_horse.has_method("set_running"):
            _mounted_horse.call("set_running", _running or _analog_sprinting)
        _jump_requested = false
        if ride_button != null:
            ride_button.text = "DESCER DO CAVALO"
            ride_button.disabled = false
            ride_button.visible = true
    elif _mounted_horse == mount:
        _mounted_horse = null
        _running = false
        _analog_sprinting = false
        if ride_button != null:
            ride_button.text = "MONTAR CAVALO"
            ride_button.disabled = false
            ride_button.visible = true
        var actor: Node = gorece if _active_character == 1 else _active_control_actor()
        if actor != null and actor.has_method("set_player_controlled"):
            actor.call("set_player_controlled", true)

func _mounted_horse_physics(delta: float) -> bool:
    if not is_instance_valid(_mounted_horse):
        return false
    if _mounted_horse.has_method("set_joystick_value"):
        _mounted_horse.call("set_joystick_value", _joystick_value)
    if _mounted_horse.has_method("set_camera_yaw"):
        _mounted_horse.call("set_camera_yaw", _camera_yaw)
    if _mounted_horse.has_method("set_running"):
        _mounted_horse.call("set_running", _running or _analog_sprinting)
    # O cavalo possui seu próprio CharacterBody3D; o Player vira apenas o
    # controlador/câmera e não pode aplicar uma segunda gravidade.
    velocity = Vector3.ZERO
    return true

func _physics_process(delta: float) -> void:
    if _dead or _grabbed_by_clown:
        velocity = Vector3.ZERO
        return
    if not is_instance_valid(visual):
        return
    if _map_loading_layer != null:
        velocity = Vector3.ZERO
        return
    if _mounted_horse_physics(delta):
        return
    if _active_character == 2 and dg_actor != null:
        _physics_process_dg(delta)
        return
    if not is_zero_approx(rotation.y) or not is_zero_approx(rotation.x) or not is_zero_approx(rotation.z):
        rotation = Vector3.ZERO
    if not _spawn_grounded:
        _spawn_grounded = true
    if is_on_floor():
        _coyote_remaining = COYOTE_SECONDS
    else:
        _coyote_remaining = maxf(0.0, _coyote_remaining - delta)
    if _jump_requested:
        _jump_buffer_remaining = maxf(0.0, _jump_buffer_remaining - delta)
        if _jump_buffer_remaining <= 0.0:
            _jump_requested = false
    if _active_character == 1:
        # Veículos só entram pelo botão compartilhado; seguir não pode montar
        # automaticamente quando o personagem passa perto de um carro.
        if _follow_enabled and not is_instance_valid(_follow_vehicle):
            _physics_follow_companion(delta)
        return
    var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    if _joystick_value.length() > 0.05:
        input_vector = _joystick_value

    var run_from_look := _running and not _crouching and not _action_busy and input_vector.length() <= 0.05
    if run_from_look:
        # Com CORRER ativo, soltar o analógico mantém o personagem em corrida
        # na direção para a qual a câmara está apontada.
        input_vector = Vector2(0.0, -1.0)
    var analog_sprinting := _update_analog_sprinting()
    var sprinting := (_running or analog_sprinting) and not _crouching
    var analog_strength: float = 1.0 if run_from_look else clampf(input_vector.length(), 0.0, 1.0)
    var direction: Vector3 = _camera_relative_direction(input_vector)
    var walking: bool = (run_from_look or analog_strength > ANALOG_DEADZONE) and direction.length_squared() > 0.001
    if walking:
        direction = direction.normalized()
        var analog_speed_factor: float = 1.0 if sprinting else lerpf(MIN_ANALOG_SPEED, 1.0, analog_strength)
        var crouch_factor: float = 0.55 if _crouching else 1.0
        var current_speed: float = MOVE_SPEED * analog_speed_factor * crouch_factor * (RUN_MULTIPLIER if sprinting else 1.0)
        velocity.x = move_toward(velocity.x, direction.x * current_speed, ACCELERATION * delta)
        velocity.z = move_toward(velocity.z, direction.z * current_speed, ACCELERATION * delta)
    else:
        var horizontal_drag: float = DECELERATION if is_on_floor() else AIR_DRAG
        velocity.x = move_toward(velocity.x, 0.0, horizontal_drag * delta)
        velocity.z = move_toward(velocity.z, 0.0, horizontal_drag * delta)

    # Face the direction the body is actually travelling.  Turning directly
    # toward the stick/input made the run cycle look twisted during curves,
    # because the animation was still moving along the previous velocity.
    var facing := Vector3(velocity.x, 0.0, velocity.z)
    if facing.length_squared() < 0.01 and walking:
        facing = direction
    if facing.length_squared() > 0.01:
        _face_visual_toward(facing.normalized(), delta, 12.0)

    if _jump_requested and not _crouching and (is_on_floor() or _coyote_remaining > 0.0):
        velocity.y = JUMP_VELOCITY
        var jump_direction: Vector3 = direction.normalized() if walking else -visual.global_transform.basis.z
        jump_direction.y = 0.0
        if jump_direction.length_squared() > 0.001:
            jump_direction = jump_direction.normalized()
            velocity.x += jump_direction.x * JUMP_FORWARD_IMPULSE
            velocity.z += jump_direction.z * JUMP_FORWARD_IMPULSE
        _jumping = true
        _jump_requested = false
        _jump_buffer_remaining = 0.0
        _coyote_remaining = 0.0
    elif is_on_floor():
        velocity.y = -0.25
    else:
        velocity.y -= GRAVITY * delta
    move_and_slide()
    _update_stuck_recovery(delta, walking)
    var void_guard := get_node_or_null("../MapStreamer")
    if void_guard != null and void_guard.has_method("guard_body_from_void") and bool(void_guard.call("guard_body_from_void", self)):
        _jumping = false
        _coyote_remaining = 0.0
    if _jumping and is_on_floor() and velocity.y <= 0.0:
        _jumping = false
        if _animation_player != null and _playing_animation == JUMP_ANIMATION:
            _animation_player.stop()
            _playing_animation = ""
    _update_walk_animation(walking, analog_strength, sprinting)

func _physics_process_dg(delta: float) -> void:
    # O DG possui um CharacterBody3D próprio. Antes ele era apenas filho visual
    # do Player, por isso herdava cada deslocamento do André.
    if not dg_actor.is_on_floor():
        dg_actor.velocity.y -= GRAVITY * delta
    else:
        dg_actor.velocity.y = -0.25

    var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    if _joystick_value.length() > 0.05:
        input_vector = _joystick_value
    var run_from_look := _running and not _crouching and not _action_busy and input_vector.length() <= 0.05
    if run_from_look:
        input_vector = Vector2(0.0, -1.0)
    var analog_sprinting := _update_analog_sprinting()
    var sprinting := (_running or analog_sprinting) and not _crouching
    var analog_strength: float = 1.0 if run_from_look else clampf(input_vector.length(), 0.0, 1.0)
    var direction := _camera_relative_direction(input_vector)
    var walking := (run_from_look or analog_strength > ANALOG_DEADZONE) and direction.length_squared() > 0.001
    if walking:
        direction = direction.normalized()
        var analog_speed_factor: float = 1.0 if sprinting else lerpf(MIN_ANALOG_SPEED, 1.0, analog_strength)
        var crouch_factor: float = 0.55 if _crouching else 1.0
        var current_speed := MOVE_SPEED * analog_speed_factor * crouch_factor * (RUN_MULTIPLIER if sprinting else 1.0)
        dg_actor.velocity.x = move_toward(dg_actor.velocity.x, direction.x * current_speed, ACCELERATION * delta)
        dg_actor.velocity.z = move_toward(dg_actor.velocity.z, direction.z * current_speed, ACCELERATION * delta)
    else:
        var horizontal_drag := DECELERATION if dg_actor.is_on_floor() else AIR_DRAG
        dg_actor.velocity.x = move_toward(dg_actor.velocity.x, 0.0, horizontal_drag * delta)
        dg_actor.velocity.z = move_toward(dg_actor.velocity.z, 0.0, horizontal_drag * delta)

    var facing := Vector3(dg_actor.velocity.x, 0.0, dg_actor.velocity.z)
    if facing.length_squared() < 0.01 and walking:
        facing = direction
    if facing.length_squared() > 0.01:
        _face_visual_toward(facing.normalized(), delta, 12.0)

    if _jump_requested and not _crouching and dg_actor.is_on_floor():
        dg_actor.velocity.y = JUMP_VELOCITY
        _jump_requested = false
    dg_actor.move_and_slide()
    _update_walk_animation(walking, analog_strength, sprinting)

func _update_stuck_recovery(delta: float, has_input: bool) -> void:
    if _active_character >= 2 or not has_input:
        _stuck_elapsed = 0.0
        _stuck_probe_position = global_position
        return
    var moved := global_position.distance_to(_stuck_probe_position)
    _stuck_probe_position = global_position
    if moved > 0.035:
        _stuck_elapsed = 0.0
        return
    _stuck_elapsed += delta
    if _stuck_elapsed < 0.85:
        return
    var map_streamer := get_node_or_null("../MapStreamer")
    if map_streamer != null and map_streamer.has_method("unstick_body"):
        map_streamer.call("unstick_body", self)
    _stuck_elapsed = 0.0
    _stuck_probe_position = global_position

func _process(_delta: float) -> void:
    _sync_andre_dg_pair()
    _fps_elapsed += _delta
    if _fps_elapsed >= 0.25:
        _fps_elapsed = 0.0
        _refresh_fps_label()
    # Sincroniza yaw/pitch no arqueiro antes do aim assist, para a busca de alvo usar a mira atual.
    if _aim_fov_active and _active_character == 5 and archer_warrior != null:
        if archer_warrior.has_method("set_camera_yaw"):
            archer_warrior.call("set_camera_yaw", _camera_yaw)
        if archer_warrior.has_method("set_camera_pitch"):
            archer_warrior.call("set_camera_pitch", _camera_pitch)
        _apply_archer_camera_assist(_delta)
    _update_map_loading_screen(_delta)
    _update_follow_vehicle()
    if is_instance_valid(_mounted_horse) and is_finite(_mounted_horse.global_position.x) and is_finite(_mounted_horse.global_position.y) and is_finite(_mounted_horse.global_position.z) and _mounted_horse.global_position.y > -25.0:
        if _mounted_horse.has_method("set_camera_yaw"):
            _mounted_horse.call("set_camera_yaw", _camera_yaw)
        # Arqueiro montado precisa do yaw/pitch da câmera para girar o tronco e atirar.
        if _active_character == 5 and archer_warrior != null:
            if archer_warrior.has_method("set_camera_yaw"):
                archer_warrior.call("set_camera_yaw", _camera_yaw)
            if archer_warrior.has_method("set_camera_pitch"):
                archer_warrior.call("set_camera_pitch", _camera_pitch)
        _update_camera_for(_mounted_horse.global_position + Vector3.UP * 1.3)
    elif is_instance_valid(_mounted_horse):
        if _mounted_horse.has_method("dismount_actor"):
            _mounted_horse.call("dismount_actor")
        _mounted_horse = null
        _update_camera()
    elif _active_character == 1:
        gorece.camera_yaw = _camera_yaw
        gorece.camera_pitch = _camera_pitch
        _update_camera_for(gorece.global_position)
    elif _active_character == 2 and dg_actor != null:
        _update_camera_for(dg_actor.global_position)
    elif _active_character >= 3:
        var active_actor := _active_control_actor()
        if active_actor != null:
            active_actor.call("set_camera_yaw", _camera_yaw)
            active_actor.call("set_camera_pitch", _camera_pitch)
            _update_camera_for(active_actor.global_position)
    else:
        _update_camera()
    _update_coordinates_label()
    _update_neck_look(_delta)
    _distance_lod_elapsed += _delta
    if _distance_lod_elapsed >= DISTANCE_LOD_INTERVAL:
        _distance_lod_elapsed = 0.0
        _update_distance_lod()
    if _action_busy:
        _combo_elapsed += _delta
        _update_combo_chain()
    _update_ride_interaction_button()

func _sync_andre_dg_pair() -> void:
    if andre_visual == null or dg_visual == null:
        return
    andre_visual.visible = _active_character == 0
    dg_visual.visible = _active_character == 2
    var idle_targets: Array[Node3D] = []
    if _active_character == 0:
        idle_targets.append(dg_visual)
    elif _active_character == 2:
        idle_targets.append(andre_visual)
    for target: Node3D in idle_targets:
        var player := _find_animation_player(target)
        if player != null and player.has_animation(IDLE_ANIMATION):
            if player.current_animation != IDLE_ANIMATION or not player.is_playing():
                player.get_animation(IDLE_ANIMATION).loop_mode = Animation.LOOP_LINEAR
                player.play(IDLE_ANIMATION)
func _refresh_fps_label() -> void:
    if fps_label == null:
        return
    var fps := int(round(Engine.get_frames_per_second()))
    fps_label.text = "FPS: %d" % fps
    fps_label.add_theme_color_override("font_color", Color("ff5c5c") if fps < 25 else Color("62e886"))

func _show_map_loading_screen() -> void:
    _map_loading_layer = CanvasLayer.new()
    _map_loading_layer.name = "MapLoadingLayer"
    _map_loading_layer.layer = 100
    add_child(_map_loading_layer)

    var overlay := Control.new()
    overlay.name = "MapLoadingScreen"
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    _map_loading_layer.add_child(overlay)

    var image := TextureRect.new()
    image.texture = load(LOADING_ART_PATH) as Texture2D
    image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    image.mouse_filter = Control.MOUSE_FILTER_IGNORE
    overlay.add_child(image)

    var shade := ColorRect.new()
    shade.color = Color(0.02, 0.03, 0.05, 0.48)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    overlay.add_child(shade)

    var bottom := VBoxContainer.new()
    bottom.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
    bottom.position = Vector2(-300, -160)
    bottom.size = Vector2(600, 130)
    bottom.add_theme_constant_override("separation", 10)
    overlay.add_child(bottom)

    var title := Label.new()
    title.text = "CARREGANDO A CIDADE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    title.add_theme_color_override("font_color", Color.WHITE)
    bottom.add_child(title)

    _map_loading_status = Label.new()
    _map_loading_status.text = "Carregando o mapa e as colisões iniciais..."
    _map_loading_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _map_loading_status.add_theme_font_size_override("font_size", 16)
    _map_loading_status.add_theme_color_override("font_color", Color("f6d58a"))
    bottom.add_child(_map_loading_status)

    _map_loading_progress = ProgressBar.new()
    _map_loading_progress.custom_minimum_size = Vector2(0, 24)
    _map_loading_progress.max_value = 100.0
    _map_loading_progress.show_percentage = false
    bottom.add_child(_map_loading_progress)

    _map_loading_percent = Label.new()
    _map_loading_percent.text = "Aguarde..."
    _map_loading_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _map_loading_percent.add_theme_font_size_override("font_size", 20)
    _map_loading_percent.add_theme_color_override("font_color", Color.WHITE)
    bottom.add_child(_map_loading_percent)

func _update_map_loading_screen(delta: float) -> void:
    if _map_loading_layer == null:
        return
    var map_streamer := get_node_or_null("../MapStreamer")
    var map_loaded := map_streamer != null and map_streamer.has_method("is_start_area_loaded") and bool(map_streamer.call("is_start_area_loaded"))
    if not map_loaded:
        _map_ready_elapsed = 0.0
        _map_loading_status.text = "Carregando o mapa e as colisões iniciais..."
        _map_loading_progress.value = 0.0
        _map_loading_percent.text = "Aguarde..."
        return

    _map_ready_elapsed += delta
    var progress := clampf(_map_ready_elapsed / MAP_READY_HOLD_SECONDS, 0.0, 1.0)
    var seconds_left := int(ceil(maxf(0.0, MAP_READY_HOLD_SECONDS - _map_ready_elapsed)))
    _map_loading_status.text = "Mapa carregado. Preparando entrada... %d s" % seconds_left
    _map_loading_progress.value = progress * 100.0
    _map_loading_percent.text = "%d%%" % int(round(progress * 100.0))
    if _map_ready_elapsed >= MAP_READY_HOLD_SECONDS:
        _map_loading_layer.queue_free()
        _map_loading_layer = null

func _update_distance_lod() -> void:
    var player_position := _active_position()
    var npc_simulation_distance := 30.0 if GraphicsSettings.render_distance_level == 0 else NPC_SIMULATION_DISTANCE
    var vehicle_simulation_distance := 45.0 if GraphicsSettings.render_distance_level == 0 else VEHICLE_SIMULATION_DISTANCE
    if gorece != null and _active_character != 1 and not _online_mode:
        var npc_active := gorece.global_position.distance_to(player_position) <= npc_simulation_distance
        gorece.set_process(npc_active)
        gorece.set_physics_process(npc_active)
    for vehicle_name: String in ["Pop100e2024", "WayfarerR1200", "HiluxSRX2017"]:
        var vehicle := get_parent().get_node_or_null(vehicle_name) as Node3D
        if vehicle == null:
            continue
        var in_use := vehicle.has_method("is_riding") and bool(vehicle.call("is_riding"))
        var vehicle_active := in_use or vehicle.global_position.distance_to(player_position) <= vehicle_simulation_distance
        var ground_support_only := vehicle.has_method("_apply_map_ground_support")
        vehicle.set_process(vehicle_active)
        vehicle.set_physics_process(vehicle_active or ground_support_only)

func _camera_relative_direction(input_vector: Vector2) -> Vector3:
    if input_vector.length_squared() < 0.001:
        return Vector3.ZERO
    var forward := Vector3(-sin(_camera_yaw), 0.0, -cos(_camera_yaw))
    var right := Vector3(cos(_camera_yaw), 0.0, -sin(_camera_yaw))
    return right * input_vector.x + forward * (-input_vector.y)

func _face_visual_toward(direction: Vector3, delta: float, turn_rate: float) -> void:
    if visual == null or direction.length_squared() < 0.001:
        return
    # Personagens controlados com script próprio (knight_npc.gd: guerreiro, arqueiro
    # e ranger) giram o modelo sozinhos, com outro offset de yaw (+PI). Girar o
    # mesmo modelo aqui também fazia os dois scripts disputarem o yaw, e o modelo
    # corria ~90° fora da direção do movimento.
    if _active_character >= 3:
        var self_facing_actor := _active_control_actor()
        if self_facing_actor != null and self_facing_actor.has_method("_face_visual_toward"):
            return
    var target_yaw := atan2(-direction.x, -direction.z) + MODEL_YAW_OFFSET
    var current_yaw := visual.global_rotation.y
    var next_yaw := lerp_angle(current_yaw, target_yaw, minf(1.0, delta * turn_rate))
    visual.global_rotation = Vector3(0.0, next_yaw, 0.0)

func _update_analog_sprinting() -> bool:
    var stick_strength := _joystick_value.length()
    if _crouching or stick_strength <= ANALOG_RUN_OFF_THRESHOLD:
        _analog_sprinting = false
    elif not _analog_sprinting and stick_strength >= ANALOG_RUN_ON_THRESHOLD:
        _analog_sprinting = true
    return _analog_sprinting

func _setup_archer_crosshair() -> void:
    var hud_root := get_node_or_null("../HUD/Root") as Control
    if hud_root == null:
        return
    if _crosshair != null and is_instance_valid(_crosshair):
        return
    _crosshair = Control.new()
    _crosshair.name = "ArcherCrosshair"
    _crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _crosshair.set_anchors_preset(Control.PRESET_FULL_RECT)
    _crosshair.visible = false
    hud_root.add_child(_crosshair)

    # Ponto branco central (onde a flecha vai).
    var dot := ColorRect.new()
    dot.name = "AimDot"
    dot.color = Color(1.0, 1.0, 1.0, 0.95)
    dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dot.custom_minimum_size = Vector2(6, 6)
    dot.size = Vector2(6, 6)
    dot.set_anchors_preset(Control.PRESET_CENTER)
    dot.offset_left = -3
    dot.offset_top = -3
    dot.offset_right = 3
    dot.offset_bottom = 3
    _crosshair.add_child(dot)

    # Anel fino em volta do ponto para facilitar a mira.
    var ring := ColorRect.new()
    ring.name = "AimRing"
    ring.color = Color(1.0, 1.0, 1.0, 0.35)
    ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ring.custom_minimum_size = Vector2(18, 18)
    ring.size = Vector2(18, 18)
    ring.set_anchors_preset(Control.PRESET_CENTER)
    ring.offset_left = -9
    ring.offset_top = -9
    ring.offset_right = 9
    ring.offset_bottom = 9
    _crosshair.add_child(ring)
    # Coloca o anel atrás do ponto.
    _crosshair.move_child(ring, 0)

func _set_archer_aim_ui(enabled: bool) -> void:
    _aim_fov_active = enabled and _active_character == 5
    if _crosshair != null and is_instance_valid(_crosshair):
        _crosshair.visible = _aim_fov_active

func _setup_stow_ui() -> void:
    var hud_root := get_node_or_null("../HUD/Root") as Control
    if hud_root == null:
        return
    _stow_button = Button.new()
    _stow_button.name = "StowButton"
    _stow_button.focus_mode = Control.FOCUS_NONE
    _stow_button.add_theme_font_size_override("font_size", 17)
    _stow_button.add_theme_color_override("font_color", Color(0.96, 0.97, 0.98))
    _stow_button.add_theme_color_override("font_hover_color", Color.WHITE)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.09, 0.14, 0.22, 0.92)
    normal.border_color = Color(0.44, 0.72, 1.0, 0.55)
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(10)
    _stow_button.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color(0.12, 0.18, 0.28, 0.96)
    hover.border_color = Color(0.55, 0.82, 1.0, 0.8)
    _stow_button.add_theme_stylebox_override("hover", hover)
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = Color(0.16, 0.24, 0.36, 0.98)
    _stow_button.add_theme_stylebox_override("pressed", pressed)
    # Logo acima do botão de ataque (canto inferior direito).
    _stow_button.anchor_left = 1.0
    _stow_button.anchor_right = 1.0
    _stow_button.anchor_top = 1.0
    _stow_button.anchor_bottom = 1.0
    _stow_button.offset_left = -250.0
    _stow_button.offset_top = -534.0
    _stow_button.offset_right = -30.0
    _stow_button.offset_bottom = -462.0
    _stow_button.pressed.connect(_on_stow_button_pressed)
    hud_root.add_child(_stow_button)
    _refresh_stow_button()

func _refresh_stow_button() -> void:
    if _stow_button == null:
        return
    if _active_character == 0:
        _stow_button.visible = _axe_node != null
        _stow_button.text = "SACAR MACHADO" if _axe_stowed else "GUARDAR MACHADO"
    elif _active_character == 5 and archer_warrior != null and archer_warrior.has_method("is_bow_stowed"):
        _stow_button.visible = true
        _stow_button.text = "SACAR ARCO" if bool(archer_warrior.call("is_bow_stowed")) else "GUARDAR ARCO"
    else:
        _stow_button.visible = false

func _setup_wood_ui() -> void:
    var hud_root := get_node_or_null("../HUD/Root") as Control
    if hud_root == null:
        return
    _wood_button = Button.new()
    _wood_button.name = "WoodButton"
    _wood_button.focus_mode = Control.FOCUS_NONE
    _wood_button.add_theme_font_size_override("font_size", 17)
    _wood_button.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
    _wood_button.add_theme_color_override("font_hover_color", Color.WHITE)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.22, 0.13, 0.07, 0.95)
    normal.border_color = Color(0.86, 0.61, 0.28, 0.8)
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(10)
    _wood_button.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color(0.32, 0.19, 0.09, 0.98)
    hover.border_color = Color(1.0, 0.75, 0.38, 0.95)
    _wood_button.add_theme_stylebox_override("hover", hover)
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = Color(0.42, 0.24, 0.11, 1.0)
    _wood_button.add_theme_stylebox_override("pressed", pressed)
    _wood_button.anchor_left = 1.0
    _wood_button.anchor_right = 1.0
    _wood_button.anchor_top = 1.0
    _wood_button.anchor_bottom = 1.0
    _wood_button.offset_left = -250.0
    _wood_button.offset_top = -614.0
    _wood_button.offset_right = -30.0
    _wood_button.offset_bottom = -542.0
    _wood_button.pressed.connect(_on_wood_button_pressed)
    hud_root.add_child(_wood_button)
    _refresh_wood_button()

func _nearest_dropped_wood() -> MeshInstance3D:
    var nearest: MeshInstance3D = null
    var nearest_distance := 3.0
    for candidate: Node in get_tree().get_nodes_in_group("dropped_wood"):
        var log := candidate as MeshInstance3D
        if log == null or not is_instance_valid(log):
            continue
        var distance := global_position.distance_to(log.global_position)
        if distance <= nearest_distance:
            nearest = log
            nearest_distance = distance
    return nearest

func _refresh_wood_button() -> void:
    if _wood_button == null:
        return
    if _active_character != 0:
        _wood_button.visible = false
        return
    if _carried_wood != null and is_instance_valid(_carried_wood):
        _wood_button.visible = true
        _wood_button.text = "COLOCAR NO CHÃO"
        return
    var nearby_log := _nearest_dropped_wood()
    _wood_button.visible = nearby_log != null
    if nearby_log != null:
        _wood_button.text = "CARREGAR TRONCO"

func _on_wood_button_pressed() -> void:
    AudioDirector.unlock_audio()
    if _active_character != 0:
        return
    if _carried_wood != null and is_instance_valid(_carried_wood):
        _drop_carried_wood()
        return
    var nearby_log := _nearest_dropped_wood()
    if nearby_log == null:
        return
    nearby_log.remove_from_group("dropped_wood")
    nearby_log.reparent(self, false)
    _carried_wood = nearby_log
    _place_wood_on_shoulder()
    _refresh_wood_button()

func _drop_carried_wood() -> void:
    if _carried_wood == null or not is_instance_valid(_carried_wood):
        return
    var log := _carried_wood
    var map := get_node_or_null("../MapStreamer") as Node3D
    var drop_position := log.global_position
    if map != null and map.has_method("sample_ground_height"):
        var sample: Dictionary = map.call("sample_ground_height", global_position)
        drop_position = sample.get("position", drop_position) + Vector3.UP * 0.24
    log.reparent(get_tree().current_scene, true)
    log.global_position = drop_position
    log.rotation = Vector3.ZERO
    log.add_to_group("dropped_wood")
    _carried_wood = null
    _refresh_wood_button()

func _place_wood_on_shoulder() -> void:
    if _carried_wood == null or not is_instance_valid(_carried_wood):
        return
    _carried_wood.position = Vector3(-0.28, 1.48, 0.02)
    _carried_wood.rotation = Vector3(0.0, 0.0, deg_to_rad(78.0))

func _on_stow_button_pressed() -> void:
    AudioDirector.unlock_audio()
    if _active_character == 0:
        if _action_busy:
            return
        _set_axe_stowed(not _axe_stowed)
    elif _active_character == 5 and archer_warrior != null and archer_warrior.has_method("set_bow_stowed"):
        archer_warrior.call("set_bow_stowed", not bool(archer_warrior.call("is_bow_stowed")))
        _set_archer_aim_ui(false)
    _refresh_stow_button()

func _set_axe_stowed(stowed: bool) -> void:
    # Guardado: o machado fica pendurado na cintura (lado direito) e o ataque volta a ser com os punhos.
    if _axe_node == null or not is_instance_valid(_axe_node) or _axe_attachment == null:
        return
    _axe_stowed = stowed
    if stowed:
        if _axe_waist_attachment == null:
            var skeleton := _axe_attachment.get_parent() as Skeleton3D
            if skeleton == null or skeleton.find_bone(" Pelvis") < 0:
                _axe_stowed = false
                push_warning("Machado não guardado: osso do quadril não encontrado")
                return
            _axe_waist_attachment = BoneAttachment3D.new()
            _axe_waist_attachment.name = "AndreAxeWaistAttachment"
            _axe_waist_attachment.bone_name = " Pelvis"
            skeleton.add_child(_axe_waist_attachment)
        _axe_node.reparent(_axe_waist_attachment, false)
        _axe_node.transform = AXE_WAIST_TRANSFORM * _axe_fit_transform
    else:
        _axe_node.reparent(_axe_attachment, false)
        _axe_node.transform = _axe_fit_transform
    if action_button != null and _active_character == 0:
        action_button.text = "ATACAR / CORTAR" if not _axe_stowed else "ATACAR"

func _setup_level_up_ui() -> void:
    var hud_root := get_node_or_null("../HUD/Root") as Control
    if hud_root == null:
        return

    # Botão "Subir Nível" no canto superior direito (abaixo dos chips existentes se houver).
    _level_up_button = Button.new()
    _level_up_button.name = "LevelUpButton"
    _level_up_button.text = "SUBIR NÍVEL"
    _level_up_button.custom_minimum_size = Vector2(160, 44)
    _level_up_button.focus_mode = Control.FOCUS_ALL
    _level_up_button.add_theme_font_size_override("font_size", 15)
    _level_up_button.add_theme_color_override("font_color", Color(0.96, 0.97, 0.98))
    _level_up_button.add_theme_color_override("font_hover_color", Color.WHITE)
    var btn_style := StyleBoxFlat.new()
    btn_style.bg_color = Color(0.09, 0.14, 0.22, 0.92)
    btn_style.border_color = Color(0.44, 0.72, 1.0, 0.55)
    btn_style.set_border_width_all(1)
    btn_style.set_corner_radius_all(10)
    btn_style.content_margin_left = 14.0
    btn_style.content_margin_right = 14.0
    btn_style.content_margin_top = 8.0
    btn_style.content_margin_bottom = 8.0
    _level_up_button.add_theme_stylebox_override("normal", btn_style)
    var btn_hover := btn_style.duplicate()
    btn_hover.bg_color = Color(0.12, 0.18, 0.28, 0.96)
    btn_hover.border_color = Color(0.55, 0.82, 1.0, 0.8)
    _level_up_button.add_theme_stylebox_override("hover", btn_hover)
    _level_up_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    _level_up_button.offset_left = -180
    _level_up_button.offset_top = 12
    _level_up_button.offset_right = -12
    _level_up_button.offset_bottom = 56
    _level_up_button.pressed.connect(_toggle_level_up_panel)
    hud_root.add_child(_level_up_button)

    # Painel de alocação de pontos (centralizado, oculto por padrão).
    _level_up_panel = PanelContainer.new()
    _level_up_panel.name = "LevelUpPanel"
    _level_up_panel.visible = false
    _level_up_panel.mouse_filter = Control.MOUSE_FILTER_STOP
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.06, 0.08, 0.12, 0.96)
    panel_style.border_color = Color(0.44, 0.72, 1.0, 0.45)
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(16)
    panel_style.content_margin_left = 20.0
    panel_style.content_margin_right = 20.0
    panel_style.content_margin_top = 16.0
    panel_style.content_margin_bottom = 16.0
    _level_up_panel.add_theme_stylebox_override("panel", panel_style)
    _level_up_panel.set_anchors_preset(Control.PRESET_CENTER)
    _level_up_panel.custom_minimum_size = Vector2(340, 320)
    _level_up_panel.offset_left = -170
    _level_up_panel.offset_top = -160
    _level_up_panel.offset_right = 170
    _level_up_panel.offset_bottom = 160
    hud_root.add_child(_level_up_panel)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 12)
    _level_up_panel.add_child(vbox)

    var title := Label.new()
    title.text = "SUBIR NÍVEL"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.96, 0.97, 0.98))
    vbox.add_child(title)

    _level_up_points_label = Label.new()
    _level_up_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _level_up_points_label.add_theme_font_size_override("font_size", 16)
    _level_up_points_label.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
    vbox.add_child(_level_up_points_label)

    var skills := [
        {"key": "mira", "title": "Melhorar mira"},
        {"key": "flecha", "title": "Melhorar velocidade da flecha"},
        {"key": "movimento", "title": "Melhorar velocidade do arqueiro"},
        {"key": "aimbot", "title": "Melhorar distância e precisão do aimbot"},
    ]
    for skill in skills:
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 10)
        vbox.add_child(row)

        var info := Label.new()
        info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        info.add_theme_font_size_override("font_size", 14)
        info.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
        row.add_child(info)

        var plus_btn := Button.new()
        plus_btn.text = "+"
        plus_btn.custom_minimum_size = Vector2(48, 40)
        plus_btn.add_theme_font_size_override("font_size", 20)
        plus_btn.pressed.connect(_on_spend_skill.bind(skill["key"]))
        row.add_child(plus_btn)

        _level_up_rows[skill["key"]] = {"label": info, "button": plus_btn, "title": skill["title"]}

    var close_btn := Button.new()
    close_btn.text = "FECHAR"
    close_btn.custom_minimum_size = Vector2(0, 44)
    close_btn.pressed.connect(_toggle_level_up_panel)
    vbox.add_child(close_btn)

    _refresh_level_up_panel()
    if _level_up_button != null:
        _level_up_button.visible = _active_character == 5

func _toggle_level_up_panel() -> void:
    if _level_up_panel == null:
        return
    _level_up_panel.visible = not _level_up_panel.visible
    if _level_up_panel.visible:
        _refresh_level_up_panel()

func _on_spend_skill(skill_key: String) -> void:
    if archer_warrior == null or not archer_warrior.has_method("spend_skill"):
        return
    if bool(archer_warrior.call("spend_skill", skill_key)):
        _refresh_level_up_panel()

func _refresh_level_up_panel() -> void:
    if _level_up_points_label == null:
        return
    var points := 0
    var levels := {"mira": 0, "flecha": 0, "movimento": 0, "aimbot": 0}
    if archer_warrior != null:
        if archer_warrior.has_method("get_skill_points"):
            points = int(archer_warrior.call("get_skill_points"))
        if archer_warrior.has_method("get_skill_levels"):
            var raw: Variant = archer_warrior.call("get_skill_levels")
            if raw is Dictionary:
                levels = raw
    _level_up_points_label.text = "Pontos disponíveis: %d" % points
    for key in _level_up_rows.keys():
        var row: Dictionary = _level_up_rows[key]
        var lvl: int = int(levels.get(key, 0))
        row["label"].text = "%s  (Nv. %d/%d)" % [row["title"], lvl, 30]
        var btn: Button = row["button"]
        btn.disabled = points <= 0 or lvl >= 30

const AIM_CAMERA_ASSIST_SPEED := 5.5

# Gira a mira (yaw/pitch) suavemente em direção ao pescoço do inimigo.
# Velocidade do puxão sobe com os pontos de mira/aimbot.
func _apply_archer_camera_assist(delta: float) -> void:
    if archer_warrior == null or not archer_warrior.has_method("get_aim_assist_camera_target"):
        return
    var point: Variant = archer_warrior.call("get_aim_assist_camera_target")
    if point == null:
        return
    var from := archer_warrior.global_position + Vector3.UP * 1.35
    var direction: Vector3 = (point as Vector3) - from
    if direction.length_squared() < 0.001:
        return
    direction = direction.normalized()
    var desired_yaw := atan2(-direction.x, -direction.z)
    var desired_pitch := clampf(asin(direction.y), -0.18, 0.56)
    var speed := AIM_CAMERA_ASSIST_SPEED
    if archer_warrior.has_method("get_skill_levels"):
        var levels: Variant = archer_warrior.call("get_skill_levels")
        if levels is Dictionary:
            var mira_lv: int = int(levels.get("mira", 0))
            var aimbot_lv: int = int(levels.get("aimbot", 0))
            # +0.12 por nível de mira, +0.18 por nível de aimbot (bem perceptível nos pontos)
            speed = AIM_CAMERA_ASSIST_SPEED + float(mira_lv) * 0.12 + float(aimbot_lv) * 0.18
    var blend := minf(1.0, speed * delta)
    _camera_yaw = lerp_angle(_camera_yaw, desired_yaw, blend)
    _camera_pitch = lerpf(_camera_pitch, desired_pitch, blend)

func _update_camera() -> void:
    _update_camera_for(_active_position())

func _update_camera_for(target_position: Vector3) -> void:
    var dt := get_process_delta_time()

    if _aim_fov_active:
        # Só no arqueiro mirando: câmera no ombro direito.
        var forward := Vector3(-sin(_camera_yaw), 0.0, -cos(_camera_yaw))
        var right := Vector3(cos(_camera_yaw), 0.0, -sin(_camera_yaw))
        var pitch_lift := sin(_camera_pitch) * 0.55
        var desired_pos := target_position \
            + right * CAMERA_AIM_SHOULDER_OFFSET \
            - forward * CAMERA_AIM_DISTANCE \
            + Vector3.UP * (CAMERA_AIM_HEIGHT + pitch_lift)
        var look_target := target_position \
            + forward * CAMERA_AIM_LOOK_AHEAD \
            + Vector3.UP * (1.25 + sin(_camera_pitch) * 2.2)
        camera.global_position = camera.global_position.lerp(desired_pos, minf(1.0, CAMERA_AIM_LERP_SPEED * dt))
        if look_target.distance_squared_to(camera.global_position) > 0.001:
            camera.look_at(look_target, Vector3.UP)
        camera.fov = lerpf(camera.fov, CAMERA_FOV_AIM, minf(1.0, CAMERA_FOV_LERP_SPEED * dt))
    else:
        # Câmera normal original (sem lag / sem ombro).
        var horizontal_distance := cos(_camera_pitch) * CAMERA_DISTANCE
        var camera_offset := Vector3(
            sin(_camera_yaw) * horizontal_distance,
            CAMERA_HEIGHT + sin(_camera_pitch) * CAMERA_DISTANCE,
            cos(_camera_yaw) * horizontal_distance
        )
        camera.global_position = target_position + camera_offset
        camera.look_at(target_position + Vector3.UP * CAMERA_TARGET_HEIGHT, Vector3.UP)
        # Só suaviza o FOV de volta ao padrão ao sair da mira.
        if absf(camera.fov - CAMERA_FOV_DEFAULT) > 0.05:
            camera.fov = lerpf(camera.fov, CAMERA_FOV_DEFAULT, minf(1.0, CAMERA_FOV_LERP_SPEED * dt))
        else:
            camera.fov = CAMERA_FOV_DEFAULT

func _update_walk_animation(walking: bool, analog_strength: float, sprinting: bool = false) -> void:
    if _animation_player == null:
        return
    if _action_busy:
        return
    var desired_animation := IDLE_ANIMATION
    if _jumping and _animation_player.has_animation(JUMP_ANIMATION):
        desired_animation = JUMP_ANIMATION
    elif _crouching and _animation_player.has_animation(CROUCH_ANIMATION):
        desired_animation = CROUCH_ANIMATION
    elif walking and sprinting and _animation_player.has_animation(RUN_ANIMATION):
        desired_animation = RUN_ANIMATION
    elif walking:
        desired_animation = WALK_ANIMATION
    if _playing_animation != desired_animation:
        if not _animation_player.has_animation(desired_animation):
            return
        _animation_player.play(desired_animation)
        _playing_animation = desired_animation
    var analog_animation_speed: float = 1.0 if _jumping else (1.22 if sprinting else lerpf(0.35, 1.0, analog_strength))
    var crouch_animation_factor: float = 0.85 if _crouching else 1.0
    _animation_player.speed_scale = analog_animation_speed * crouch_animation_factor
    _was_walking = walking

func _play_animation(animation_name: String, blend: float = 0.0) -> void:
    if _animation_player == null or not _animation_player.has_animation(animation_name):
        return
    if _playing_animation == animation_name and _animation_player.is_playing():
        return
    _animation_player.play(animation_name, blend)
    _playing_animation = animation_name

func _find_animation_player(root: Node) -> AnimationPlayer:
    for child in root.get_children():
        if child is AnimationPlayer:
            return child as AnimationPlayer
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null

func _apply_black_shoes() -> void:
    for child in _mesh_instances(visual):
        var mesh_instance := child as MeshInstance3D
        if mesh_instance.mesh == null:
            continue
        for surface in range(mesh_instance.mesh.get_surface_count()):
            var source_material := mesh_instance.get_active_material(surface)
            if source_material == null:
                continue
            var material_name := source_material.resource_name.to_lower()
            if not material_name.contains("feet") and surface != 3:
                continue
            var shoe_material := source_material.duplicate() as StandardMaterial3D
            shoe_material.albedo_color = Color("08090b")
            shoe_material.metallic = 0.05
            shoe_material.roughness = 0.72
            mesh_instance.set_surface_override_material(surface, shoe_material)

func _apply_orange_clothes() -> void:
    for child in _mesh_instances(visual):
        var mesh_instance := child as MeshInstance3D
        if mesh_instance.mesh == null:
            continue
        for surface in range(mesh_instance.mesh.get_surface_count()):
            var source_material := mesh_instance.get_active_material(surface)
            if source_material == null:
                continue
            var material_name := source_material.resource_name.to_lower()
            if not material_name.contains("jbib") and not material_name.contains("lowr") and surface != 0 and surface != 2:
                continue
            var orange_material := source_material.duplicate() as StandardMaterial3D
            orange_material.albedo_color = Color("e87522")
            orange_material.metallic = 0.0
            orange_material.roughness = 0.78
            mesh_instance.set_surface_override_material(surface, orange_material)

func _apply_dark_skin() -> void:
    for child in _mesh_instances(visual):
        var mesh_instance := child as MeshInstance3D
        if mesh_instance.mesh == null:
            continue
        for surface in range(mesh_instance.mesh.get_surface_count()):
            var source_material := mesh_instance.get_active_material(surface)
            if source_material == null:
                continue
            var material_name := source_material.resource_name.to_lower()
            if not material_name.contains("head") and not material_name == "ol":
                continue
            var skin_material := source_material.duplicate() as StandardMaterial3D
            skin_material.albedo_color = Color("6f432f")
            skin_material.metallic = 0.0
            skin_material.roughness = 0.86
            mesh_instance.set_surface_override_material(surface, skin_material)

func _apply_black_beard() -> void:
    for child in _mesh_instances(visual):
        var mesh_instance := child as MeshInstance3D
        if mesh_instance.mesh == null:
            continue
        for surface in range(mesh_instance.mesh.get_surface_count()):
            var source_material := mesh_instance.get_active_material(surface)
            if source_material == null or not source_material.resource_name.to_lower().contains("berd"):
                continue
            var beard_material := source_material.duplicate() as StandardMaterial3D
            beard_material.albedo_color = Color("080808")
            beard_material.metallic = 0.0
            beard_material.roughness = 0.82
            mesh_instance.set_surface_override_material(surface, beard_material)

func _apply_black_hair() -> void:
    for child in _mesh_instances(visual):
        var mesh_instance := child as MeshInstance3D
        if mesh_instance.mesh == null:
            continue
        for surface in range(mesh_instance.mesh.get_surface_count()):
            var source_material := mesh_instance.get_active_material(surface)
            if source_material == null or not source_material.resource_name.to_lower().contains("hair"):
                continue
            var hair_material := source_material.duplicate() as StandardMaterial3D
            hair_material.albedo_color = Color("050505")
            hair_material.metallic = 0.0
            hair_material.roughness = 0.78
            mesh_instance.set_surface_override_material(surface, hair_material)

func _create_blue_eyes() -> void:
    var skeleton := _find_skeleton(visual)
    if skeleton == null:
        return
    var head_bone := skeleton.find_bone(" Head")
    if head_bone < 0:
        head_bone = skeleton.find_bone("Head")
    if head_bone < 0:
        return
    var attachment := BoneAttachment3D.new()
    attachment.name = "BlueEyesAttachment"
    attachment.bone_name = skeleton.get_bone_name(head_bone)
    skeleton.add_child(attachment)
    var eye_material := StandardMaterial3D.new()
    eye_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    eye_material.albedo_color = Color("2f9cff")
    eye_material.emission_enabled = true
    eye_material.emission = Color("1685ff")
    eye_material.emission_energy_multiplier = 1.4
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        eye.name = "BlueEye"
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.009
        eye_mesh.height = 0.018
        eye_mesh.material = eye_material
        eye.mesh = eye_mesh
        eye.position = Vector3(0.14, 0.105, side * 0.043)
        attachment.add_child(eye)

func _mesh_instances(root: Node) -> Array[MeshInstance3D]:
    var result: Array[MeshInstance3D] = []
    for child in root.get_children():
        if child is MeshInstance3D:
            result.append(child as MeshInstance3D)
        result.append_array(_mesh_instances(child))
    return result

func _find_skeleton(root: Node) -> Skeleton3D:
    if root is Skeleton3D:
        return root as Skeleton3D
    for child in root.get_children():
        var found := _find_skeleton(child)
        if found != null:
            return found
    return null

func _setup_andre_axe() -> void:
    # O machado pertence exclusivamente ao modelo de André. BoneAttachment3D
    # acompanha o osso real da mão durante FightA_1 e os demais golpes do combo.
    var skeleton := _find_skeleton(andre_visual)
    if skeleton == null:
        push_warning("Machado do André não foi anexado: Skeleton3D não encontrado")
        return
    var hand_bone := skeleton.find_bone(" R Hand")
    if hand_bone < 0:
        hand_bone = skeleton.find_bone("R Hand")
    if hand_bone < 0:
        push_warning("Machado do André não foi anexado: osso da mão direita não encontrado")
        return
    var axe_scene := load(ANDRE_AXE_SCENE) as PackedScene
    if axe_scene == null:
        push_warning("Machado do André não foi anexado: falha ao carregar Axe.fbx")
        return
    _axe_attachment = BoneAttachment3D.new()
    _axe_attachment.name = "AndreAxeAttachment"
    _axe_attachment.bone_name = skeleton.get_bone_name(hand_bone)
    skeleton.add_child(_axe_attachment)
    var axe := axe_scene.instantiate() as Node3D
    if axe == null:
        _axe_attachment.queue_free()
        _axe_attachment = null
        push_warning("Machado do André não foi anexado: a cena Axe.fbx não contém Node3D")
        return
    axe.name = "QuaterniusSurvivalAxe"
    # Centro do punho no espaço local da mão (ponto 75% do caminho até o osso do dedo).
    var palm := Vector3(0.06, 0.0, 0.0)
    var finger_bone := skeleton.find_bone(" R Finger")
    if finger_bone >= 0:
        palm = skeleton.get_bone_rest(finger_bone).origin * 0.75
    if not _fit_axe_to_hand(axe, palm):
        # Plano B (valores antigos) caso a malha do machado não possa ser medida.
        axe.scale = Vector3.ONE * 3.2
        axe.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
        axe.position = Vector3(0.0, -0.11, 0.0)
    _axe_attachment.add_child(axe)
    _axe_node = axe
    _axe_fit_transform = axe.transform
    _setup_andre_axe_clip()
    _refresh_stow_button()

func _axe_mesh_points(axe: Node3D) -> PackedVector3Array:
    # Vértices do machado no espaço do nó raiz, independente de como o FBX foi importado.
    var points := PackedVector3Array()
    var stack: Array[Node] = [axe]
    while not stack.is_empty():
        var node: Node = stack.pop_back()
        for child in node.get_children():
            stack.append(child)
        var mesh_instance := node as MeshInstance3D
        if mesh_instance == null or mesh_instance.mesh == null:
            continue
        var xf := Transform3D.IDENTITY
        var walker: Node = mesh_instance
        while walker != null and walker != axe:
            var spatial := walker as Node3D
            if spatial != null:
                xf = spatial.transform * xf
            walker = walker.get_parent()
        for surface in mesh_instance.mesh.get_surface_count():
            var arrays := mesh_instance.mesh.surface_get_arrays(surface)
            var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
            for vertex in vertices:
                points.append(xf * vertex)
    return points

func _fit_axe_to_hand(axe: Node3D, palm: Vector3) -> bool:
    # Orienta o machado na mão: cabo ao longo de +Z da mão (cabeça para cima com o antebraço
    # à frente), gume para +X da mão (frente), e ajusta o tamanho para AXE_TARGET_LENGTH.
    var points := _axe_mesh_points(axe)
    if points.size() < 8:
        return false
    var lo := points[0]
    var hi := points[0]
    for point in points:
        lo = Vector3(minf(lo.x, point.x), minf(lo.y, point.y), minf(lo.z, point.z))
        hi = Vector3(maxf(hi.x, point.x), maxf(hi.y, point.y), maxf(hi.z, point.z))
    var size := hi - lo
    var long_axis := 0
    if size.y > size[long_axis]:
        long_axis = 1
    if size.z > size[long_axis]:
        long_axis = 2
    var length: float = size[long_axis]
    if length < 0.0001:
        return false
    var axis_a := (long_axis + 1) % 3
    var axis_b := (long_axis + 2) % 3
    # A cabeça é a ponta mais larga do eixo longo.
    var low_min := Vector2(INF, INF)
    var low_max := Vector2(-INF, -INF)
    var high_min := Vector2(INF, INF)
    var high_max := Vector2(-INF, -INF)
    for point in points:
        var along: float = (point[long_axis] - lo[long_axis]) / length
        var cross := Vector2(point[axis_a], point[axis_b])
        if along < 0.25:
            low_min = Vector2(minf(low_min.x, cross.x), minf(low_min.y, cross.y))
            low_max = Vector2(maxf(low_max.x, cross.x), maxf(low_max.y, cross.y))
        elif along > 0.75:
            high_min = Vector2(minf(high_min.x, cross.x), minf(high_min.y, cross.y))
            high_max = Vector2(maxf(high_max.x, cross.x), maxf(high_max.y, cross.y))
    var low_spread := maxf(low_max.x - low_min.x, low_max.y - low_min.y)
    var high_spread := maxf(high_max.x - high_min.x, high_max.y - high_min.y)
    var head_on_top := high_spread >= low_spread
    var up := Vector3.ZERO
    up[long_axis] = 1.0 if head_on_top else -1.0
    # Linha central do cabo (média da região perto da ponta do cabo).
    var center_sum := Vector2.ZERO
    var center_count := 0
    for point in points:
        var along: float = (point[long_axis] - lo[long_axis]) / length
        var from_handle: float = along if head_on_top else 1.0 - along
        if from_handle < 0.3:
            center_sum += Vector2(point[axis_a], point[axis_b])
            center_count += 1
    if center_count == 0:
        return false
    var center := center_sum / float(center_count)
    # Largura da cabeça: eixo transversal com maior extensão; o gume é o lado que se afasta mais do cabo.
    var head_min := Vector3(INF, INF, INF)
    var head_max := Vector3(-INF, -INF, -INF)
    for point in points:
        var along: float = (point[long_axis] - lo[long_axis]) / length
        var from_handle: float = along if head_on_top else 1.0 - along
        if from_handle > 0.6:
            head_min = Vector3(minf(head_min.x, point.x), minf(head_min.y, point.y), minf(head_min.z, point.z))
            head_max = Vector3(maxf(head_max.x, point.x), maxf(head_max.y, point.y), maxf(head_max.z, point.z))
    var range_a: float = head_max[axis_a] - head_min[axis_a]
    var range_b: float = head_max[axis_b] - head_min[axis_b]
    var width_axis := axis_a if range_a >= range_b else axis_b
    var width_center: float = center.x if width_axis == axis_a else center.y
    var reach_plus: float = head_max[width_axis] - width_center
    var reach_minus: float = width_center - head_min[width_axis]
    var edge := Vector3.ZERO
    edge[width_axis] = 1.0 if reach_plus >= reach_minus else -1.0
    var to_hand := Basis(edge, up.cross(edge), up).transposed()
    var fit := to_hand.scaled(Vector3.ONE * (AXE_TARGET_LENGTH / length))
    # Ponto do cabo que fica na palma.
    var grip := Vector3.ZERO
    grip[axis_a] = center.x
    grip[axis_b] = center.y
    var handle_end: float = lo[long_axis] if head_on_top else hi[long_axis]
    grip[long_axis] = handle_end + up[long_axis] * AXE_GRIP_FRACTION * length
    axe.transform = Transform3D(fit, palm - fit * grip)
    return true

func _setup_andre_axe_clip() -> void:
    # Cria o clip "AxeChop": o IDLE com os dois braços (e a coluna) trocados pelo golpe de machado.
    var player := _find_animation_player(andre_visual)
    if player == null or player.has_animation(AXE_CLIP) or not player.has_animation(IDLE_ANIMATION):
        return
    var base := player.get_animation(IDLE_ANIMATION)
    var library := player.get_animation_library(player.find_animation_library(base))
    if library == null:
        push_warning("Golpe de machado não criado: biblioteca de animações não encontrada")
        return
    var clip := base.duplicate(true) as Animation
    clip.length = AXE_CLIP_LENGTH
    clip.loop_mode = Animation.LOOP_NONE
    var node_prefix := ""
    for track in clip.get_track_count():
        if clip.track_get_type(track) == Animation.TYPE_ROTATION_3D:
            node_prefix = String(clip.track_get_path(track)).get_slice(":", 0)
            break
    for bone_key in AXE_BONE_KEYS:
        var bone_name := String(bone_key)
        var bone_track := -1
        for track in clip.get_track_count():
            if clip.track_get_type(track) == Animation.TYPE_ROTATION_3D and String(clip.track_get_path(track)).ends_with(":" + bone_name):
                bone_track = track
                break
        if bone_track < 0:
            if node_prefix.is_empty():
                continue
            bone_track = clip.add_track(Animation.TYPE_ROTATION_3D)
            clip.track_set_path(bone_track, NodePath(node_prefix + ":" + bone_name))
        while clip.track_get_key_count(bone_track) > 0:
            clip.track_remove_key(bone_track, 0)
        clip.track_set_interpolation_type(bone_track, Animation.INTERPOLATION_LINEAR)
        for key in AXE_BONE_KEYS[bone_key]:
            clip.rotation_track_insert_key(bone_track, float(key[0]), Quaternion(float(key[1]), float(key[2]), float(key[3]), float(key[4])))
    library.add_animation(AXE_CLIP, clip)

func _setup_neck_look() -> void:
    _neck_bone = -1
    _neck_skeleton = _find_skeleton(visual)
    if _neck_skeleton == null:
        return
    for bone_name in [" Neck", "Neck", "Bip01 Neck"]:
        _neck_bone = _neck_skeleton.find_bone(bone_name)
        if _neck_bone >= 0:
            break

func _update_neck_look(delta: float) -> void:
    if _active_character >= 3 or _neck_skeleton == null or _neck_bone < 0:
        return
    var desired_angle := wrapf(_camera_yaw - visual.global_rotation.y, -PI, PI)
    desired_angle = clampf(desired_angle, deg_to_rad(-22.0), deg_to_rad(22.0))
    _neck_look_angle = lerpf(_neck_look_angle, desired_angle, min(1.0, delta * 7.0))
    var base_pose := _neck_skeleton.get_bone_global_pose_no_override(_neck_bone)
    var turned_basis := Basis(Vector3.UP, _neck_look_angle) * base_pose.basis
    var turned_pose := Transform3D(turned_basis, base_pose.origin)
    _neck_skeleton.set_bone_global_pose_override(_neck_bone, turned_pose, 0.8, false)

func _on_wolf_button_pressed() -> void:
    # A transformação pertence somente à personagem mulher. Não trocar o
    # personagem ativo como efeito colateral de apertar este botão.
    if casual_woman == null or _active_character != 3:
        return
    if casual_woman.has_method("toggle_wolf_form"):
        casual_woman.call("toggle_wolf_form")
    _update_wolf_button()

func _update_wolf_button() -> void:
    if wolf_button == null or casual_woman == null:
        return
    var is_wolf := casual_woman.has_method("is_wolf_form") and bool(casual_woman.call("is_wolf_form"))
    wolf_button.text = "DESTRANSFORMAR" if is_wolf else "VIRAR LOBO"
    wolf_button.disabled = _active_character != 3

func on_woman_transformed_to_wolf() -> void:
    if _active_character != 3:
        return
    visual = _active_actor_visual()
    if visual == null:
        return
    _animation_player = _find_animation_player(visual)
    _neck_skeleton = null
    _neck_bone = -1
    _camera_yaw = visual.global_rotation.y
    _update_camera_for(casual_woman.global_position)
    _update_wolf_button()

func _on_armor_button_pressed() -> void:
    var actor := _active_control_actor()
    var equipment := actor.get_node_or_null("Equipment") as ModularEquipment if actor != null else null
    if equipment == null:
        armor_button.text = "ARMADURA: INDISPONÍVEL"
        return
    var preset := equipment.cycle_armor()
    var names := {"leather": "COURO", "steel": "AÇO", "shadow": "SOMBRA", "gold": "DOURADA", "forest": "FLORESTA", "crimson": "VERMELHA"}
    armor_button.text = "ARMADURA: %s" % names.get(preset, preset.to_upper())

func _update_armor_button() -> void:
    if armor_button == null:
        return
    var actor := _active_control_actor()
    var equipment := actor.get_node_or_null("Equipment") as ModularEquipment if actor != null else null
    if equipment == null:
        armor_button.text = "ARMADURA: INDISPONÍVEL"
        return
    var names := {"leather": "COURO", "steel": "AÇO", "shadow": "SOMBRA", "gold": "DOURADA", "forest": "FLORESTA", "crimson": "VERMELHA"}
    armor_button.text = "ARMADURA: %s" % names.get(equipment.get_armor_preset(), "COURO")

func _toggle_follow() -> void:
    _follow_enabled = not _follow_enabled
    _auto_mount_hilux_armed = _follow_enabled and _active_character == 1
    if not _follow_enabled:
        _stop_follow_vehicle()
        _follow_bike_target = null
    _sync_follow_target()

func _update_follow_button() -> void:
    if follow_button == null:
        return
    follow_button.text = "PARAR DE SEGUIR" if _follow_enabled else "SEGUIR"

func _sync_follow_target() -> void:
    if gorece == null:
        return
    gorece.set_follow_target(get_network_avatar() if _follow_enabled and _active_character != 1 else null)

func _update_follow_vehicle() -> void:
    if not _follow_enabled:
        return
    var hilux := get_node_or_null("../HiluxSRX2017") as HiluxController
    var following_hilux := _active_character == 1 and hilux != null and hilux.is_riding()
    if not following_hilux:
        if is_instance_valid(_follow_vehicle) and _follow_vehicle.has_method("stop_ai_follow"):
            _follow_vehicle.call("stop_ai_follow")
        _follow_bike_target = null
        return
    if is_instance_valid(_follow_vehicle):
        return
    if not is_instance_valid(_follow_bike_target):
        _follow_bike_target = _find_free_follow_bike()

func _try_auto_mount_hilux() -> void:
    if not _auto_mount_hilux_armed:
        return
    if is_instance_valid(_follow_bike_target) or is_instance_valid(_follow_vehicle):
        return
    var hilux := get_node_or_null("../HiluxSRX2017") as HiluxController
    if hilux == null:
        return
    if hilux.is_riding():
        _auto_mount_hilux_armed = false
        return
    if hilux.is_near_player():
        _auto_mount_hilux_armed = false
        hilux.toggle_riding_from_universal()

func _find_free_follow_bike() -> Node3D:
    var nearest: Node3D
    var nearest_distance := INF
    var fastest_speed := -INF
    for candidate in get_parent().get_children():
        if candidate == self or not candidate.has_method("start_ai_follow") or not candidate.has_method("is_riding"):
            continue
        if bool(candidate.call("is_riding")):
            continue
        var distance := Vector2(candidate.global_position.x - global_position.x, candidate.global_position.z - global_position.z).length()
        var candidate_speed := float(candidate.get("max_speed"))
        if candidate_speed > fastest_speed or (is_equal_approx(candidate_speed, fastest_speed) and distance < nearest_distance):
            nearest = candidate as Node3D
            nearest_distance = distance
            fastest_speed = candidate_speed
    return nearest

func _physics_follow_companion(delta: float) -> void:
    var hilux := get_node_or_null("../HiluxSRX2017") as HiluxController
    var walking_to_bike := _active_character == 1 and hilux != null and hilux.is_riding()
    var follow_target: Node3D = _follow_bike_target if walking_to_bike else gorece
    if follow_target == null or not is_instance_valid(follow_target):
        return
    if walking_to_bike and _follow_bike_target != null:
        var bike_distance := Vector2(_follow_bike_target.global_position.x - global_position.x, _follow_bike_target.global_position.z - global_position.z).length()
        if bike_distance <= 2.25:
            _running = false
            if _follow_bike_target.has_method("start_ai_follow") and bool(_follow_bike_target.call("start_ai_follow", hilux)):
                _follow_vehicle = _follow_bike_target
                _follow_bike_target = null
            return
    var offset := follow_target.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    var desired_gap := 2.2 if not walking_to_bike else 1.2
    var direction := offset.normalized() if distance > desired_gap else Vector3.ZERO
    var walking := direction.length_squared() > 0.0
    if not walking:
        _running = false
    else:
        _running = (_running and distance > FOLLOW_WALK_DISTANCE) or distance >= FOLLOW_RUN_DISTANCE
    if walking:
        var follow_speed := MOVE_SPEED * (RUN_MULTIPLIER if _running else 1.0)
        var target_speed := minf(follow_speed, (distance - desired_gap) * 1.4)
        velocity.x = move_toward(velocity.x, direction.x * target_speed, ACCELERATION * delta)
        velocity.z = move_toward(velocity.z, direction.z * target_speed, ACCELERATION * delta)
        _face_visual_toward(direction, delta, 10.0)
    else:
        velocity.x = move_toward(velocity.x, 0.0, DECELERATION * delta)
        velocity.z = move_toward(velocity.z, 0.0, DECELERATION * delta)
    if is_on_floor():
        velocity.y = -0.25
    else:
        velocity.y -= GRAVITY * delta
    move_and_slide()
    _refresh_wood_button()
    _update_walk_animation(walking, 1.0 if walking else 0.0, _running)

func _stop_follow_vehicle() -> void:
    if is_instance_valid(_follow_vehicle) and _follow_vehicle.has_method("stop_ai_follow"):
        _follow_vehicle.call("stop_ai_follow")

func is_follow_enabled() -> bool:
    return _follow_enabled

func set_follow_vehicle(vehicle: Node3D) -> void:
    _follow_vehicle = vehicle
    if vehicle == null:
        _follow_bike_target = null

func set_companion_vehicle_target(target: Node3D) -> void:
    if target != null and _follow_enabled and _active_character != 1:
        gorece.set_follow_target(null)
        gorece.set_follow_vehicle_target(target)
    else:
        gorece.set_follow_vehicle_target(null)
        _sync_follow_target()

func is_gorece_active() -> bool:
    return _active_character == 1

func _on_action_button_down() -> void:
    # O toque pode ser consumido pelo Control e não chegar a _unhandled_input.
    # Desbloqueia o áudio no próprio gesto que inicia a mira/disparo.
    AudioDirector.unlock_audio()
    if _active_character == 1:
        gorece.set_action_holding(true)
        gorece.perform_action()
        return
    if _active_character == 5:
        # Segurar = mirar. A flecha só sai ao soltar o botão.
        if archer_warrior != null and archer_warrior.has_method("perform_action"):
            archer_warrior.call("perform_action")
        _set_archer_aim_ui(true)
        return
    if _active_character >= 3:
        var actor := _active_control_actor()
        if actor != null:
            actor.call("perform_action")
        return
    _combo_holding = true
    _perform_action()

func _on_action_button_pressed() -> void:
    AudioDirector.unlock_audio()
    # Fallback de toque: no arqueiro só inicia a mira (não dispara).
    if _active_character == 5 and archer_warrior != null:
        if archer_warrior.has_method("is_aiming") and not bool(archer_warrior.call("is_aiming")):
            archer_warrior.call("perform_action")
            _set_archer_aim_ui(true)

func _on_action_button_up() -> void:
    AudioDirector.unlock_audio()
    _combo_holding = false
    if _active_character == 1:
        gorece.set_action_holding(false)
    if _active_character == 5 and archer_warrior != null:
        # Soltar o botão = disparar a flecha.
        if archer_warrior.has_method("release_action"):
            archer_warrior.call("release_action")
        _set_archer_aim_ui(false)

func _available_combo_clips() -> PackedStringArray:
    var clips := PackedStringArray()
    if _animation_player == null:
        return clips
    if _active_character == 0 and _axe_attachment != null and not _axe_stowed and _animation_player.has_animation(AXE_CLIP):
        clips.append(AXE_CLIP)
        return clips
    for punch_name in COMBO_ANIMATIONS:
        if _animation_player.has_animation(punch_name):
            clips.append(punch_name)
    return clips

func _perform_action() -> void:
    _alert_wild_deer_of_attack()
    _alert_scary_clown_of_attack()
    var clips := _available_combo_clips()
    if clips.is_empty():
        if _action_busy:
            return
        velocity.x = 0.0
        velocity.z = 0.0
        _perform_procedural_punch()
        return

    # Already in a punch: queue the next hit if we are past the early wind-up.
    if _action_busy and (_playing_animation in COMBO_ANIMATIONS or _playing_animation == AXE_CLIP):
        if _combo_elapsed >= _combo_clip_length * COMBO_QUEUE_FROM:
            _combo_queued = true
        return

    velocity.x = 0.0
    velocity.z = 0.0
    _combo_index = 0
    _combo_queued = false
    _play_combo_step(clips)

func _alert_wild_deer_of_attack() -> void:
    var deer := get_node_or_null("../WildDeer") as Node3D
    if deer == null or not deer.has_method("receive_attack"):
        return
    if global_position.distance_to(deer.global_position) <= 22.0:
        deer.call("receive_attack", global_position)

func _alert_scary_clown_of_attack() -> void:
    var clown := get_node_or_null("../ScaryClown") as Node3D
    if clown == null or not clown.has_method("receive_attack"):
        return
    if global_position.distance_to(clown.global_position) <= 3.6:
        clown.call("receive_attack", self)

func _play_combo_step(clips: PackedStringArray) -> void:
    if clips.is_empty():
        _finish_procedural_action()
        return
    _combo_index = clampi(_combo_index, 0, clips.size() - 1)
    var punch_name: String = clips[_combo_index]
    if _animation_player == null or not _animation_player.has_animation(punch_name):
        _perform_procedural_punch()
        return
    var punch_clip: Animation = _animation_player.get_animation(punch_name)
    if punch_clip == null:
        _perform_procedural_punch()
        return
    punch_clip.loop_mode = Animation.LOOP_NONE
    if _combo_tween != null and is_instance_valid(_combo_tween):
        _combo_tween.kill()
    _action_busy = true
    _combo_queued = false
    _combo_elapsed = 0.0
    _combo_strike_resolved = false
    _combo_clip_length = maxf(punch_clip.length, 0.1)
    _playing_animation = punch_name
    _animation_player.speed_scale = 1.0
    _animation_player.play(punch_name, 0.08 if punch_name == AXE_CLIP else 0.0)
    _combo_tween = create_tween()
    var impact_time := minf(_combo_clip_length * 0.28, 0.34)
    if punch_name == AXE_CLIP:
        impact_time = minf(AXE_IMPACT_TIME, _combo_clip_length)
    _combo_tween.tween_interval(impact_time)
    _combo_tween.tween_callback(_resolve_melee_strike)
    _combo_tween.tween_interval(maxf(0.0, _combo_clip_length - impact_time))
    _combo_tween.tween_callback(_on_combo_clip_finished)

func _resolve_melee_strike() -> void:
    if _combo_strike_resolved or not _action_busy:
        return
    _combo_strike_resolved = true
    if _playing_animation == AXE_CLIP:
        var map := get_tree().get_first_node_in_group("graphics_map") as Node3D
        if map != null and map.has_method("try_chop_tree"):
            var facing := -visual.global_transform.basis.z
            if bool(map.call("try_chop_tree", global_position, facing)):
                _start_carrying_wood()
                return
    if is_instance_valid(gorece) and _is_target_in_melee_reach(gorece):
        gorece.receive_punch(global_position)
        return
    var knight := get_node_or_null("../KnightWarriorNPC") as Node3D
    if knight != null and knight.has_method("receive_punch") and _is_target_in_melee_reach(knight):
        knight.call("receive_punch", global_position)
        return

func _is_target_in_melee_reach(target: Node3D) -> bool:
    var to_target := target.global_position - global_position
    to_target.y = 0.0
    var distance := to_target.length()
    if distance < 0.05 or distance > MELEE_REACH:
        return false
    var facing := -visual.global_transform.basis.z
    facing.y = 0.0
    if facing.length_squared() < 0.001:
        return false
    return facing.normalized().dot(to_target / distance) >= 0.25

func receive_punch(attacker_position: Vector3) -> void:
    _cancel_action_for_hit()
    var reaction := _select_hit_reaction(attacker_position)
    if not reaction.is_empty() and _animation_player != null:
        var clip := _animation_player.get_animation(reaction)
        clip.loop_mode = Animation.LOOP_NONE
        _animation_player.stop()
        _animation_player.speed_scale = 1.0
        _animation_player.play(reaction)
        _playing_animation = reaction
        _action_busy = true
        _combo_clip_length = maxf(clip.length, 0.18)
        _combo_tween = create_tween()
        _combo_tween.tween_interval(_combo_clip_length)
        _combo_tween.tween_callback(_finish_hit_reaction)
        return
    _play_procedural_hit_reaction(attacker_position)

func receive_network_punch(attacker_position: Vector3) -> void:
    if _active_character == 1 and is_instance_valid(gorece):
        gorece.receive_punch(attacker_position)
    else:
        receive_punch(attacker_position)

func _select_hit_reaction(attacker_position: Vector3) -> String:
    if _animation_player == null:
        return ""
    var local_direction := visual.global_transform.basis.inverse() * (attacker_position - global_position)
    var directional := "HIT_front"
    if absf(local_direction.x) > absf(local_direction.z):
        directional = "HIT_R" if local_direction.x > 0.0 else "HIT_L"
    elif local_direction.z > 0.0:
        directional = "HIT_back"
    for candidate in [directional, "HitA_1", "HIT_front", "HitA_2", "HitA_3"]:
        if candidate in HIT_REACTION_ANIMATIONS and _animation_player.has_animation(candidate):
            return candidate
    return ""

func _cancel_action_for_hit() -> void:
    if _combo_tween != null and is_instance_valid(_combo_tween):
        _combo_tween.kill()
    _combo_tween = null
    _combo_index = 0
    _combo_queued = false
    _combo_elapsed = 0.0
    _combo_strike_resolved = true
    _action_busy = false
    if _animation_player != null:
        _animation_player.stop()

func _play_procedural_hit_reaction(attacker_position: Vector3) -> void:
    var away := global_position - attacker_position
    away.y = 0.0
    away = away.normalized() if away.length_squared() > 0.001 else Vector3.BACK
    var local_away := visual.global_transform.basis.inverse() * away
    var base_position := visual.position
    var base_rotation := visual.rotation
    var flinch_position := base_position + Vector3(local_away.x * 0.11, 0.025, local_away.z * 0.08)
    var flinch_rotation := base_rotation + Vector3(deg_to_rad(-8.0), 0.0, deg_to_rad(clampf(local_away.x * 7.0, -7.0, 7.0)))
    _action_busy = true
    _playing_animation = "ProceduralHit"
    _combo_tween = create_tween()
    _combo_tween.set_parallel(true)
    _combo_tween.tween_property(visual, "position", flinch_position, 0.10)
    _combo_tween.tween_property(visual, "rotation", flinch_rotation, 0.10)
    _combo_tween.set_parallel(false)
    _combo_tween.tween_interval(0.10)
    _combo_tween.set_parallel(true)
    _combo_tween.tween_property(visual, "position", base_position, 0.24)
    _combo_tween.tween_property(visual, "rotation", base_rotation, 0.24)
    _combo_tween.set_parallel(false)
    _combo_tween.tween_callback(_finish_hit_reaction)

func _finish_hit_reaction() -> void:
    _combo_tween = null
    _action_busy = false
    _combo_index = 0
    _combo_queued = false
    _combo_elapsed = 0.0
    _combo_clip_length = 0.0
    _playing_animation = ""

func _start_carrying_wood() -> void:
    if _carried_wood != null and is_instance_valid(_carried_wood):
        return
    var log_mesh := CylinderMesh.new()
    log_mesh.top_radius = 0.16
    log_mesh.bottom_radius = 0.19
    log_mesh.height = 1.35
    log_mesh.radial_segments = 10
    log_mesh.rings = 2
    var log_material := StandardMaterial3D.new()
    log_material.albedo_color = Color("6b3f25")
    log_material.roughness = 0.92
    var log := MeshInstance3D.new()
    log.name = "MadeiraDaArvore"
    log.mesh = log_mesh
    log.material_override = log_material
    add_child(log)
    _carried_wood = log
    _place_wood_on_shoulder()
    _refresh_wood_button()

func _update_combo_chain() -> void:
    # Holding the button auto-queues the next hit once the current clip is far enough.
    if _combo_holding and not _combo_queued and _combo_elapsed >= _combo_clip_length * COMBO_QUEUE_FROM:
        _combo_queued = true

func _on_combo_clip_finished() -> void:
    var clips := _available_combo_clips()
    var can_advance := _combo_queued or _combo_holding
    var next_index := _combo_index + 1
    if can_advance and next_index < clips.size():
        _combo_index = next_index
        _play_combo_step(clips)
        return
    if can_advance and clips.size() == 1 and clips[0] == AXE_CLIP:
        # Segurando ATACAR (ou apertando durante o golpe): corta de novo.
        _combo_index = 0
        _play_combo_step(clips)
        return
    _combo_index = 0
    _combo_queued = false
    _finish_procedural_action()

func _perform_ifp_punch() -> void:
    # Kept for compatibility with older call sites / tests.
    _combo_index = 0
    _combo_queued = false
    var clips := _available_combo_clips()
    if clips.is_empty():
        _perform_procedural_punch()
        return
    _play_combo_step(clips)

func _perform_procedural_punch() -> void:
    var skeleton := _find_skeleton(visual)
    if skeleton == null:
        return
    _prepare_action_base_pose(IDLE_ANIMATION)
    skeleton.force_update_all_bone_transforms()
    var pose: Dictionary = _prepare_arm_pose(skeleton, "R", 0.4, -0.035, 0.26)
    if pose.is_empty():
        return
    _action_busy = true
    var upper: int = pose["upper"]
    var forearm: int = pose["forearm"]
    var from_upper: Transform3D = pose["from_upper"]
    var from_forearm: Transform3D = pose["from_forearm"]
    var to_upper: Transform3D = pose["to_upper"]
    var to_forearm: Transform3D = pose["to_forearm"]
    var tween := create_tween()
    tween.tween_method(_blend_arm_pose.bind(skeleton, upper, forearm, from_upper, from_forearm, to_upper, to_forearm), 0.0, 1.0, 0.13)
    tween.tween_interval(0.08)
    tween.tween_method(_blend_arm_pose.bind(skeleton, upper, forearm, from_upper, from_forearm, to_upper, to_forearm), 1.0, 0.0, 0.22)
    tween.tween_callback(_finish_procedural_action)

func _prepare_action_base_pose(animation_name: String) -> void:
    if _animation_player == null or not _animation_player.has_animation(animation_name):
        return
    _animation_player.play(animation_name)
    _animation_player.speed_scale = 1.0
    _animation_player.advance(0.0)
    _animation_player.pause()
    _playing_animation = ""

func _prepare_arm_pose(skeleton: Skeleton3D, side: String, reach: float, lift: float, side_offset: float) -> Dictionary:
    var upper: int = skeleton.find_bone(" %s UpperArm" % side)
    var forearm: int = skeleton.find_bone(" %s ForeArm" % side)
    var hand: int = skeleton.find_bone(" %s Hand" % side)
    if upper < 0 or forearm < 0 or hand < 0:
        return {}
    var from_upper: Transform3D = skeleton.get_bone_global_pose(upper)
    var from_forearm: Transform3D = skeleton.get_bone_global_pose(forearm)
    var from_hand: Transform3D = skeleton.get_bone_global_pose(hand)
    var shoulder: Vector3 = from_upper.origin
    var elbow: Vector3 = from_forearm.origin
    var wrist: Vector3 = from_hand.origin
    var upper_length: float = shoulder.distance_to(elbow)
    var forearm_length: float = elbow.distance_to(wrist)
    if upper_length < 0.01 or forearm_length < 0.01:
        return {}
    var forward: Vector3 = skeleton.global_transform.basis.inverse() * (-visual.global_transform.basis.z)
    var up: Vector3 = skeleton.global_transform.basis.inverse() * Vector3.UP
    var right: Vector3 = skeleton.global_transform.basis.inverse() * visual.global_transform.basis.x
    forward = forward.normalized()
    up = up.normalized()
    right = right.normalized()
    var wrist_target: Vector3 = shoulder + forward * reach + up * lift + right * side_offset
    var to_target: Vector3 = wrist_target - shoulder
    var distance: float = minf(to_target.length(), upper_length + forearm_length - 0.02)
    if distance < 0.05:
        return {}
    var direction: Vector3 = to_target.normalized()
    wrist_target = shoulder + direction * distance
    var bend_direction: Vector3 = elbow - shoulder
    bend_direction -= direction * bend_direction.dot(direction)
    if bend_direction.length_squared() < 0.0001:
        bend_direction = Vector3.RIGHT - direction * Vector3.RIGHT.dot(direction)
    bend_direction = bend_direction.normalized()
    var cosine: float = clampf((upper_length * upper_length + distance * distance - forearm_length * forearm_length) / (2.0 * upper_length * distance), -1.0, 1.0)
    var sine: float = sqrt(maxf(0.0, 1.0 - cosine * cosine))
    var elbow_target: Vector3 = shoulder + direction * (upper_length * cosine) + bend_direction * (upper_length * sine)
    var upper_child_local: Vector3 = from_upper.basis.inverse() * (elbow - shoulder)
    var current_upper_axis: Vector3 = from_upper.basis * upper_child_local
    var desired_upper_axis: Vector3 = elbow_target - shoulder
    var upper_turn := Quaternion(current_upper_axis.normalized(), desired_upper_axis.normalized())
    var to_upper: Transform3D = from_upper
    to_upper.basis = Basis(upper_turn) * from_upper.basis
    skeleton.set_bone_global_pose(upper, to_upper)
    skeleton.force_update_all_bone_transforms()
    var forearm_after_upper: Transform3D = skeleton.get_bone_global_pose(forearm)
    var hand_child_local: Vector3 = from_forearm.basis.inverse() * (wrist - elbow)
    var current_forearm_axis: Vector3 = forearm_after_upper.basis * hand_child_local
    var desired_forearm_axis: Vector3 = wrist_target - elbow_target
    var forearm_turn := Quaternion(current_forearm_axis.normalized(), desired_forearm_axis.normalized())
    var to_forearm: Transform3D = forearm_after_upper
    to_forearm.origin = elbow_target
    to_forearm.basis = Basis(forearm_turn) * forearm_after_upper.basis
    skeleton.set_bone_global_pose(forearm, to_forearm)
    skeleton.force_update_all_bone_transforms()
    skeleton.set_bone_global_pose(upper, from_upper)
    skeleton.force_update_all_bone_transforms()
    skeleton.set_bone_global_pose(forearm, from_forearm)
    skeleton.force_update_all_bone_transforms()
    return {
        "upper": upper,
        "forearm": forearm,
        "from_upper": from_upper,
        "from_forearm": from_forearm,
        "to_upper": to_upper,
        "to_forearm": to_forearm,
    }

func _blend_arm_pose(weight: float, skeleton: Skeleton3D, upper: int, forearm: int, from_upper: Transform3D, from_forearm: Transform3D, to_upper: Transform3D, to_forearm: Transform3D) -> void:
    skeleton.set_bone_global_pose(upper, from_upper.interpolate_with(to_upper, weight))
    skeleton.force_update_all_bone_transforms()
    skeleton.set_bone_global_pose(forearm, from_forearm.interpolate_with(to_forearm, weight))
    skeleton.force_update_all_bone_transforms()

func _finish_procedural_action() -> void:
    _action_busy = false
    _playing_animation = ""
    _combo_index = 0
    _combo_queued = false
    _combo_elapsed = 0.0
    _combo_clip_length = 0.0
    if _combo_tween != null and is_instance_valid(_combo_tween):
        _combo_tween.kill()
        _combo_tween = null

func _on_joystick_changed(next_value: Vector2) -> void:
    _joystick_value = next_value.limit_length(1.0)
    if is_instance_valid(_mounted_horse) and _mounted_horse.has_method("set_joystick_value"):
        _mounted_horse.call("set_joystick_value", _joystick_value)
        return
    if _active_character == 1:
        gorece.set_joystick_value(_joystick_value)
    elif _active_character >= 3:
        var actor := _active_control_actor()
        if actor != null:
            actor.call("set_joystick_value", _joystick_value)

func _update_coordinates_label() -> void:
    if coordinates_label == null:
        return
    var tracked_position := _active_position()
    coordinates_label.text = "COORDENADAS\nX: %8.3f\nY: %8.3f\nZ: %8.3f" % [tracked_position.x, tracked_position.y, tracked_position.z]


func _on_run_button_toggled(enabled: bool) -> void:
    _set_run_button_state(enabled)

func _set_run_button_state(enabled: bool) -> void:
    var should_run := enabled
    if should_run and (_crouching or (_active_character == 1 and gorece.crouching)):
        should_run = false
    if _active_character == 1:
        gorece.set_running(should_run)
    elif _active_character >= 3:
        var actor := _active_control_actor()
        if actor != null:
            actor.call("set_running", should_run)
    else:
        _running = should_run
    if is_instance_valid(_mounted_horse) and _mounted_horse.has_method("set_running"):
        _mounted_horse.call("set_running", should_run)
    if run_button != null:
        if run_button.button_pressed != should_run:
            run_button.set_pressed_no_signal(should_run)
        run_button.text = "PARAR DE CORRER" if should_run else "CORRER"

func _on_crouch_toggled(enabled: bool) -> void:
    if enabled:
        _set_run_button_state(false)
    if _active_character == 1:
        gorece.set_crouching(enabled)
        return
    if _active_character >= 3:
        var actor := _active_control_actor()
        if actor != null:
            actor.call("set_crouching", enabled)
        return
    _crouching = enabled

func _on_jump_button_down() -> void:
    if is_instance_valid(_mounted_horse) and _mounted_horse.has_method("request_jump"):
        _mounted_horse.call("request_jump")
        return
    if _active_character == 1:
        gorece.request_jump()
        return
    if _active_character >= 3:
        var actor := _active_control_actor()
        if actor != null:
            actor.call("request_jump")
        return
    if not _crouching:
        _jump_requested = true
        _jump_buffer_remaining = JUMP_BUFFER_SECONDS

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_SPACE:
            _on_jump_button_down()
            get_viewport().set_input_as_handled()
        elif event.keycode == KEY_F:
            _on_action_button_down()
            get_viewport().set_input_as_handled()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        _rotating_mouse = event.pressed
        get_viewport().set_input_as_handled()
    elif event is InputEventMouseMotion and _rotating_mouse:
        _rotate_camera(event.relative)
        get_viewport().set_input_as_handled()
    elif event is InputEventScreenTouch:
        if event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            if event.pressed and _camera_touch_id == -1:
                _camera_touch_id = event.index
                _last_camera_touch = event.position
            elif not event.pressed and event.index == _camera_touch_id:
                _camera_touch_id = -1
            get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag and event.index == _camera_touch_id:
        _rotate_camera(event.position - _last_camera_touch)
        _last_camera_touch = event.position
        get_viewport().set_input_as_handled()

func _rotate_camera(delta: Vector2) -> void:
    _camera_yaw -= delta.x * 0.006
    # Camera normal: arrastar para cima sobe o angulo (original). Mira do arqueiro: sentido invertido.
    var pitch_sign := -1.0 if _aim_fov_active else 1.0
    _camera_pitch = clamp(_camera_pitch + pitch_sign * delta.y * 0.004, -0.18, 0.56)

func die_from_clown() -> void:
    if _dead:
        return
    _dead = true
    velocity = Vector3.ZERO
    _joystick_value = Vector2.ZERO
    if is_instance_valid(andre_visual):
        andre_visual.visible = false
    var collision := get_node_or_null("Collision") as CollisionShape3D
    if collision != null:
        collision.disabled = true
    _show_game_over()

func grabbed_by_clown() -> void:
    if _dead or _grabbed_by_clown:
        return
    _grabbed_by_clown = true
    velocity = Vector3.ZERO
    var lift := create_tween()
    lift.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    lift.tween_property(self, "position:y", position.y + 1.2, 0.35)

func _show_game_over() -> void:
    var layer := CanvasLayer.new()
    layer.name = "GameOverLayer"
    layer.layer = 100
    add_child(layer)
    var overlay := ColorRect.new()
    overlay.color = Color(0.015, 0.0, 0.0, 0.84)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(overlay)
    var title := Label.new()
    title.text = "GAME OVER"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 64)
    title.add_theme_color_override("font_color", Color(1.0, 0.16, 0.16, 1.0))
    title.anchor_left = 0.5
    title.anchor_top = 0.5
    title.anchor_right = 0.5
    title.anchor_bottom = 0.5
    title.offset_left = -360.0
    title.offset_top = -150.0
    title.offset_right = 360.0
    title.offset_bottom = -55.0
    overlay.add_child(title)
    var message := Label.new()
    message.text = "O palhaço pegou André e mordeu sua cabeça."
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.anchor_left = 0.5
    message.anchor_top = 0.5
    message.anchor_right = 0.5
    message.anchor_bottom = 0.5
    message.offset_left = -360.0
    message.offset_top = -35.0
    message.offset_right = 360.0
    message.offset_bottom = 20.0
    message.add_theme_font_size_override("font_size", 22)
    message.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
    overlay.add_child(message)
    var restart := Button.new()
    restart.text = "JOGAR NOVAMENTE"
    restart.anchor_left = 0.5
    restart.anchor_top = 0.5
    restart.anchor_right = 0.5
    restart.anchor_bottom = 0.5
    restart.offset_left = -150.0
    restart.offset_top = 55.0
    restart.offset_right = 150.0
    restart.offset_bottom = 115.0
    restart.add_theme_font_size_override("font_size", 20)
    restart.pressed.connect(_restart_after_game_over)
    overlay.add_child(restart)

func _restart_after_game_over() -> void:
    get_tree().reload_current_scene()
