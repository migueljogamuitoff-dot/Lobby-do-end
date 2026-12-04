# The Virus Creator — Rustudio (nova colocação simples)

## Arquivo para importar

Use `Plugins/TheVirusCreator.plugin.lua`.

## Como usar

1. Importe o arquivo pelo botão **Import Plugin** do Rustudio.
2. Abra a aba **Plugins** e clique em **THE VIRUS**.
3. No painel, toque em **ESCOLHER LOCAL E COLOCAR NÚCLEO**.
4. Toque diretamente no chão ou em um bloco do mapa. O núcleo vermelho será criado naquele local; não precisa marcar dois cantos nem criar região.
5. Pressione **Test/Play** na barra superior. O Script `TheVirusRuntime` inicia a perseguição durante a simulação.

## Comportamento incluído nesta versão

- Núcleo vermelho em bloco, com brilho e partículas.
- Seis veias/tentáculos que se articulam e oscilam proceduralmente.
- Perseguição do jogador mais próximo dentro do alcance.
- Raycasts para detectar chão e obstáculos e tentar desviar.
- Dano ao alcançar curta distância.
- Botão para remover o monstro e seu controlador.

## Limitações honestas

- O desvio atual é uma primeira camada com raycasts; não é pathfinding completo e ainda pode falhar em geometrias complexas.
- As veias são segmentos visuais procedurais, não um rig avançado com IK completo.
- A criação automática do Script depende de o Rustudio permitir que plugins escrevam `Script.Source`. Se a instalação falhar, confira a janela Output.
- Ainda precisa ser testado no build do Rustudio usado no dispositivo.
