extends Node3D
## Controlador do palhaço rigado. O GLB contém o Skeleton3D, pesos e animações reais.

const ATTACK_DISTANCE := 4.8
const ATTACK_COOLDOWN := 1.6
const WALK_ANIMATION := "Clown_Walk"
const GRAB_ANIMATION := "Clown_Grab_And_Eat"
const PATROL_RADIUS := 1.25
const PATROL_SPEED := 0.42

var _animation_player: AnimationPlayer
var _busy := false
var _attack_cooldown := 0.0
var _home_position := Vector3.ZERO
var _home_rotation_y := 0.0
var _walk_elapsed := 0.0
var _attack_target: Node3D

func _ready() -> void:
    _home_position = position
    _home_rotation_y = rotation.y
    _animation_player = _find_animation_player(self)
    if _animation_player == null:
        push_warning("AnimationPlayer do palhaço não foi encontrado")
        return
    if _animation_player.has_animation(WALK_ANIMATION):
        var walk := _animation_player.get_animation(WALK_ANIMATION)
        walk.loop_mode = Animation.LOOP_LINEAR
        _animation_player.play(WALK_ANIMATION)
    if not _animation_player.animation_finished.is_connected(_on_animation_finished):
        _animation_player.animation_finished.connect(_on_animation_finished)

func _process(delta: float) -> void:
    _attack_cooldown = maxf(0.0, _attack_cooldown - delta)
    if not _busy:
        _walk_elapsed += delta
        var phase := _walk_elapsed * PATROL_SPEED
        position.x = _home_position.x + sin(phase) * PATROL_RADIUS
        rotation.y = _home_rotation_y + sin(phase + 1.57) * 0.28

func _find_animation_player(root: Node) -> AnimationPlayer:
    for child in root.get_children():
        if child is AnimationPlayer:
            return child as AnimationPlayer
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null

func receive_attack(attacker: Node3D) -> void:
    if _busy or _attack_cooldown > 0.0 or attacker == null:
        return
    if global_position.distance_to(attacker.global_position) > ATTACK_DISTANCE:
        return
    if _animation_player == null or not _animation_player.has_animation(GRAB_ANIMATION):
        return
    _busy = true
    _attack_cooldown = ATTACK_COOLDOWN
    _attack_target = attacker
    var start_position := position
    var direction := (to_local(attacker.global_position) - start_position).normalized()
    direction.y = 0.0
    if direction.length_squared() > 0.001:
        rotation.y = atan2(direction.x, direction.z)
    _animation_player.play(GRAB_ANIMATION)
    var attack_tween := create_tween()
    attack_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    # O avanço leva o tronco e as mãos até o espaço do André; o deslocamento
    # curto anterior deixava a animação sem contato visual com o jogador.
    attack_tween.tween_property(self, "position", start_position + direction * 2.5, 0.5)
    attack_tween.tween_callback(_lift_attack_target)
    attack_tween.tween_interval(0.8)
    attack_tween.tween_callback(_bite_attack_target)
    attack_tween.tween_property(self, "position", start_position, 0.45)
    attack_tween.tween_callback(_finish_attack)

func _bite_attack_target() -> void:
    if is_instance_valid(_attack_target) and _attack_target.has_method("die_from_clown"):
        _attack_target.call("die_from_clown")

func _lift_attack_target() -> void:
    if is_instance_valid(_attack_target) and _attack_target.has_method("grabbed_by_clown"):
        _attack_target.call("grabbed_by_clown")

func _on_animation_finished(animation_name: StringName) -> void:
    if animation_name == GRAB_ANIMATION and _busy:
        _finish_attack()

func _finish_attack() -> void:
    if not _busy:
        return
    _busy = false
    position = _home_position
    if _animation_player != null and _animation_player.has_animation(WALK_ANIMATION):
        _animation_player.play(WALK_ANIMATION)
