# Lobby do End + The Virus Creator

Projeto do Lobby do End. O prototipo The Virus Creator adiciona uma ferramenta de plugin para definir uma area de nascimento e instalar o nucleo do monstro.

## The Virus Creator
1. Instale o arquivo `Plugin/TheVirusCreator.plugin.lua` como plugin local no Roblox Studio/Rustudio.
2. Abra **THE VIRUS CREATOR** pela barra de plugins.
3. Marque os cantos A e B da regiao no mapa.
4. Crie a regiao e clique em **Instalar monstro**.
5. Aperte Play: o nucleo vermelho nasce em uma posicao aleatoria dentro da regiao em cada partida.

O plugin cria `VirusSpawnRegion` no Workspace e instala `TheVirusRuntime` em ServerScriptService.

## Estado do prototipo
Inclui selecao de regiao, nucleo vermelho aleatorio e crescimento de veias em direcao a jogadores detectados. O botao de segurar para destruir, imitacao do avatar, pathfinding completo e painel de balanceamento ainda sao etapas futuras e precisam ser testadas no Rustudio.
