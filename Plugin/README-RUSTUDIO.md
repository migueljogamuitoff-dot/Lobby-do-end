# The Virus Creator — Rustudio

## Plugin de editor

Importe **`Plugins/TheVirusCreator.plugin.lua`**. Este arquivo usa o mesmo padrão de registro de toolbar do plugin `Plugins/MapBuilder.plugin.lua` do repositório `migueljogamuitoff-dot/Parkour-core`: `plugin:CreateToolbar(...)`, `toolbar:CreateButton(...)` e conexão `button.Click`.

O arquivo de referência foi consultado apenas para a integração da barra de Plugins. Nenhum código de construção do mapa THE CHAOS foi copiado.

## Instalação

1. Baixe `TheVirusCreator.plugin.lua`.
2. No Rustudio, abra o projeto e use **Plugins → Import Plugin**.
3. Selecione o arquivo `.plugin.lua`.
4. Na faixa de ferramentas Plugins, procure **THE VIRUS CREATOR** e toque em **Open Creator**.

Se não aparecer, confira se o Rustudio importou/habilitou o arquivo na lista de plugins locais e veja a janela Output. O arquivo antigo `Plugin/TheVirusCreator.lua` fica apenas como versão anterior; prefira o novo caminho `Plugins/TheVirusCreator.plugin.lua`.

## O que o painel configura

- Região de nascimento definida por dois pontos.
- Núcleo principal sorteado até 10 studs do centro da região.
- Galhos/veias que avançam em direção a jogadores visíveis.
- Dano de proximidade, sementes secundárias e interação de segurar para destruir o núcleo quando não detectado.

## Movimento procedural — próximo módulo

O monstro permanece com o conceito visual de núcleo vermelho, veias e ramificações (não é uma aranha). A referência visual de locomoção será usada somente para desenvolver movimento procedural: segmentos articulados, raycasts para encontrar superfícies, apoio no terreno, ajuste de altura e desvio de obstáculos. Esse sistema ainda precisa ser implementado e testado; não é anunciado como concluído nesta versão.

**Compatibilidade:** o carregamento depende da versão do Rustudio. O painel usa APIs de plugin e a instalação do runtime depende de permissão para escrever `Script.Source`.
