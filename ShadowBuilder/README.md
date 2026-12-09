# Shadow Builder

Projeto de holograma de construção para Minecraft. O lobby original permanece intacto; todo o trabalho fica nesta pasta/branch.

## Comportamento desejado

- **Botão direito:** liga/desliga o holograma.
- Com o holograma ligado e desbloqueado, a origem acompanha o bloco apontado pela mira.
- **SHIFT:** congela a posição atual; mover a mira não desloca mais a estrutura.
- **Botão direito novamente:** desliga/religa o preview conforme o estado; para reposicionar, o preview deve estar ligado e desbloqueado.
- Preview é somente visual. Não coloca blocos, não altera inventário e não tenta contornar permissões/anticheat.

## Java / Starling — descoberta técnica corrigida

Starling 0.9.0 distingue:
- **`.hmod`**: mod de conteúdo/dados; não é suficiente para implementar hooks de mouse, teclado e renderização arbitrária.
- **`.hnmod`**: mod nativo Horizon (Rust/mixins), compilado pelo serviço do Starling para a build exata do cliente em aparelhos ARM64 compatíveis.

Portanto, o alvo Java precisa ser um **`.hnmod`**, não um `.hmod`. JAR Fabric/Forge também não roda nativamente no Starling.

Documentação oficial consultada:
- https://github.com/starling-client/starling
- https://github.com/starling-client/starling/blob/starling/docs/starling-native-mods.md

## Referência de renderização

[Blazematica](https://github.com/selfmonoraque5/blazematica) já possui parser de schematics, ghost blocks, renderização e estado de placement bloqueado. O código consultado declara MIT. É uma referência técnica, não um binário pronto para Starling: ele está preso a uma revisão específica do Horizon e precisa de port/adaptação para o ABI/API da build Starling alvo.

Pontos confirmados no código de referência:
- `Slot` possui `shown` e `locked`.
- há comandos `show/hide` e `lock/unlock`.
- mouse direito já é identificado como botão 1 no caminho de mouse do mod.
- SHIFT atualmente é usado como modificador de movimento, não como trava do preview.
- o acompanhamento contínuo da mira ainda precisa ser implementado; o recurso de mover placement existente não equivale a esse comportamento.

A adaptação precisa manter Easy Place, printer e paste desligados. Não implementar criação/duplicação de itens nem bypass de servidor.

## Bedrock

Versão separada, sem compartilhar binários Java. Um resource pack sozinho não oferece um overlay genérico de blocos fantasma no mundo. Antes de prometer um `.mcpack`, é necessário confirmar uma API/add-on viável para renderização e entrada na versão Bedrock usada.

## Estado verificável

- [x] Branch isolada `shadow-builder-dev` criada; o lobby original não foi apagado.
- [x] Requisitos de controles registrados.
- [x] Fonte MIT com renderização de schematics e placements bloqueados identificada.
- [x] Formato nativo atual do Starling corrigido para `.hnmod` (não `.hmod`).
- [ ] Implementar toggle do preview no botão direito.
- [ ] Implementar seguir a mira enquanto desbloqueado.
- [ ] Implementar SHIFT para congelar a origem.
- [ ] Portar para a revisão/API exata do Starling e solicitar compilação ARM64.
- [ ] Testar em mundo local no Starling.
- [ ] Validar caminho de renderização Bedrock e construir pacote separado.

**Status:** ainda não há binário instalável. Nenhuma compilação nem teste in-game foi realizado. O próximo marco real é a implementação/port do `.hnmod`; não vou marcar como pronto antes de o Starling compilar e carregar o mod.
