extends SceneTree

const MODEL_PATHS := [
    "res://assets/models/medieval_village/Buildings__FBX__Bell_Tower.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__Blacksmith.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__House_1.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__House_2.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__House_3.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__Inn.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__Mill.fbx",
    "res://assets/models/medieval_village/Buildings__FBX__Stable.fbx",
    "res://assets/models/medieval_village/Props__FBX__Barrel.fbx",
    "res://assets/models/medieval_village/Props__FBX__Bonfire_Lit.fbx",
    "res://assets/models/medieval_village/Props__FBX__Cart.fbx",
    "res://assets/models/medieval_village/Props__FBX__Fence.fbx",
    "res://assets/models/medieval_village/Props__FBX__MarketStand_1.fbx",
    "res://assets/models/medieval_village/Props__FBX__Path_Straight.fbx",
    "res://assets/models/medieval_village/Props__FBX__Rock_1.fbx",
    "res://assets/models/medieval_village/Props__FBX__Well.fbx"
]

func _initialize() -> void:
    for path in MODEL_PATHS:
        var packed := load(path) as PackedScene
        if packed == null:
            print("FAILED ", path)
            continue
        var instance := packed.instantiate()
        var bounds := AABB()
        var found := false
        for node in instance.find_children("*", "MeshInstance3D", true, false):
            var mesh_node := node as MeshInstance3D
            if mesh_node == null or mesh_node.mesh == null:
                continue
            var local_bounds := mesh_node.get_aabb()
            var transformed := AABB(mesh_node.global_transform * local_bounds.position, local_bounds.size)
            if not found:
                bounds = transformed
                found = true
            else:
                bounds = bounds.merge(transformed)
        print(path.get_file(), " bounds=", bounds, " children=", instance.get_child_count())
        instance.free()
    quit()
