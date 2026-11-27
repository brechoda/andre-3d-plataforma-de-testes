# Cavalo montável

Foi selecionado o pacote **Ultimate Animated Animal Pack**, do Quaternius, por conter um cavalo em glTF e ser apropriado para uso em jogos. O catálogo disponibilizado para o projeto contém `glTF__Horse.gltf` e a variante branca, além de versões FBX, OBJ e Blend. A fonte original do pacote é o [Quaternius Ultimate Animated Animal Pack](https://quaternius.com/packs/ultimateanimatedanimals.html). O pacote é distribuído sob a licença [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/), conforme a página do autor.

Como referência de comparação, também foi pesquisado o modelo [Horse Rigged All Gaits](https://blendswap.com/blend/28627), que informa cavalo rigged com caminhada, trote, canter e galope sob CC0. O arquivo é um `.blend` grande e não foi usado no jogo para evitar adicionar uma dependência pesada e uma conversão externa. O pacote Quaternius foi preferido por fornecer glTF pronto para importação no Godot.

A integração do projeto usa o cavalo Quaternius como montaria. O movimento do cavalo é controlado pelo jogador, o cavalo usa o ciclo de locomoção disponível no arquivo glTF e o personagem ativo é anexado ao ponto da sela durante a montaria. O sistema permite montar e desmontar pelo botão de ação e mantém o controle por joystick.
