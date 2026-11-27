# Correção incorporada — mulher e lobo

A correção do pacote `Andre3D-movimento-mulher-corrigida-5.zip` foi incorporada ao projeto completo.

A mulher usa o eixo frontal `-Z`. O lobo usa o eixo frontal `+Z`, identificado pela posição da cabeça, boca e focinho no modelo. O controlador agora aplica offsets diferentes para cada forma, gira o lobo meia volta na transformação e alinha as prévias da cabeça e das patas à direção real do movimento.

Também foram mantidas as animações `idle_loop`, `walk_loop` e `run_loop` do lobo em loop.
