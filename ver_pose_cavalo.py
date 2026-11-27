#!/usr/bin/env python3
"""
ver_pose_cavalo.py  -  Visualizador/validador da pose de "montar no cavalo".

Reproduz em Python exatamente o algoritmo de game/scripts/mounted_pose.gd
(mesma deteccao de ossos, mesmos vetores de pose, mesmo calculo de altura do
quadril) e desenha cada personagem sentado no cavalo Quaternius, sem precisar
abrir o Godot.

Uso:
    python3 ver_pose_cavalo.py                      # gera PNGs em ./saida_pose_cavalo
    python3 ver_pose_cavalo.py --projeto ./game     # caminho da pasta do projeto Godot
    python3 ver_pose_cavalo.py --so Ranger Mulher   # apenas alguns personagens
    python3 ver_pose_cavalo.py --interativo         # janela 3D girando (matplotlib)

Dependencias: numpy, scipy, pillow  (matplotlib so para --interativo)
"""
import argparse
import base64
import json
import math
import re
import struct
import sys
import urllib.parse
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial.transform import Rotation as R

# ----------------------------------------------------------------------------
# Constantes copiadas de mounted_pose.gd / horse_controller.gd / third_person.tscn
# ----------------------------------------------------------------------------
HIP_ABOVE_SEAT = 0.10
FOOT_HEIGHT = 0.08
MAX_HIPS_DROP = 0.7
RIDER_SEAT_DROP = 0.60
SEAT_POS = np.array([0.0, 1.55, 0.15])            # no Seat, filho do cavalo
HORSE_VISUAL_POS = np.array([0.0, 0.05, 0.0])
HORSE_VISUAL_SCALE = 0.46
HORSE_VISUAL_YAW = math.pi                         # rotation_degrees = (0,180,0)
IDLE_CANDIDATES_ANTIGO = ["IDLE_stance", "Idle", "Idle_01", "idle", "IDLE", "IDLE_armed",
                          "Idle_swordRight", "walk"]
IDLE_CANDIDATES_NOVO = IDLE_CANDIDATES_ANTIGO + ["mixamo.com", "Armature|mixamo.com|Layer0"]
IDLE_CANDIDATES = IDLE_CANDIDATES_NOVO

ROLE_NAMES = {
    "hips": ["hips", "pelvis"], "head": ["head"],
    "thigh_l": ["leftupleg", "lthigh", "thighl", "leftthigh"],
    "thigh_r": ["rightupleg", "rthigh", "thighr", "rightthigh"],
    "calf_l": ["leftleg", "lcalf", "calfl", "leftcalf"],
    "calf_r": ["rightleg", "rcalf", "calfr", "rightcalf"],
    "foot_l": ["leftfoot", "lfoot", "footl"], "foot_r": ["rightfoot", "rfoot", "footr"],
    "toe_l": ["lefttoebase", "ltoe0", "balll", "lefttoe"],
    "toe_r": ["righttoebase", "rtoe0", "ballr", "righttoe"],
    "upperarm_l": ["leftarm", "lupperarm", "upperarml"],
    "upperarm_r": ["rightarm", "rupperarm", "upperarmr"],
    "forearm_l": ["leftforearm", "lforearm", "lowerarml"],
    "forearm_r": ["rightforearm", "rforearm", "lowerarmr"],
    "hand_l": ["lefthand", "lhand", "handl"], "hand_r": ["righthand", "rhand", "handr"],
}
REQUIRED = ["hips", "head", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r",
            "upperarm_l", "upperarm_r", "forearm_l", "forearm_r", "hand_l", "hand_r"]

# [osso, osso filho, direcao (esquerda, cima, frente) do personagem]
POSE = [
    ("upperarm_l", "forearm_l", (0.20, -0.60, 0.60)),
    ("forearm_l", "hand_l", (0.05, -0.10, 1.0)),
    ("upperarm_r", "forearm_r", (-0.20, -0.60, 0.60)),
    ("forearm_r", "hand_r", (-0.05, -0.10, 1.0)),
    ("thigh_l", "calf_l", (0.30, -0.45, 0.84)),
    ("calf_l", "foot_l", (0.10, -0.80, -0.55)),
    ("foot_l", "toe_l", (0.05, -0.35, 1.0)),
    ("thigh_r", "calf_r", (-0.30, -0.45, 0.84)),
    ("calf_r", "foot_r", (-0.10, -0.80, -0.55)),
    ("foot_r", "toe_r", (-0.05, -0.35, 1.0)),
]

