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
    var castle := scene.get_node_or_null("AncientCastle") as Node3D
    var player := scene.get_node_or_null("Player") as Node3D
    _check(village != null, "original village remains")
    _check(castle != null, "AncientCastle node exists")
    if castle != null:
        _check(castle.get_node_or_null("CentralKeep") != null, "central keep exists")
        _check(castle.get_node_or_null("CastleGate") != null, "castle gate exists")
        _check(castle.get_node_or_null("NorthWall_00") != null, "castle walls exist")
        _check(castle.get_node_or_null("AncientCastleSign") is Label3D, "castle sign exists")
        var models := castle.find_children("*", "Node3D", true, false)
        _check(models.size() >= 65, "castle has towers, walls, gate and bridge")
        var keep := castle.get_node_or_null("CentralKeep") as Node3D
        if keep != null:
            _check(keep.get_node_or_null("MidUpper") != null, "central keep has extra tower level")
            _check(keep.get_node_or_null("Roof").scale.x >= 0.7 and keep.get_node_or_null("Roof").scale.x <= 0.8, "castle models use human-scale dimensions")
        if player != null:
            var castle_anchor := keep.global_position if keep != null else castle.global_position
            var distance := Vector2(castle_anchor.x - player.global_position.x, castle_anchor.z - player.global_position.z).length()
            _check(distance > 600.0, "castle is far from spawn")
            print("[ancient-castle] castle_distance=", distance)
        if village != null:
            var village_sign := village.get_node_or_null("AncientVillageSign") as Label3D
            _check(village_sign != null and village_sign.text == "ALDEIA ANTIGA", "original village landmark remains")
            var separation := Vector2(castle.get_node_or_null("CentralKeep").global_position.x - village.get_node_or_null("Inn").global_position.x, castle.get_node_or_null("CentralKeep").global_position.z - village.get_node_or_null("Inn").global_position.z).length()
            _check(separation > 900.0, "castle is in another region of the map")
            print("[ancient-castle] village_castle_separation=", separation)
    scene.queue_free()
    await process_frame
    _finish()

func _check(condition: bool, message: String) -> void:
    if not condition:
        _failures.append(message)

func _finish() -> void:
    if _failures.is_empty():
        print("[ancient-castle] PASS: castle and original village coexist")
        quit(0)
        return
    for failure: String in _failures:
        push_error("[ancient-castle] " + failure)
    quit(1)
