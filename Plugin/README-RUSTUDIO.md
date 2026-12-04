# The Virus Creator — instalação no Rustudio Android

## Arquivo certo

Use [TheVirusCreator.lua](./TheVirusCreator.lua). É o plugin local de editor; não coloque esse arquivo em `ServerScriptService` nem em `Workspace`.

## Instalar

1. Baixe o arquivo `TheVirusCreator.lua` pelo link Raw do GitHub.
2. Abra o Rustudio e entre em um projeto/Place (não fique apenas na tela inicial).
3. Abra **Plugins → Manage Plugins / Plugin Management**.
4. Toque em **Import Plugin…** e selecione `TheVirusCreator.lua`.
5. Confirme que aparece em **Local plugins** e está habilitado.
6. Feche e abra o projeto novamente se necessário.
7. Na barra **Plugins**, procure o botão **THE VIRUS**. Toque nele para abrir o painel.

## Se não aparecer

- O Rustudio carrega plugins locais quando um Place está aberto; importar na tela inicial não faz o botão aparecer imediatamente.
- Em Plugin Management, confira se o plugin aparece na seção **Local plugins** e se está habilitado.
- Se houver uma mensagem de erro, abra **Output** e procure por `TheVirusCreator` ou `Plugin`.
- Não instale as versões antigas `TheVirusCreator.plugin.lua` e `TheVirusCreator_COMPLETE.plugin.lua` junto com esta versão, para evitar duplicatas.

## O que o painel faz

- Interface escura e vermelha adaptada para celular.
- Marca dois pontos no mapa e cria `VirusSpawnRegion`.
- Instala/atualiza `TheVirusRuntime` em `ServerScriptService`.
- O núcleo principal nasce em um ponto aleatório até 10 studs do centro da região.
- Veias avançam na direção de jogadores visíveis, causam dano a curta distância e podem criar sementes.
- O coração permite interação de segurar quando o jogador se aproxima sem estar detectado.

**Nota:** é uma versão de desenvolvimento. O comportamento do plugin e do runtime precisa ser validado no build específico do Rustudio; permissões do editor podem impedir a escrita de `Script.Source`.
