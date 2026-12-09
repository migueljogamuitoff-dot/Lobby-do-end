# Shadow Builder

Projeto de holograma de construção para Minecraft, separado do lobby original.

## Controles solicitados

- **Botão direito:** alterna o holograma ligado/desligado. Quando ligado e desbloqueado, acompanha o bloco apontado pela mira.
- **SHIFT:** congela a posição atual do holograma no mundo. Enquanto congelado, a mira pode se mover sem deslocar a estrutura.
- **Botão direito novamente:** reativa o acompanhamento da mira e permite reposicionar.
- O holograma é apenas uma prévia visual local. Não coloca blocos, não altera inventário e não contorna permissões ou anticheat do servidor.

## Java / Starling

Alvo: Minecraft Java 26.3 no Starling Android. Starling usa o formato de mods Horizon; mods Java/Fabric/Forge em JAR não são compatíveis. O caminho de implementação é um mod nativo Rust empacotado como `.hmod`, compilado pelo próprio Starling quando a versão do jogo/API for compatível.

### Base técnica pesquisada

O projeto open-source [Blazematica](https://github.com/selfmonoraque5/blazematica) já implementa schematics como ghost blocks, posicionamento, renderização e placements bloqueados. É licenciado MIT e será usado como referência/base técnica, preservando créditos e licença. A adaptação necessária é mapear os controles acima sem ativar Easy Place, printer, paste ou qualquer ação de colocação automática em servidores de terceiros.

Versão de referência consultada: Blazematica 1.1.5, feita para Minecraft 26.3 / Horizon Nightly 2026-12-06 (commit `11cd443`). A compatibilidade exata com a build instalada do Starling ainda precisa ser confirmada no próprio launcher antes de gerar um pacote instalável.

## Bedrock

A versão Bedrock será um pacote independente. Não compartilhará binários nem código nativo com Java/Starling. A implementação precisa respeitar as APIs disponíveis na versão Bedrock do usuário; um resource pack sozinho não consegue criar um overlay arbitrário de blocos fantasma no mundo.

## Estado real

- [x] Repositório original preservado; trabalho isolado na branch `shadow-builder-dev`.
- [x] Controles e limites funcionais definidos.
- [x] Base Java/Horizon de holograma de schematics identificada.
- [ ] Adaptar o input de mouse direito para alternar preview/acompanhamento.
- [ ] Adaptar SHIFT para congelar/descongelar a origem do placement.
- [ ] Confirmar a revisão/API exata do Starling e compilar o pacote.
- [ ] Testar no mundo local antes de qualquer uso em servidor.
- [ ] Criar e testar pacote Bedrock separado.

**Não é um pacote instalável ainda.** Este arquivo registra o escopo e o estado verificável; nenhuma compilação ou teste in-game foi alegado.
