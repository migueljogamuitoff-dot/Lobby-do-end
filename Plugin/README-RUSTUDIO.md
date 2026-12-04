# The Virus Creator — Rustudio

## Uso simplificado (um único botão)

1. Importe `Plugins/TheVirusCreator.plugin.lua` pelo **Import Plugin** do Rustudio.
2. Selecione um bloco (Part) ou um Model no mapa ou no Explorer.
3. Abra **THE VIRUS** na barra Plugins.
4. Clique em **COLOCAR VÍRUS**. O núcleo e suas veias aparecem automaticamente sobre o objeto selecionado; não é necessário clicar novamente no mapa nem marcar regiões.
5. Pressione **Test/Play** para iniciar o runtime de perseguição.

O painel tem somente um botão de ação. Para mover o painel, arraste pela barra de título nativa do DockWidget (onde aparece THE VIRUS); não há cabeçalho personalizado bloqueando o arraste.

## O que está incluído

- Núcleo vermelho com brilho e partículas.
- Seis veias/tentáculos com movimento procedural básico.
- Perseguição do jogador mais próximo, detecção do chão e tentativa inicial de desvio com raycasts.
- Dano a curta distância.

## Limitações

O desvio ainda não é Pathfinding completo e pode falhar em mapas complexos. A instalação do runtime depende de o Rustudio permitir que o plugin grave `Script.Source`. Teste no modo Play do seu build do Rustudio.
