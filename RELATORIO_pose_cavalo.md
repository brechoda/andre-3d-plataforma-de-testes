# Pose de montar no cavalo — relatório e correções

Projeto: `Andre3D-game-source` (Godot). Personagens testados: **Andre, DG, Gorece, Mulher, Guerreiro, Arqueiro, Ranger**.

> **Importante:** tudo foi testado só no simulador em Python (`ver_pose_cavalo.py`), que reproduz a lógica do `mounted_pose.gd`. Não rodei o Godot. Confirme no jogo.

## O que estava errado

| # | Problema | Quem afetava | Causa |
|---|----------|--------------|-------|
| 1 | Cavaleiro sentado **dentro** do cavalo | Todos | `Seat` em y=0.78, mas o dorso do cavalo (escala 0.46) fica a ~1,6 m do chão |
| 2 | Braços e pernas virados para o lado errado, corpo girado ~90° | Andre, DG, Gorece (rigs GTA) | "Frente/cima" eram medidos no esqueleto de **repouso** (deitado), mas a base da pose vem do **idle em pé** |
| 3 | Personagem afundada no chão/cavalo | Mulher (Mixamo) | A altura do quadril só existe no clipe `mixamo.com`, que não estava em `IDLE_CANDIDATES` |
| 4 | Pernas retas e abertas como numa cadeira | Todos | Ângulos de `_pose()` não dobravam os joelhos nem abraçavam o corpo do cavalo |

Guerreiro, Arqueiro e Ranger só sofriam dos problemas 1 e 4.

## O que foi alterado

1. **`game/scenes/third_person.tscn`** — nó `Seat`:
   `position = Vector3(0, 0.78, 0.05)` → `Vector3(0, 1.55, 0.15)`
2. **`game/scripts/third_person.gd`** — alvo da câmera montado:
   `_update_camera_for(_mounted_horse.global_position + Vector3.UP * 0.65)` → `* 1.3`
3. **`game/scripts/mounted_pose.gd`**:
   - `frame` (frente/cima/esquerda) agora vem da **pose base** (primeiro frame do idle), e o giro para a frente do cavalo usa esse mesmo valor (`SKELETON_FORWARD_META`).
   - A altura em pé continua medida pelo repouso (pernas esticadas).
   - `IDLE_CANDIDATES` ganhou `"mixamo.com"` e `"Armature|mixamo.com|Layer0"`.
   - Novas funções auxiliares `_base_globals` / `_base_global`.
   - `_pose()` com joelhos dobrados:

| Osso | Direção (esquerda, cima, frente) |
|------|----------------------------------|
| coxa | `(±0.30, -0.45, 0.84)` |
| canela | `(±0.10, -0.80, -0.55)` |
| pé | `(±0.05, -0.35, 1.0)` |
| braço | `(±0.20, -0.60, 0.60)` |
| antebraço | `(±0.05, -0.10, 1.0)` |

Se você já mexeu em `third_person.tscn` ou `third_person.gd`, aplique só as duas linhas acima em vez de substituir os arquivos.

## Como usar o simulador

```bash
pip install numpy scipy pillow          # matplotlib só para --interativo
python3 ver_pose_cavalo.py --projeto game
```

Gera `saida_pose_cavalo/` com uma imagem por personagem (lateral, frente, topo e esqueleto) e `todos_os_personagens.png`. Também imprime uma checagem numérica (quadril na sela, tronco reto, pernas do lado certo, mãos à frente).

| Opção | Efeito |
|-------|--------|
| `--so Ranger Mulher` | só alguns personagens |
| `--antigo` | reproduz o código original (com os bugs) para comparar |
| `--sem-pose` | mostra sem a pose |
| `--interativo` | janela 3D que gira com o mouse |
| `--saida pasta` | pasta de saída |

## Limitações conhecidas

- O simulador assume que o Godot importa os esqueletos exatamente como estão nos arquivos. Se o Godot reorientar ossos, o resultado no jogo pode diferir.
- Ranger e Arqueiro recebem animações em tempo de execução (`knight_npc.gd`) que o simulador não vê.
- Não há estribo: os pés ficam perto da barriga do cavalo e podem atravessar um pouco o flanco.
- Não consegui validar a sintaxe do GDScript sem o Godot.
- Se a altura da sela ficar errada no jogo, ajuste só o `y` do `Seat`; o quadril acompanha sozinho.

## Como validar no jogo

1. Substitua os arquivos / aplique as 3 mudanças e abra o projeto (erros de sintaxe aparecem no console).
2. Monte o cavalo com cada um dos 7 personagens.
3. Mande um print de cada um se algo estiver estranho.
