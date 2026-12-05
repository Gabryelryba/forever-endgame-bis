# Validação em jogo — Forever Endgame BiS

Checklist da revisão dentro do WoW Forever (card `H5.1.3`). Antes de começar:

1. Rode `tools\link-addon.ps1` (ou copie a pasta `ForeverEndgameBiS` para `Interface\AddOns`).
2. No jogo: `/console scriptErrors 1` e `/reload`.
3. Anote em cada item: ✅ ok, ❌ problema (com print ou descrição), ➖ não se aplica.

Personagens sugeridos: **Warrior Fury**, **Druid Feral** e **Priest** (ou outro healer), todos nível 60.

## 1. Carregamento (`H1.1.2`)

- [ ] O addon aparece na lista de AddOns como "Forever Endgame BiS", com ícone.
- [ ] Ao logar, aparece `Forever Endgame BiS: v0.1.0 loaded.` no chat.
- [ ] Nenhum erro de Lua no login nem no `/reload`.
- [ ] Convivência: com o Forever Leveling BiS ligado ao mesmo tempo, os dois funcionam e `/bis` continua sendo dele.

## 2. Spec e equipamento (`H1.3`)

- [ ] `/febis debug` mostra a classe certa.
- [ ] Anotar o que aparece em `detected ... via ...`: método `specialization`, `talents` ou `nil` (o cliente não informou).
- [ ] A spec detectada bate com os talentos. Se aparecer `source default`, a detecção não funcionou neste cliente.
- [ ] Trocar talentos (ou trocar o conjunto ativo) atualiza a spec sem `/reload`.
- [ ] `/febis debug` lista o item de cada slot; trocar um item atualiza na hora.

## 3. Tooltip (`H2.2`)

- [ ] Passar o mouse num item da lista mostra o bloco `Endgame BiS | <Spec>`.
- [ ] Item BiS mostra `Best in slot`; alternativa mostra `#N of M` e o delta.
- [ ] Veredito certo contra o equipado: `Upgrade over ...`, `Below ...`, `Equipped`, `Upgrade: slot is empty`.
- [ ] Anéis e trinkets comparam com o pior dos dois equipados.
- [ ] Funciona em: bolsa, link no chat, janela de loot, vendedor e painel do personagem.
- [ ] O tooltip de comparação "Equipped" (ao lado) também mostra o bloco, com `Equipped` no veredito.
- [ ] Item de endgame fora da lista da sua spec (ex.: Verek's Loyal Wraps para Paladin) mostra `Not on the <Spec> list`.
- [ ] Holy Paladin (lista sem delta): mostra só a posição, sem %.
- [ ] A linha de posição traz a etiqueta de fonte colorida (ex.: `#3 of 12 · -2.0% · Dungeon`); item sem fonte no site não mostra etiqueta.

## 4. Janela (`H3`)

- [ ] `/febis` abre e fecha; ESC fecha; arrastar pela barra move; a posição continua depois de `/reload`.
- [ ] Os 17 slots de uma spec batem com o wowtbc.gg (lembrete: um item Premier com delta positivo aparece no lugar do BiS do site).
- [ ] Clicar numa linha expande e recolhe as alternativas; o equipado fica com fundo verde.
- [ ] Hover numa linha mostra o tooltip do item com as linhas do addon.
- [ ] Etiquetas de fonte: a 2ª linha do BiS mostra `<Etiqueta> · <fonte>`; as alternativas mostram a etiqueta depois do nome. Conferir alguns itens contra o site (quest, masmorra, craft, BoE, reputação, PvP).
- [ ] Shift+clique linka no chat; Ctrl+clique abre o provador.
- [ ] Nomes e ícones carregam (sem "Retrieving item information" que não some).
- [ ] Seletor de classe: dá para ver as 30 specs; outra classe não mostra a situação do personagem.
- [ ] Escolher outra spec da própria classe pergunta se deve salvar; `Use talents` volta ao automático.
- [ ] Druid Feral: salvar `Feral Tank` muda a lista, o tooltip e as setas.
- [ ] Lista única: os itens só da Realistic aparecem no fim das alternativas com a marca `Realistic`, e o tooltip deles mostra `· Realistic`.
- [ ] Não há mais alternador Full/Realistic na janela nem nas configurações; quem tinha escolhido Realistic antes não tem erro ao logar.
- [ ] Rodapé mostra `Data: wowtbc.gg · scraped <data>`.

## 5. Minimapa, comandos e atalho (`H4.1`)

- [ ] O botão aparece no minimapa; clique esquerdo abre a janela; clique direito abre as configurações.
- [ ] Arrastar move o botão em volta do minimapa e a posição continua depois de `/reload`.
- [ ] `/febis minimap` esconde e mostra.
- [ ] O compartimento de addons (se o cliente tiver) abre a janela.
- [ ] Menu de teclas: em "Forever Endgame BiS", definir uma tecla para "Open or close the window" e testar.

## 6. Setas nas bolsas (`H4.2`)

- [ ] Um item da lista melhor que o equipado ganha a seta verde no canto do slot.
- [ ] Visual da seta: textura, tamanho e posição estão bons? (anotar se precisa trocar)
- [ ] Equipar o item faz a seta sumir; desequipar faz voltar.
- [ ] Desligar "Upgrade arrows on bag items" remove todas.
- [ ] Banco: as setas aparecem nos slots do banco.
- [ ] Bolsa combinada (se usar) também mostra as setas.

## 7. Configurações (`H4.3`)

- [ ] O painel aparece nas opções do jogo (aba de addons) e abre por `/febis settings`.
- [ ] Cada opção tem efeito na hora e continua depois de `/reload`.
- [ ] "Tooltip: note endgame items that are not on your list" mostra `Not on the <Spec> list`.
- [ ] "Tooltip: show the item's rank for your other specs" mostra as outras specs.

## 8. Painel do personagem (`H8.1`)

- [ ] Abrir a janela de personagem (C) mostra o painel encostado à direita, com o título `Endgame BiS · <Spec>`.
- [ ] Cada slot mostra o item equipado e a posição (`BiS` dourado, `#N` amarelo, `Not listed` / `Empty` vermelho); `Best: <item>` aparece só quando há upgrade.
- [ ] Hover mostra o tooltip do item equipado (ou do melhor, se o slot está vazio).
- [ ] Clicar numa linha abre a janela principal com o slot expandido e visível.
- [ ] Trocar um item com o painel aberto atualiza a linha.
- [ ] O `x` fecha o painel até a próxima abertura da janela de personagem.
- [ ] Desligar "Panel beside the Character window" nas configurações esconde na hora.
- [ ] Com outro frame ou painel de addon encostado à direita da janela de personagem, o painel se encaixa depois dele, sem sobrepor (`/febis panel` lista os vizinhos encontrados).
- [ ] Rótulos dos slots inteiros, sem corte ("Shoulder", "Trink. 1").

## Resultado

| Seção | Resultado | Observações |
|---|---|---|
| 1. Carregamento | | |
| 2. Spec e equipamento | | |
| 3. Tooltip | | |
| 4. Janela | | |
| 5. Minimapa, comandos e atalho | | |
| 6. Setas nas bolsas | | |
| 7. Configurações | | |
| 8. Painel do personagem | | |
