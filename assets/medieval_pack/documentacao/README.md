# Pacote de personagens, skins, animações, armas e cavalos

Pacote montado localmente a partir dos assets originais enviados em `apps.7z`. Nenhum modelo, textura ou animação novo foi gerado.

## Conteúdo

- `personagens/`: espadachins francês e inglês, arqueira russa, personagem feminina e meshes auxiliares.
- `skins/`: atlas/texturas originais dos personagens e normal map disponível.
- `animacoes/`: todos os dados de animação encontrados no export local. `unity-original/datapack.unity3d` é o contêiner Unity original que contém os AnimationClips; `exportadas/` contém os GLBs exportados com os nomes dos prefabs/clips.
- `armas/`: espada, arco, flecha, lança e escudos.
- `equipamentos/`: capacete, botas e escudos do conjunto francês.
- `montarias/`: cavalo original.
- `documentacao/`: inventários, lista completa de clips e hashes.

## Animações encontradas

O inventário contém todas as entradas catalogadas no `datapack.unity3d`, incluindo idle, caminhada, corrida, defesa, ataques de espada, ataques de arco, crossbow, cavaleiro, montagem/desmontagem e outras. Consulte `clips-unity-completos.txt` para a lista completa com `path_id`.

O GLB skinned `elite_swordsman_fra_command_attack_sword.glb` também está incluído e contém a animação `command_attack_sword` pronta para Three.js.
