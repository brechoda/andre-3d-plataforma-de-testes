extends SceneTree

const MODEL_PATHS := [
    "res://assets/models/medieval_village/Buildings__FBX__Bell_Tower.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__House_1.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__Inn.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__Mill.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__Stable.fbx",
    "res://assets/models/medieval_village/Props__FBX__Fence.fbx",
    "res://assets/models/medieval_village/Props__FBX__Path_Straight.fbx",
    "res://assets/models/medieval_village/Props__FBX__Well.fbx"
]

func _initialize() -> void:
    var holder := Node3D.new()
    root.add_child(holder)
    for path in MODEL_PATHS:
        var packed := load(path) as PackedScene
        var instance := packed.instantiate()
        holder.add_child(instance)
        var bounds := AABB()
        var found := false
        for node in instance.find_children("*", "MeshInstance3D", true, false):
            var mesh_node := node as MeshInstance3D
            var transformed: AABB = mesh_node.transform * mesh_node.get_aabb()
            if not found:
                bounds = transformed
                found = true
            else:
                bounds = bounds.merge(transformed)
        print(path.get_file(), " local_bounds=", bounds)
        instance.queue_free()
    await process_frame
    quit()