# (nome, arquivo, posicao local do visual dentro do ator em third_person.tscn)
PERSONAGENS = [
    ("Andre", "assets/models/andre_armed_biked.glb", (0, 0.98, 0)),
    ("DG", "assets/models/dg_rigged.glb", (0, 0.98, 0)),
    ("Gorece", "assets/models/gorece_rigged.glb", (0, 0.98, 0)),
    ("Mulher", "assets/models/casual_woman_npc.glb", (0, 0, 0)),
    ("Guerreiro", "assets/models/grab3d/leather-armor-warrior-rigged.glb", (0, 0, 0)),
    ("Arqueiro", "assets/models/grab3d/hooded-rogue-rigged.glb", (0, 0, 0)),
    ("Ranger", "assets/models/quaternius/modular_ranger/Male_Ranger.gltf", (0, 0, 0)),
]
HORSE_FILE = "assets/models/horse/quaternius/glTF__Horse.gltf"


# ----------------------------------------------------------------------------
# Leitor glTF / GLB minimo (nos, skins, animacoes, malhas)
# ----------------------------------------------------------------------------
_CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16,
       5125: np.uint32, 5126: np.float32}
_NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT2": 4, "MAT3": 9, "MAT4": 16}


class GLTF:
    def __init__(self, path):
        path = Path(path)
        self.path = path
        if path.suffix.lower() == ".glb":
            b = path.read_bytes()
            off, bin_chunk = 12, None
            while off < len(b):
                ln, typ = struct.unpack("<I4s", b[off:off + 8])
                data = b[off + 8:off + 8 + ln]
                off += 8 + ln
                if typ == b"JSON":
                    self.j = json.loads(data)
                elif typ.startswith(b"BIN"):
                    bin_chunk = data
            self.buffers = [bin_chunk]
        else:
            self.j = json.loads(path.read_text(encoding="utf-8"))
            self.buffers = []
            for bf in self.j["buffers"]:
                uri = bf["uri"]
                if uri.startswith("data:"):
                    self.buffers.append(base64.b64decode(uri.split(",", 1)[1]))
                else:
                    self.buffers.append((path.parent / urllib.parse.unquote(uri)).read_bytes())
        self.nodes = self.j["nodes"]
        self.parent = {}
        for i, n in enumerate(self.nodes):
            for c in n.get("children", []):
                self.parent[c] = i
        self._world = {}

    def accessor(self, idx):
        a = self.j["accessors"][idx]
        dt = np.dtype(_CT[a["componentType"]])
        n = _NC[a["type"]]
        count = a["count"]
        if "bufferView" not in a:
            return np.zeros((count, n), dtype=np.float32)
        bv = self.j["bufferViews"][a["bufferView"]]
        buf = self.buffers[bv["buffer"]]
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        size = dt.itemsize * n
        stride = bv.get("byteStride", 0) or size
        if stride == size:
            arr = np.frombuffer(buf, dtype=dt, count=count * n, offset=off).reshape(count, n)
        else:
            raw = np.frombuffer(buf, dtype=np.uint8)
            idxs = off + np.arange(count)[:, None] * stride + np.arange(size)[None, :]
            arr = np.frombuffer(raw[idxs].tobytes(), dtype=dt).reshape(count, n)
        if a.get("normalized"):
            arr = arr.astype(np.float32) / float(np.iinfo(dt).max)
            arr = np.maximum(arr, -1.0)
        return arr

    def local_matrix(self, i):
        n = self.nodes[i]
        if "matrix" in n:
            return np.array(n["matrix"], dtype=np.float64).reshape(4, 4).T
        m = np.eye(4)
        s = np.array(n.get("scale", [1, 1, 1]), dtype=np.float64)
        q = n.get("rotation", [0, 0, 0, 1])
        t = n.get("translation", [0, 0, 0])
        m[:3, :3] = R.from_quat(q).as_matrix() @ np.diag(s)
        m[:3, 3] = t
        return m

    def world_matrix(self, i):
        if i not in self._world:
            p = self.parent.get(i)
            lm = self.local_matrix(i)
            self._world[i] = lm if p is None else self.world_matrix(p) @ lm
        return self._world[i]

    def animation_first_frame(self, anim_name):
        """{nome_no: {'rot': quat xyzw, 'pos': vec3}} no instante 0."""
        out = {}
        for an in self.j.get("animations", []):
            if an.get("name") != anim_name:
                continue
            for ch in an["channels"]:
                tgt = ch["target"]
                node = tgt.get("node")
                path = tgt["path"]
                if node is None or path not in ("rotation", "translation"):
                    continue
                smp = an["samplers"][ch["sampler"]]
                vals = self.accessor(smp["output"])
                if smp.get("interpolation") == "CUBICSPLINE":
                    v = vals[1]
                else:
                    v = vals[0]
                d = out.setdefault(self.nodes[node].get("name", str(node)), {})
                d["rot" if path == "rotation" else "pos"] = np.array(v, dtype=np.float64)
            return out
        return None


