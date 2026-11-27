"""Converte a fonte Kunoichi DFF/TXD + ped.ifp para GLB do Godot.

Requer Blender 4.2+ e o addon INU Tools GTA instalado. O script não é
executado pelo Godot; ele é o passo offline equivalente a convert_dff_ifp.py.
Uso:
  INU_TOOLS_PATH=/caminho/INU_tools blender -b --python tools/convert_kunoichi_ifp.py
"""
from __future__ import annotations

import os
import sys
from pathlib import Path

import bpy

PROJECT_ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = PROJECT_ROOT / "assets/source/kunoichi"
DFF_PATH = SOURCE_DIR / "KunoichiFF.dff"
TXD_PATH = SOURCE_DIR / "KunoichiFF.txd"
IFP_PATH = SOURCE_DIR / "ped.ifp"
OUTPUT_GLB = PROJECT_ROOT / "assets/models/kunoichi_rigged.glb"
INU_TOOLS_PATH = os.environ.get("INU_TOOLS_PATH", "/tmp/INU_Tools-GTA-Blender")

if INU_TOOLS_PATH not in sys.path:
    sys.path.insert(0, INU_TOOLS_PATH)

import INU_tools  # noqa: E402

INU_tools.register()
from INU_tools.ops.dff_import import import_dff  # noqa: E402
from INU_tools.ops.ifp_import import import_ifp, apply_ifp_action  # noqa: E402
from INU_tools.ops.txd_import import import_txd  # noqa: E402


# These are the clips consumed by the existing third_person.gd. Additional
# clips from the supplied IFP are also exported when they apply successfully.
PREFERRED_CLIPS = [
    "WALK_civi", "run_civi", "Player_Sneak", "JUMP_launch",
    "FightA_1", "FightA_2", "FightA_3",
    "HIT_front", "HIT_back", "HIT_L", "HIT_R",
    "HitA_1", "HitA_2", "HitA_3",
]


def _remove_root_motion(action: bpy.types.Action) -> None:
    for fcurve in list(action.fcurves):
        if fcurve.data_path in {
            'pose.bones["Root"].location',
            'pose.bones["root"].location',
        }:
            action.fcurves.remove(fcurve)


def _select_export_objects(armature: bpy.types.Object) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.type in {"ARMATURE", "MESH"}:
            obj.select_set(True)
            obj.hide_viewport = False
            obj.hide_render = False
    bpy.context.view_layer.objects.active = armature


def main() -> None:
    for path in (DFF_PATH, TXD_PATH, IFP_PATH):
        if not path.is_file():
            raise FileNotFoundError(path)

    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)

    print("IMPORT DFF", DFF_PATH)
    import_dff(str(DFF_PATH), context=bpy.context, skip_2dfx=True)
    bpy.context.view_layer.update()
    armature = next((o for o in bpy.context.scene.objects if o.type == "ARMATURE"), None)
    if armature is None:
        raise RuntimeError("O DFF não criou um armature")

    # O DFF carrega os nomes dos materiais; o TXD ao lado fornece as imagens.
    # O addon associa as texturas por nome quando assign_to_materials=True.
    print("IMPORT TXD", TXD_PATH)
    import_txd(str(TXD_PATH), assign_to_materials=True)
    bpy.context.view_layer.update()

    print("IMPORT IFP", IFP_PATH)
    imported = import_ifp(str(IFP_PATH), context=bpy.context)
    print("IFP ACTIONS", len(imported), [action.name for action in imported])
    available = {action.name for action in imported}
    clips = [name for name in PREFERRED_CLIPS if name in available]
    if not clips:
        clips = [action.name for action in imported]
    if not clips:
        raise RuntimeError("O IFP não contém animações")

    applied = []
    for name in clips:
        ok, message = apply_ifp_action(name, armature, bpy.context)
        print("APPLY", name, ok, message)
        if ok:
            applied.append(name)
            action = bpy.data.actions.get(name)
            if action is not None:
                _remove_root_motion(action)

    if not applied:
        raise RuntimeError("Nenhuma ação do IFP pôde ser aplicada ao esqueleto")

    _select_export_objects(armature)
    OUTPUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=str(OUTPUT_GLB),
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_animation_mode="NLA_TRACKS",
        export_skins=True,
        export_def_bones=True,
        export_all_influences=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )
    print("EXPORTED", OUTPUT_GLB, OUTPUT_GLB.stat().st_size, "bytes")
    print("ANIMATIONS", sorted(applied))


if __name__ == "__main__":
    main()
