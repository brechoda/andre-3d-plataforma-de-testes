# Arena de perseguição do jogo web no Godot

A cena principal agora é `scenes/web_chase_arena.tscn`, uma portabilidade Godot da arena do projeto web `jogo-palhaco-andre-3d`. A cena anterior `scenes/third_person.tscn`, seus scripts, autoloads, mapas de fases, recursos de combate, armas, personagens e demais arquivos continuam no projeto.

A arena reproduz o chão quadrado de 56 × 56 m, a área jogável de 36 × 36 m, os oito tambores com colisão circular, as quatro cercas listradas e cinco postes com iluminação quente. O piso sujo e as listras foram recriados como imagens locais em `assets/web_arena/` a partir dos padrões Canvas do jogo web.

Os arquivos GLB de André e do palhaço foram substituídos pelas versões do ZIP web nos caminhos originais do projeto Godot. A comparação mostrou que esses arquivos são idênticos aos GLBs anteriores; portanto, a importação do Godot mantém os mesmos rigs, materiais/cores e clips: 40 animações de André e `Clown_Walk`/`Clown_Grab_And_Eat` do palhaço. A pele do palhaço já tem seus mapas PBR embutidos no GLB. André usa os overrides de cor do jogo web, pois o GLB dele não inclui mapas de imagem.

## Controles

- PC: WASD ou setas para mover; Shift para correr.
- Android/touch: joystick no canto inferior esquerdo e botão **CORRER** no canto inferior direito.
- A corrida consome fôlego; parado ou caminhando, o fôlego se recupera. O palhaço persegue André e a colisão inicia as animações de captura.

Para abrir a experiência Godot anterior, use `scenes/third_person.tscn` pelo editor. Nenhum dos seus arquivos foi removido.