# ----------------------------------------------------------------------------
# Esqueleto + algoritmo de mounted_pose.gd portado
# ----------------------------------------------------------------------------
def normalize_name(n):
    n = n.lower().replace("mixamorig", "").replace("bip01", "")
    n = re.sub(r"_\d+$", "", n)
    return "".join(c for c in n if c.isdigit() or "a" <= c <= "z")


def ortho(m):
    x = m[:, 0] / np.linalg.norm(m[:, 0])
    y = m[:, 1] - x * x.dot(m[:, 1])
    y /= np.linalg.norm(y)
    z = m[:, 2] - x * x.dot(m[:, 2]) - y * y.dot(m[:, 2])
    z /= np.linalg.norm(z)
    return np.stack([x, y, z], axis=1)


def shortest_arc(a, b):
    a = a / np.linalg.norm(a)
    b = b / np.linalg.norm(b)
    d = float(np.clip(a.dot(b), -1, 1))
    if d > 0.999999:
        return np.eye(3)
    if d < -0.999999:
        axis = np.cross(a, [1, 0, 0])
        if np.linalg.norm(axis) < 1e-3:
            axis = np.cross(a, [0, 1, 0])
        axis /= np.linalg.norm(axis)
        return R.from_rotvec(axis * math.pi).as_matrix()
    axis = np.cross(a, b)
    axis /= np.linalg.norm(axis)
    return R.from_rotvec(axis * math.acos(d)).as_matrix()


