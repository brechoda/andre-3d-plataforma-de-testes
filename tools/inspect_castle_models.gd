extends SceneTree

const MODEL_PATHS := [
    "res://assets/models/castle_kit/Models/GLB format/wall.glb",
    "res://assets/models/castle_kit/Models/GLB format/wall-corner.glb",
    "res://assets/models/castle_kit/Models/GLB format/wall-corner-half-tower.glb",
    "res://assets/models/castle_kit/Models/GLB format/wall-doorway.glb",
    "res://assets/models/castle_kit/Models/GLB format/wall-pillar.glb",
    "res://assets/models/castle_kit/Models/GLB format/gate.glb",
    "res://assets/models/castle_kit/Models/GLB format/bridge-draw.glb",
    "res://assets/models/castle_kit/Models/GLB format/tower-square-base.glb",
    "res://assets/models/castle_kit/Models/GLB format/tower-square-mid-open.glb",
    "res://assets/models/castle_kit/Models/GLB format/tower-square-top-roof.glb",
    "res://assets/models/castle_kit/Models/GLB format/tower-square-top.glb"
]

func _initialize() -> void:
    var holder := Node3D.new()
    root.add_child(holder)
    for path in MODEL_PATHS:
        var packed := load(path) as PackedScene
        if packed == null:
            print("MISSING ", path)
            continue
        var instance := packed.instantiate() as Node3D
        holder.add_child(instance)
        await process_frame
        var bounds := _model_bounds(instance)
        print(path.get_file(), " bounds=", bounds, " children=", instance.get_child_count())
        instance.queue_free()
    await process_frame
    quit()

func _model_bounds(instance: Node3D) -> AABB:
    var bounds := AABB()
    var found := false
    for node in instance.find_children("*", "MeshInstance3D", true, false):
        var mesh_node := node as MeshInstance3D
        if mesh_node == null or mesh_node.mesh == null:
            continue
        var transformed: AABB = mesh_node.transform * mesh_node.get_aabb()
        if not found:
            bounds = transformed
            found = true
        else:
            bounds = bounds.merge(transformed)
    return bounds if found else AABB(Vector3.ZERO, Vector3.ONE)
