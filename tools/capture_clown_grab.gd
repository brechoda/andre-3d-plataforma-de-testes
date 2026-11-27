extends SceneTree

func _initialize() -> void:
    call_deferred("_capture")

func _capture() -> void:
    var scene := load("res://scenes/third_person.tscn") as PackedScene
    var game := scene.instantiate()
    root.add_child(game)
    await process_frame
    await process_frame
    var clown := game.get_node("ScaryClown")
    var player := game.get_node("Player")
    clown.receive_attack(player)
    await create_timer(0.72).timeout
    await process_frame
    var image := root.get_texture().get_image()
    var path := OS.get_environment("CLown_CAPTURE_PATH")
    if path.is_empty():
        path = "/home/ubuntu/andre-jogo-print-palhaco-segurando-andre-novo.png"
    var err := image.save_png(path)
    print("CAPTURED ", path, " ", error_string(err))
    quit(0 if err == OK else 1)
