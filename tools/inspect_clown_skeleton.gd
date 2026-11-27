extends SceneTree
func _initialize():
    var scene=load("res://scenes/third_person.tscn") as PackedScene
    var game=scene.instantiate(); root.add_child(game); await process_frame
    var sk:Skeleton3D = _find(game)
    if sk:
        print('SKELETON ',sk.get_path(),' BONES ',sk.get_bone_count())
        for i in sk.get_bone_count(): print(i,' ',sk.get_bone_name(i),' rest=',sk.get_bone_rest(i))
    quit()
func _find(n:Node):
    if n is Skeleton3D: return n
    for c in n.get_children():
        var r=_find(c)
        if r: return r
    return null
