# Manual de continuidade para IA — Andre 3D

Este documento explica como continuar o projeto sem depender do histórico da conversa. Leia também o manual do servidor no repositório `brechoda/andre3d-multiplayer-server`.

## Identidade dos repositórios

- Jogo Godot: `https://github.com/brechoda/Andre3D-game`
- Servidor multiplayer e distribuição: `https://github.com/brechoda/andre3d-multiplayer-server`
- Branch de produção dos dois repositórios: `main`
- Build multiplayer esperado: `andre3d-mp-v4`
- Pacote Android principal a partir da 2.0.6: `com.manus.andre3d.next`
- Pacote legado 2.0.5: `com.manus.andre3d`; a chave antiga foi perdida, então não pode ser atualizado no mesmo pacote.
- A fonte atual em `main` é `3.0.6`, variante Andre 3D Pistola (`com.manus.andre3d.pistol`, version code `7`).
- O `config/updates.json` dessa variante consulta `/updates/pistol/manifest.json`, ativo como `2026.11.09.4`; ele serve o cliente `3.0.5` por CDN (131.086.654 bytes; SHA-256 `49f2b8df27c151c57b7516fc9348ec2882d0c1475c6dd7c6cf03102a6a167558`). O tamanho e o hash foram conferidos na auditoria de 10 de novembro de 2026. Esse APK não tem GitHub Release `apk-v3.0.5`.
- O repositório do jogo tem também a release [`pistol-v3.0.0`](https://github.com/brechoda/Andre3D-game/releases/tag/pistol-v3.0.0), mas seu asset é `Andre3D-3.0.0-debug.apk`, baseado no código antigo que ainda mostrava Level 2. Como o manifesto anuncia 3.0.5, o updater da 3.0.0 bloqueia `_start_game()` até a atualização ser instalada; orientar usuários a completar o update antes de jogar.
- O endpoint principal `/updates/manifest.json` permanece como distribuição anterior: cliente `2.2.13`, código `45`, release `https://github.com/brechoda/andre3d-multiplayer-server/releases/tag/apk-v2.2.13`.
- O workflow `Build Android APK` cria artefatos debug com chave temporária; o run `42758706238` do fonte `3.0.6` passou e gerou `Andre3D-3.0.6-debug`, não uma release de produção. Qualquer nova publicação exige uma estratégia de assinatura segura; consulte o alerta de segurança abaixo.
- SHA-256 do APK público 2.2.13: `8805400706d04e6a02a9375ef254c2ed6b62e0645ae8d48ee16306668c737da2`.

## Objetivo do projeto

Andre 3D é um jogo Godot em terceira pessoa para Android e desktop. A cena de gameplay atual é solo/offline: o terreno montanhoso é gerado localmente e não precisa de PCK regional, servidor multiplayer ou rede para carregar. O `RemoteUpdater` continua habilitado para verificar/instalar atualizações do aplicativo; a permissão de internet necessária a esse fluxo permanece no preset Android. Não confundir jogo offline com remoção do atualizador.

Não substituir o projeto por um template novo. Preservar veículos, personagens, controles, HUD, GPS e piloto automático e fazer alterações incrementais. O antigo mapa Liberty City/Costa Vista, seu streamer e seu carregador de PCK regional foram retirados; não reintroduzi-los como dependência para iniciar o jogo.

## Arquitetura importante

- `project.godot`: versão, cena inicial e autoloads. A cena inicial é `res://scenes/session_menu.tscn`.
- `scenes/session_menu.tscn` e `scripts/session_menu.gd`: entrada e seleção local de personagem; o gameplay não espera download de mapas nem conexão de multiplayer. Preserve o fluxo de atualização remota, inclusive a validação/bloqueio do APK quando o manifesto exigir uma versão obrigatória.
- `scenes/third_person.tscn` e `scripts/third_person.gd`: cena e lógica principal solo em terceira pessoa. A HUD não deve recriar o botão/ação de puxar veículo; montagem e desmontagem próximas continuam disponíveis. O `WorldEnvironment`, controles touch/teclado, companheiro e demais sistemas de gameplay devem ser preservados.
- `scripts/mountain_terrain.gd`: terreno procedural local de aproximadamente 2,4 × 2,4 km, com montanhas, trilha, colisão, área/spawns iniciais, amostragem de altura para veículos e textura top-down para o GPS. A cena mantém o plano XY local com altura em Z local, usando o nó `MapStreamer` girado -90° em X.
- `scripts/gps_autopilot.gd`: minimapa, waypoints e piloto automático usam a rota local da montanha; não consultam servidor ou tiles remotos.
- `autoload/voice_chat.gd`: legado do multiplayer; a cena principal solo não cria cliente WebSocket nem inicia captura de voz.
- `autoload/remote_updater.gd`: deve permanecer no autoload. Consulta o manifesto, valida arquivos por tamanho/SHA-256 e mantém o fluxo remoto de atualização do aplicativo. A lógica de gameplay não deve depender dos recursos antigos de mapa/PCK.
- `autoload/remote_ui_config.gd`: mantém configuração remota da HUD com lista permitida de IDs; IDs do botão de puxar e do seletor de mapas não devem voltar à whitelist.
- `autoload/tuning_store.gd`: lê `config/tuning.json` remoto validado e usa o arquivo local como fallback.
- `config/updates.json`: endpoint do manifesto e flag de checagem no início.
- `scripts/manus/preview/tuning_adapter.gd`: ponte de ajustes usada pelo template; preservar ao editar tuning.
- `export_presets.cfg`: mantém os presets Web e Android; a permissão de internet Android é necessária para o `RemoteUpdater`, não para carregar a montanha.
- `test/`: inclui verificações offline do terreno/GPS, piloto automático e ausência do botão de puxar. Execute novamente após mudanças na cena ou nos scripts.

Os autoloads `ExternalContent` e o antigo streamer de mapas regionais foram removidos. O `RemoteUpdater` não foi removido nem desativado.

## Atualização de conteúdo sem trocar APK

O APK consulta:

`https://andre3d-multiplayer-server.onrender.com/updates/manifest.json`

O manifesto atual tem:

- `files`: arquivos de conteúdo, como `config/tuning.json`;
- `min_app_version`: versão mínima do aplicativo que pode interpretar o manifesto;
- `min_online_version`: versão mínima permitida para online;
- `client`: metadados do APK mais novo, incluindo URL, tamanho e SHA-256.

Arquivos `kind: "file"` são baixados para o cache do usuário e usados pelo código que os solicita. Para scripts e cenas de gameplay, o manifesto pode publicar um PCK com nome iniciado por `Andre3D-runtime-code-`. O `RemoteUpdater` valida tamanho/SHA-256 e carrega esse pacote com substituição de recursos antes de abrir o gameplay, evitando reinstalar o APK. Autoloads já carregados e mudanças nativas Android ainda exigem uma nova versão do APK.

Se a rede falhar ao baixar conteúdo normal, o jogo continua usando o cache local/conteúdo instalado. Se o manifesto já identificou uma versão do APK mais nova e obrigatória, mantenha o gameplay bloqueado até validar, instalar e reabrir o app atualizado; ofereça uma nova tentativa de download, sem ignorar o requisito.

## Atualização do próprio APK

Quando o manifesto informa um `client.version` maior que `application/config/version`, o jogo bloqueia a entrada no gameplay e baixa o APK automaticamente para `user://updates/apk/`, validando tamanho e SHA-256. Depois do download, `INSTALAR ATUALIZAÇÃO` abre o instalador Android; a confirmação do usuário é obrigatória e não deve ser contornada. O jogador precisa reabrir o app atualizado para continuar. Se o download falhar, o jogo permanece bloqueado e oferece nova tentativa. O jogo desativa o serviço Android legado para evitar uma segunda cópia do APK sem validação.

O gameplay atual não entra em salas e não consulta `min_online_version`. Se o multiplayer legado for reativado no futuro, o cliente deve verificar `min_online_version` e o servidor deve validar `app_version` no evento `join`; essa mudança exige compatibilidade coordenada entre cliente, servidor e manifesto.

## HUD e menu configuráveis remotamente

O autoload `RemoteUIConfig` lê primeiro `config/remote_ui.json` embarcado no APK e, após o `RemoteUpdater` verificar o manifesto, aplica `config/remote_ui.json` do cache remoto. O arquivo usa `schema_version: 1` e IDs de elementos registrados pelo código do APK. São aceitos apenas ajustes JSON limitados — visibilidade de elementos autorizados, rótulos estáticos, cores, tamanho de fonte, escala, posição e tamanho. IDs do seletor de mapa não são aceitos; os rótulos que identificam a sessão solo não podem ser escondidos nem substituídos por conteúdo remoto antigo. Caminhos de nós, métodos e scripts não são aceitos. O botão de entrada e a ação de atualização obrigatória não podem ser ocultados pela configuração.

Para mudar a interface sem republicar o APK, edite `updates/files/config/remote_ui.json` no repositório `andre3d-multiplayer-server`, atualize `path`, `url`, `size` e `sha256` do arquivo em `updates/manifest.json`, aumente `version`, faça commit/push e aguarde o deploy. O APK aplica a nova versão na próxima inicialização depois da validação de tamanho/hash. Mudanças de comportamento, novos elementos ou novos IDs ainda exigem uma versão do APK.

### Scripts de gameplay sem reinstalar

O workflow Android também gera `Andre3D-runtime-code-<versão>.pck` como artefato. Para ativá-lo, publique esse arquivo no servidor de atualizações e adicione uma entrada `kind: "pck"` em `files`, com `path`, `url`, `size` e `sha256` corretos. O caminho deve começar por `Andre3D-runtime-code-`; o pacote é baixado e carregado na próxima abertura do jogo. O APK continua sendo necessário uma vez para instalar esse suporte inicial; depois disso, alterações nos `.gd` e cenas incluídos no PCK podem ser distribuídas remotamente.

## Como gerar uma nova versão Android

1. Alterar `config/version` em `project.godot`.
2. Alterar `version/code`, `version/name` e `export_path` no preset Android em `export_presets.cfg`.
3. Usar um código Android maior que o anterior. O Android não aceita instalar uma versão com código menor/igual sobre a anterior.
4. Validar o projeto:

```bash
cd game
git diff --check
godot --headless --path . --editor --quit --check-only
```

5. Exportar com o SDK configurado. Em outro computador, ajuste os caminhos do Java/SDK conforme o ambiente:

```bash
export HOME=/home/ubuntu
export ANDROID_HOME=/home/ubuntu/android-sdk
export ANDROID_SDK_ROOT=/home/ubuntu/android-sdk
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/34.0.0:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
godot --headless --path . --export-release "Android" dist/Andre3D-X.Y.Z.apk
```

6. Testar `npm test` no servidor quando o protocolo for alterado e testar o APK em um aparelho Android.
7. Fazer commit/push do código do jogo.
8. Criar um GitHub Release com o APK:

```bash
gh release create apk-vX.Y.Z dist/Andre3D-X.Y.Z.apk \
  --repo brechoda/andre3d-multiplayer-server \
  --title "Andre3D X.Y.Z" \
  --notes "Resumo das alterações"
```

Para substituir um asset já publicado, usar `gh release upload ... --clobber`, mas depois recalcular o hash.

9. Atualizar `updates/manifest.json` no repositório do servidor com a URL do release, tamanho em bytes e SHA-256 do APK. Se a versão mínima aceita pelo multiplayer também precisar mudar, atualizar `min_online_version` e o `MIN_CLIENT_VERSION` do servidor.
10. Fazer commit/push do servidor e confirmar o manifesto público e `/health`.

## Regras de versionamento e compatibilidade

- Toda versão do APK deve aumentar `config/version` e o `version/code` Android.
- O manifesto deve apontar para o asset final, não para um arquivo local ou para um commit.
- O SHA-256 do manifesto deve ser calculado sobre exatamente o APK publicado no release.
- Mudanças em mensagens WebSocket exigem alteração coordenada no cliente e no servidor.
- Mantenha `build: "andre3d-mp-v4"` até haver uma migração de protocolo planejada.
- O servidor reconhece `andre`, `gorece` e `dg`; o DG pode usar as motos, mas não a Hilux.
- Nunca commitar a keystore, senha ou credenciais de assinatura. A keystore principal foi exposta no histórico público do repositório de distribuição (commit `f8f69b8`); o arquivo foi removido do `main` no commit `e9ae5b7`, mas permanece acessível em commits antigos. A 2.2.13 foi assinada com essa chave. Trate-a como comprometida e planeje uma migração segura antes de futuros releases.

## Testes e higiene do repositório

- Servidor: `cd server && npm ci && npm test`.
- Sintaxe/recursos Godot: `godot --headless --path . --editor --quit --check-only`.
- Não adicionar arquivos `.import` gerados automaticamente em massa. Depois de abrir/importar o projeto, remova `.import` não versionados; restaure `.import` que já eram versionados.
- Não adicionar APKs de build ao Git comum se o objetivo for apenas distribuição; use GitHub Releases. O arquivo em `dist/` pode ser ignorado conforme o `.gitignore`.
- Não apagar assets ou arquivos de proveniência apenas para “limpar” o projeto; remoções de conteúdo do jogo devem corresponder a um pedido explícito do usuário.
- Ao alterar o mapa, veículos ou controles, testar também o carregamento e o modo touch Android.

## Estado conhecido entregue

- A cena do jogo agora usa o terreno procedural local `mountain_terrain.gd`; os diretórios antigos Liberty City e Costa Vista, scripts/ferramentas/testes exclusivos e instruções de instalação regional foram removidos.
- A gameplay é solo/offline, sem montagem de mapa remoto, streamer ou ação de puxar veículo. A montagem/desmontagem por proximidade, GPS/piloto automático local e controles existentes permanecem.
- `RemoteUpdater` continua como autoload e o preset Android conserva internet para o fluxo de atualização do app. Nenhum commit ou release Android substitui esse serviço.
- Validação Godot 4.7.2 passou: `--editor --quit --check-only`, `check_remote_ui_config.gd`, `check_offline_gps_route.gd`, `check_offline_autopilot_motion.gd` e `test_vehicle_ride_button.gd`. O GPS confirmou terreno de 2.400 × 2.400 m, 181 waypoints, rota de 1.702 m e presença do `RemoteUpdater`; o teste de veículo confirmou ausência do botão/ação de puxar e montagem próxima para André e Gorece.
- O ambiente não tem a pasta Android `build-tools`, então não foi exportado APK. Playtest físico ainda é necessário para aparência, controles touch, FPS e memória.

Antes de começar uma alteração, leia este arquivo e o código afetado. Preserve `autoload/remote_updater.gd` ao ajustar a experiência offline. Depois de alterar, valide e faça push somente dos arquivos intencionais.
