# Transformação em lobo

Na cena `third_person.tscn`, o botão **LOBO** seleciona a personagem mulher e inicia a transformação. O processo ocorre em três etapas, sem troca instantânea: as patas dianteiras aparecem sobre as mãos, a cabeça do lobo surge em seguida e, por fim, a mulher desaparece enquanto o modelo completo do Dire Wolf Lite surge gradualmente.

Depois da transformação, a personagem continua sob controle do jogador. Os clipes importados do modelo são `idle`, `walk`, `run` e `bite`. O botão de ação toca a mordida e alterna, a cada uso, entre uma mordida normal e uma investida com mordida. A investida é uma variação de jogabilidade criada com o mesmo clipe `bite`, acrescida de avanço; não é um segundo clipe de ataque fornecido pelo pacote.

O Dire Wolf Lite, seus arquivos de licença e o README de origem estão em `assets/models/Dire_Wolf_Lite/`. Consulte `LICENSE.txt` e o README incluído nessa pasta antes de redistribuir ou publicar o jogo. O asset pode ser incluído no produto final, mas não deve ser redistribuído isoladamente.
