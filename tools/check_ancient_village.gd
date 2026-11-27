extends SceneTree

var _failures: Array[String] = []

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var packed := load("res://scenes/third_person.tscn") as PackedScene
    _check(packed != null, "third-person scene loads")
    if packed == null:
        _finish()
        return
    var scene := packed.instantiate() as Node3D
    root.add_child(scene)
    await process_frame
    await process_frame
    var village := scene.get_node_or_null("AncientVillage") as Node3D
    var player := scene.get_node_or_null("Player") as Node3D
    _check(village != null, "AncientVillage node exists")
    if village != null:
        var model_count := 0
        for child in village.get_children():
            if child is Node3D:
                model_count += 1
        _check(model_count >= 45, "village has buildings, props, path and fence instances")
        var inn := village.get_node_or_null("Inn") as Node3D
        _check(inn != null, "inn landmark exists")
        if inn != null:
            _check(inn.scale.x >= 15.0 and inn.scale.x <= 22.0, "village models use human-scale dimensions")
        if inn != null and player != null:
            var horizontal_distance := Vector2(inn.global_position.x - player.global_position.x, inn.global_position.z - player.global_position.z).length()
            _check(horizontal_distance > 600.0, "village is far from spawn")
            print("[ancient-village] inn_distance=", horizontal_distance, " inn_position=", inn.global_position)
        var sign := village.get_node_or_null("AncientVillageSign") as Label3D
        _check(sign != null and sign.text == "ALDEIA ANTIGA", "village landmark sign exists")
    scene.queue_free()
    await process_frame
    _finish()

func _check(condition: bool, message: String) -> void:
    if not condition:
        _failures.append(message)

func _finish() -> void:
    if _failures.is_empty():
        print("[ancient-village] PASS: village loads, is distant and contains its landmark")
        quit(0)
        return
    for failure: String in _failures:
        push_error("[ancient-village] " + failure)
    quit(1)