class Rig:
    def __init__(self, g: GLTF):
        self.g = g
        skin = g.j["skins"][0]
        self.joint_nodes = skin["joints"]
        self.names = [g.nodes[i].get("name", str(i)) for i in self.joint_nodes]
        idx = {n: b for b, n in enumerate(self.joint_nodes)}
        self.parent = [idx.get(g.parent.get(n), -1) for n in self.joint_nodes]
        self.rest_local = [g.local_matrix(n) for n in self.joint_nodes]
        roots = [b for b, p in enumerate(self.parent) if p < 0]
        rp = g.parent.get(self.joint_nodes[roots[0]])
        self.skel_world = g.world_matrix(rp) if rp is not None else np.eye(4)
        self.rest_global = []
        for b in range(len(self.joint_nodes)):
            p = self.parent[b]
            self.rest_global.append(self.rest_local[b] if p < 0 else self.rest_global[p] @ self.rest_local[b])
        # Ordem de ossos nao garante pais primeiro em todo glTF -> recalcula recursivo
        self.rest_global = [None] * len(self.names)
        for b in range(len(self.names)):
            self._rg(b)
        ibm = g.accessor(skin["inverseBindMatrices"]).astype(np.float64).reshape(-1, 4, 4)
        self.ibm = ibm.transpose(0, 2, 1)
        self.roles = {}
        for b, n in enumerate(self.names):
            nn = normalize_name(n)
            for role, lst in ROLE_NAMES.items():
                if role not in self.roles and nn in lst:
                    self.roles[role] = b

    def _rg(self, b):
        if self.rest_global[b] is None:
            p = self.parent[b]
            self.rest_global[b] = self.rest_local[b] if p < 0 else self._rg(p) @ self.rest_local[b]
        return self.rest_global[b]

    def missing_roles(self):
        return [r for r in REQUIRED if r not in self.roles]

    def base_pose(self):
        """Pose base dos ossos sem alvo = 1o frame do idle (ou o repouso). Devolve (rot, hips_pos, nome_idle)."""
        n = len(self.names)
        base = [R.from_matrix(ortho(self.rest_local[b][:3, :3])).as_matrix() for b in range(n)]
        hips = self.roles["hips"]
        hips_pos = self.rest_local[hips][:3, 3].copy()
        used = None
        for cand in IDLE_CANDIDATES:
            fr = self.g.animation_first_frame(cand)
            if fr is None:
                continue
            used = cand
            for b, nm in enumerate(self.names):
                if nm in fr:
                    if "rot" in fr[nm]:
                        q = fr[nm]["rot"]
                        base[b] = R.from_quat(q / np.linalg.norm(q)).as_matrix()
                    if "pos" in fr[nm] and b == hips:
                        hips_pos = fr[nm]["pos"].copy()
            break
        return base, hips_pos, used

    def base_globals(self, base, hips_pos):
        """Transformacoes globais (espaco do esqueleto) da pose base."""
        n = len(self.names)
        out = [None] * n

        def get(b):
            if out[b] is not None:
                return out[b]
            m = np.eye(4)
            scale = np.linalg.norm(self.rest_local[b][:3, :3], axis=0)
            m[:3, :3] = base[b] @ np.diag(scale)
            m[:3, 3] = hips_pos if b == self.roles["hips"] else self.rest_local[b][:3, 3]
            p = self.parent[b]
            out[b] = m if p < 0 else get(p) @ m
            return out[b]

        for b in range(n):
            get(b)
        return out

    def frame(self, globs=None):
        """frente / cima / esquerda do personagem. globs = pose base (padrao: repouso)."""
        r = self.roles
        rg = globs if globs is not None else self.rest_global
        up = rg[r["head"]][:3, 3] - rg[r["hips"]][:3, 3]
        up /= np.linalg.norm(up)
        fwd = np.zeros(3)
        for s in ("l", "r"):
            if f"toe_{s}" in r and f"foot_{s}" in r:
                fwd += rg[r[f"toe_{s}"]][:3, 3] - rg[r[f"foot_{s}"]][:3, 3]
        fwd -= up * fwd.dot(up)
        if np.linalg.norm(fwd) < 1e-3:
            side = rg[r["thigh_l"]][:3, 3] - rg[r["thigh_r"]][:3, 3]
            fwd = np.cross(side, up)
        fwd /= np.linalg.norm(fwd)
        left = np.cross(up, fwd)
        left /= np.linalg.norm(left)
        return up, left, fwd

    def skeleton_unit_scale(self):
        sc = np.linalg.norm(self.skel_world[:3, :3], axis=0)
        return max(np.linalg.norm(sc) / math.sqrt(3), 1e-4)

    def build_pose(self, seat_drop, pose=POSE, verbose=False, frame_from_base=True):
        """Devolve (local_rot[bone] -> 3x3, hips_local_pos) ou None."""
        if self.missing_roles():
            return None
        r = self.roles
        base, hips_pos, used_idle = self.base_pose()
        self.used_idle = used_idle
        bg = self.base_globals(base, hips_pos) if frame_from_base else None
        up, left, fwd = self.frame(bg)
        self.base_frame = (up, left, fwd)
        aim_t, aim_c = {}, {}
        for a, c, d in pose:
            if a in r and c in r:
                aim_c[r[a]] = r[c]
                v = left * d[0] + up * d[1] + fwd * d[2]
                aim_t[r[a]] = v / np.linalg.norm(v)
        n = len(self.names)
        hips = r["hips"]
        local_rot, gbasis = {}, {}

        def resolve(b):
            if b in gbasis:
                return gbasis[b]
            p = self.parent[b]
            pb = np.eye(3) if p < 0 else resolve(p)
            lb = base[b]
            bb = pb @ lb
            if b in aim_t and b in aim_c:
                c = aim_c[b]
                rest_dir = self.rest_global[c][:3, 3] - self.rest_global[b][:3, 3]
                rest_dir /= np.linalg.norm(rest_dir)
                local_dir = ortho(self.rest_global[b][:3, :3]).T @ rest_dir
                cur = bb @ local_dir
                cur /= np.linalg.norm(cur)
                bb = shortest_arc(cur, aim_t[b]) @ bb
                lb = ortho(np.linalg.inv(pb) @ bb)
            local_rot[b] = lb
            gbasis[b] = bb
            return bb

        for b in range(n):
            resolve(b)
        unit = self.skeleton_unit_scale()
        foot = r["foot_l"]
        # Altura em pe: sempre pelo REPOUSO (pernas esticadas), com o "cima" do repouso.
        rest_up = self.frame()[0]
        standing = (self.rest_global[hips][:3, 3] - self.rest_global[foot][:3, 3]).dot(rest_up) * unit + FOOT_HEIGHT
        drop = float(np.clip(standing - (seat_drop + HIP_ABOVE_SEAT), 0.0, MAX_HIPS_DROP))
        hp = self.parent[hips]
        pb = np.eye(3) if hp < 0 else gbasis[hp]
        seated = hips_pos - np.linalg.inv(pb) @ (up * (drop / unit))
        if verbose:
            print(f"   idle usado: {used_idle}  standing={standing:.3f} drop={drop:.3f} unit={unit:.3f}")
        return local_rot, seated

    def pose_world(self, local_rot=None, hips_pos=None):
        """Matrizes 4x4 de cada osso no espaco do glTF (antes do transform do ator)."""
        n = len(self.names)
        out = [None] * n

        def get(b):
            if out[b] is not None:
                return out[b]
            m = np.eye(4)
            if local_rot is None:
                m = self.rest_local[b].copy()
            else:
                scale = np.linalg.norm(self.rest_local[b][:3, :3], axis=0)
                m[:3, :3] = local_rot[b] @ np.diag(scale)
                m[:3, 3] = self.rest_local[b][:3, 3]
                if hips_pos is not None and b == self.roles["hips"]:
                    m[:3, 3] = hips_pos
            p = self.parent[b]
            out[b] = (self.skel_world if p < 0 else get(p)) @ m
            return out[b]

        for b in range(n):
            get(b)
        return out


# ----------------------------------------------------------------------------
# Malhas com skinning
# ----------------------------------------------------------------------------
def skinned_triangles(g: GLTF, rig: Rig | None, joint_world, max_tris=70000):
    """Devolve (verts Nx3 no espaco glTF, tris Mx3)."""
    all_v, all_t, base = [], [], 0
    for ni, node in enumerate(g.nodes):
        if "mesh" not in node:
            continue
        skinned = "skin" in node and rig is not None
        for prim in g.j["meshes"][node["mesh"]]["primitives"]:
            if prim.get("mode", 4) != 4:
                continue
            at = prim["attributes"]
            pos = g.accessor(at["POSITION"]).astype(np.float64)
            if skinned and "JOINTS_0" in at:
                jn = g.accessor(at["JOINTS_0"]).astype(int)
                wt = g.accessor(at["WEIGHTS_0"]).astype(np.float64)
                mats = np.stack([joint_world[b] @ rig.ibm[b] for b in range(len(rig.names))])
                hp = np.concatenate([pos, np.ones((len(pos), 1))], axis=1)
                res = np.zeros((len(pos), 3))
                for k in range(4):
                    m = mats[jn[:, k]]
                    res += wt[:, k:k + 1] * np.einsum("nij,nj->ni", m, hp)[:, :3]
                pos = res
            else:
                w = g.world_matrix(ni)
                pos = pos @ w[:3, :3].T + w[:3, 3]
            if "indices" in prim:
                idx = g.accessor(prim["indices"]).astype(np.int64).reshape(-1)
            else:
                idx = np.arange(len(pos))
            tris = idx[: len(idx) // 3 * 3].reshape(-1, 3)
            all_v.append(pos)
            all_t.append(tris + base)
            base += len(pos)
    v = np.concatenate(all_v)
    t = np.concatenate(all_t)
    if len(t) > max_tris:
        t = t[np.linspace(0, len(t) - 1, max_tris).astype(int)]
    return v, t


# ----------------------------------------------------------------------------
# Cena: cavalo + cavaleiro, tudo no espaco do cavalo (frente = -Z, direita = +X)
# ----------------------------------------------------------------------------
def rot_y(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def build_scene(projeto: Path, nome, arquivo, vis_off, usar_pose=True, verbose=False, antigo=False):
    g = GLTF(projeto / arquivo)
    rig = Rig(g)
    info = {"nome": nome, "faltando": rig.missing_roles(), "pose_aplicada": False}
    actor_pos = SEAT_POS + np.array([0.0, -RIDER_SEAT_DROP, 0.0])
    local_rot = hips = None
    if usar_pose:
        global IDLE_CANDIDATES
        if antigo:
            IDLE_CANDIDATES = IDLE_CANDIDATES_ANTIGO
        else:
            IDLE_CANDIDATES = IDLE_CANDIDATES_NOVO
        res = rig.build_pose(RIDER_SEAT_DROP, verbose=verbose, frame_from_base=not antigo)
        if res is not None:
            local_rot, hips = res
            info["pose_aplicada"] = True
    jw = rig.pose_world(local_rot, hips)

    # face_horse(): gira o visual para a frente do cavalo (yaw do cavalo = 0)
    yaw = 0.0
    if info["pose_aplicada"]:
        up, left, fwd = rig.base_frame
        to_visual = ortho(rig.skel_world[:3, :3])           # skeleton -> visual (visual sem rotacao)
        lf = to_visual @ fwd
        lf[1] = 0.0
        hf = np.array([0.0, 0.0, -1.0])
        yaw = math.atan2(hf[0], hf[2]) - math.atan2(lf[0], lf[2])
    M = np.eye(4)
    M[:3, :3] = rot_y(yaw)
    M[:3, 3] = actor_pos + np.array(vis_off)
    jw_w = [M @ m for m in jw]
    v, t = skinned_triangles(g, rig, jw)
    v = v @ M[:3, :3].T + M[:3, 3]

    # cavalo
    hg = GLTF(projeto / HORSE_FILE)
    hrig = Rig(hg)
    hjw = hrig.pose_world()
    hv, ht = skinned_triangles(hg, hrig, hjw)
    HM = np.eye(4)
    HM[:3, :3] = rot_y(HORSE_VISUAL_YAW) * HORSE_VISUAL_SCALE
    HM[:3, 3] = HORSE_VISUAL_POS
    hv = hv @ HM[:3, :3].T + HM[:3, 3]

    joints = {role: (M @ (jw[b] @ np.array([0, 0, 0, 1.0])))[:3] for role, b in rig.roles.items()}
    bones = []
    for b, p in enumerate(rig.parent):
        if p >= 0:
            bones.append(((jw_w[p] @ [0, 0, 0, 1.0])[:3], (jw_w[b] @ [0, 0, 0, 1.0])[:3], rig.names[b]))
    info.update(joints=joints, yaw=yaw, idle=getattr(rig, "used_idle", None))
    return dict(v=v, t=t, hv=hv, ht=ht, bones=bones, info=info, rig=rig, M=M)


# ----------------------------------------------------------------------------
# Verificacoes numericas (coordenadas do cavalo: frente -Z, direita +X, cima +Y)
# ----------------------------------------------------------------------------
def angle_deg(a, b):
    a = a / np.linalg.norm(a)
    b = b / np.linalg.norm(b)
    return math.degrees(math.acos(float(np.clip(a.dot(b), -1, 1))))


def checar(scene):
    info = scene["info"]
    out = []

    def add(nome, ok, detalhe):
        out.append((nome, bool(ok), detalhe))

    if info["faltando"]:
        add("ossos encontrados", False, "faltam: " + ", ".join(info["faltando"]) +
            " -> a pose de montaria NAO e aplicada (personagem fica em pe/idle)")
        return out
    add("ossos encontrados", True, "todos")
    j = info["joints"]
    seat_y = SEAT_POS[1]
    ph = j["hips"][1] - seat_y
    add("quadril no assento", -0.05 <= ph <= 0.20, f"{ph:+.2f} m acima da sela (ideal ~ +0.10)")
    torso = angle_deg(j["head"] - j["hips"], np.array([0, 1.0, 0]))
    add("tronco reto", torso < 15, f"inclinacao {torso:.0f} graus")
    # olhando para a frente do cavalo?  frente do personagem = pontas dos pes
    tf = (j["toe_l"] + j["toe_r"]) / 2 - (j["foot_l"] + j["foot_r"]) / 2 if "toe_l" in j else None
    if tf is not None:
        tf[1] = 0
        add("pes apontam para frente", angle_deg(tf, np.array([0, 0, -1.0])) < 45,
            f"{angle_deg(tf, np.array([0, 0, -1.0])):.0f} graus do eixo do cavalo")
    for s, sgn, lado in (("l", -1, "esquerdo"), ("r", 1, "direito")):
        hip, knee, foot = j[f"thigh_{s}"], j[f"calf_{s}"], j[f"foot_{s}"]
        add(f"perna {lado} do lado certo", knee[0] * sgn > 0.02 and foot[0] * sgn > 0.02,
            f"joelho x={knee[0]:+.2f}  pe x={foot[0]:+.2f}")
        add(f"joelho {lado} a frente do quadril", (hip[2] - knee[2]) > 0.05,
            f"{hip[2] - knee[2]:+.2f} m")
        add(f"pe {lado} abaixo do joelho", foot[1] < knee[1] - 0.05,
            f"pe y={foot[1]:.2f} joelho y={knee[1]:.2f}")
        add(f"pe {lado} longe do chao", foot[1] > 0.05, f"pe y={foot[1]:.2f}")
        hand = j[f"hand_{s}"]
        add(f"mao {lado} a frente do corpo", (j["hips"][2] - hand[2]) > 0.20,
            f"{j['hips'][2] - hand[2]:+.2f} m a frente do quadril")
        add(f"mao {lado} entre quadril e peito", j["hips"][1] - 0.15 <= hand[1] <= j["head"][1] - 0.2,
            f"mao y={hand[1]:.2f}")
    return out


# ----------------------------------------------------------------------------
# Renderizador simples (ortografico, painter's algorithm, PIL)
# ----------------------------------------------------------------------------
VIEWS = {
    #  nome: (vetor "direita" da tela, vetor "cima" da tela, vetor de profundidade)
    "lateral": (np.array([0, 0, -1.0]), np.array([0, 1.0, 0]), np.array([-1.0, 0, 0])),
    "frente": (np.array([-1.0, 0, 0]), np.array([0, 1.0, 0]), np.array([0, 0, 1.0])),
    "topo": (np.array([1.0, 0, 0]), np.array([0, 0, -1.0]), np.array([0, -1.0, 0])),
}
BOUNDS = {  # (centro horizontal, centro vertical, meia-largura em metros)
    "lateral": (0.25, 1.1, 1.75),
    "frente": (0.0, 1.35, 1.5),
    "topo": (0.0, 0.25, 1.75),
}


def render(scene, view, size=420, skeleton=False, titulo=None):
    right, up, depth = VIEWS[view]
    cx, cy, half = BOUNDS[view]
    ss = 2
    S = size * ss
    img = Image.new("RGB", (S, S), (236, 238, 242))
    d = ImageDraw.Draw(img)
    scale = S / (2 * half)

    def proj(p):
        x = (p @ right - cx) * scale + S / 2
        y = S / 2 - (p @ up - cy) * scale
        return x, y

    def draw_mesh(v, t, color):
        tri = v[t]                                          # (M,3,3)
        n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
        ln = np.linalg.norm(n, axis=1, keepdims=True)
        n = n / np.maximum(ln, 1e-12)
        light = np.array([0.35, 0.8, 0.5])
        light /= np.linalg.norm(light)
        shade = 0.45 + 0.55 * np.abs(n @ light)
        z = (tri.mean(axis=1)) @ depth
        order = np.argsort(-z)                              # longe -> perto
        px = (tri @ right - cx) * scale + S / 2
        py = S / 2 - (tri @ up - cy) * scale
        for k in order:
            c = tuple(int(min(255, ch * shade[k])) for ch in color)
            d.polygon([(px[k, 0], py[k, 0]), (px[k, 1], py[k, 1]), (px[k, 2], py[k, 2])], fill=c)

    # cavalo e cavaleiro ordenados juntos pela profundidade media
    draw_mesh(scene["hv"], scene["ht"], (176, 120, 72))
    draw_mesh(scene["v"], scene["t"], (70, 120, 205) if not skeleton else (150, 175, 215))
    if skeleton:
        j = scene["info"]["joints"]
        for a, b, nm in scene["bones"]:
            pa, pb = proj(a), proj(b)
            lname = normalize_name(nm)
            col = (230, 30, 30)
            if any(lname in ROLE_NAMES[r] for r in ("thigh_l", "calf_l", "foot_l", "upperarm_l", "forearm_l", "hand_l")):
                col = (0, 160, 0)
            elif any(lname in ROLE_NAMES[r] for r in ("thigh_r", "calf_r", "foot_r", "upperarm_r", "forearm_r", "hand_r")):
                col = (230, 120, 0)
            d.line([pa, pb], fill=col, width=3 * ss)
    # linha da sela
    sy = proj(SEAT_POS)
    if view != "topo":
        d.line([(0, sy[1]), (S, sy[1])], fill=(120, 120, 120), width=1)
    img = img.resize((size, size), Image.LANCZOS)
    dd = ImageDraw.Draw(img)
    dd.text((8, 6), (titulo or view), fill=(20, 20, 20))
    return img


def montar_folha(cenas, saida: Path, usar_pose=True):
    saida.mkdir(parents=True, exist_ok=True)
    size = 360
    cols = 4
    linhas = []
    for sc in cenas:
        nome = sc["info"]["nome"]
        paineis = [render(sc, "lateral", size, False, f"{nome} - lateral"),
                   render(sc, "frente", size, False, f"{nome} - frente"),
                   render(sc, "topo", size, False, f"{nome} - topo"),
                   render(sc, "lateral", size, True, f"{nome} - esqueleto")]
        row = Image.new("RGB", (size * cols, size), (255, 255, 255))
        for i, p in enumerate(paineis):
            row.paste(p, (i * size, 0))
        row.save(saida / f"{nome.lower()}.png")
        linhas.append(row)
    folha = Image.new("RGB", (size * cols, size * len(linhas)), (255, 255, 255))
    for i, r_ in enumerate(linhas):
        folha.paste(r_, (0, i * size))
    folha.save(saida / "todos_os_personagens.png")
    return saida / "todos_os_personagens.png"


def interativo(cenas):
    import matplotlib.pyplot as plt
    from mpl_toolkits.mplot3d.art3d import Line3DCollection
    for sc in cenas:
        fig = plt.figure(figsize=(8, 7))
        ax = fig.add_subplot(111, projection="3d")
        segs = [[(a[0], -a[2], a[1]), (b[0], -b[2], b[1])] for a, b, _ in sc["bones"]]
        ax.add_collection3d(Line3DCollection(segs, colors="crimson", linewidths=2))
        hv = sc["hv"][::25]
        ax.scatter(hv[:, 0], -hv[:, 2], hv[:, 1], s=1, c="saddlebrown", alpha=0.4)
        ax.set_xlim(-1, 1); ax.set_ylim(-1.5, 1.5); ax.set_zlim(0, 2.2)
        ax.set_box_aspect((2, 3, 2.2))
        ax.set_xlabel("direita"); ax.set_ylabel("frente do cavalo"); ax.set_zlabel("altura")
        ax.set_title(sc["info"]["nome"] + "  (arraste para girar)")
    plt.show()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--projeto", default=None, help="pasta do projeto Godot (a que tem project.godot)")
    ap.add_argument("--saida", default="saida_pose_cavalo")
    ap.add_argument("--so", nargs="*", help="nomes dos personagens a processar")
    ap.add_argument("--sem-pose", action="store_true", help="mostra os personagens sem a pose (so para comparar)")
    ap.add_argument("--antigo", action="store_true", help="reproduz o codigo ANTIGO do jogo (para comparar o antes/depois)")
    ap.add_argument("--interativo", action="store_true")
    args = ap.parse_args()

    base = Path(args.projeto) if args.projeto else None
    if base is None:
        for cand in (Path("game"), Path(".")):
            if (cand / "assets/models").exists():
                base = cand
                break
    if base is None or not (base / "assets/models").exists():
        sys.exit("Nao achei a pasta do projeto. Use --projeto caminho/para/game")

    cenas = []
    for nome, arq, off in PERSONAGENS:
        if args.so and nome.lower() not in [s.lower() for s in args.so]:
            continue
        print(f"\n=== {nome}  ({arq})")
        sc = build_scene(base, nome, arq, off, usar_pose=not args.sem_pose, verbose=True, antigo=args.antigo)
        cenas.append(sc)
        for item, ok, det in checar(sc):
            print(f"   [{'OK ' if ok else 'ERRO'}] {item:34s} {det}")
    arq = montar_folha(cenas, Path(args.saida))
    print(f"\nImagens salvas em: {Path(args.saida).resolve()}\nFolha geral: {arq}")
    if args.interativo:
        interativo(cenas)


if __name__ == "__main__":
    main()
