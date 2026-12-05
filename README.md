# Forever Endgame BiS

Addon de **WoW Forever** que mostra, dentro do jogo, quais itens de endgame (nível 60) são upgrade para o seu personagem, com base nas BiS lists do [wowtbc.gg](https://wowtbc.gg/warcraftforever/bis-list/).

## Funcionalidades

- **Janela principal** (`/febis`): o melhor item de cada slot para a sua spec, com a fonte (boss, masmorra, profissão, reputação...), o encantamento recomendado e a sua situação no slot (`Equipped`, `You: #4`, `You: not listed`, `Empty`). Clique numa linha para ver as alternativas ranqueadas.
- **Etiqueta de fonte** em cores, na janela e no tooltip: `Quest`, `Dungeon`, `Crafted`, `BoE`, `Vendor` (inclui reputação), `PvP` ou `World`.
- **Qualquer classe e spec**: as 30 specs do site, escolhidas nos seletores do topo da janela.
- **Tooltip** (também no de comparação "Equipped"): em qualquer item da lista da sua spec aparece a posição dele (`Best in slot` ou `#3 of 10 · -2.0%`) e se ele está acima ou abaixo do item que você usa (`Upgrade over Eye of Rend (+0.5%)`).
- **Lista única**: os itens da lista Full do site vêm primeiro e, depois, os que só existem na Realistic (que deixa de fora épicos e BoE de world drop), marcados como `Realistic`.
- **Painel ao lado da janela de personagem** (tecla C): para cada slot, o item equipado com a posição dele (`BiS`, `#N`, `Not listed`, `Empty`) e o melhor item da lista quando há algo melhor. Clicar numa linha abre a janela no slot.
- **Setas de upgrade nas bolsas** padrão do jogo.
- **Botão no minimapa**, entrada no compartimento de addons e atalho de teclado.

## Instalação

1. Baixe o `ForeverEndgameBiS-vX.Y.Z.zip` na página de [Releases](https://github.com/Gabryelryba/forever-endgame-bis/releases).
2. Extraia a pasta `ForeverEndgameBiS` em `World of Warcraft\_forever_\Interface\AddOns`.
3. Entre no jogo e confira se o addon está ligado na lista de AddOns.

Para desenvolver, em vez de copiar, ligue a pasta do repositório à de AddOns:

```powershell
powershell -ExecutionPolicy Bypass -File tools\link-addon.ps1
```

Use `-AddOnsPath "<pasta>"` se o jogo estiver em outro lugar, e `-Remove` para desfazer o link. Depois de qualquer mudança, `/reload` no jogo.

## Uso

| Comando | O que faz |
|---|---|
| `/febis` | Abre ou fecha a janela |
| `/febis settings` | Abre as configurações |
| `/febis minimap` | Mostra ou esconde o botão do minimapa |
| `/febis debug` | Mostra a spec detectada e o item de cada slot no chat |
| `/febis panel` | Mostra onde o painel do personagem se encaixou e os frames vizinhos |

**Spec:** o addon tenta detectar a spec pelos talentos. Feral Tank, Survival Melee e Shockadin não têm aba própria de talentos: escolha uma delas no seletor de spec da janela (o addon pergunta se deve salvar) ou nas configurações.

**Ranking:** nas listas simuladas pelo site, cada alternativa tem uma diferença em % para o BiS (`delta`), e o ranking segue essa diferença. Por isso um item PvP "Premier" com `+1.5%` aparece acima do BiS que o site lista. Nas listas sem simulação (ex.: Holy Paladin) vale a posição na lista do site. Anéis e trinkets são comparados com o pior dos dois que você usa. Qualquer item da lista Full fica acima de um que só está na Realistic; entre os dois, o veredito sai sem %.

## Atualizar os dados

Os dados ficam em `ForeverEndgameBiS/Data/` e são gerados pelo scraper (Python 3.10+, só biblioteca padrão):

```sh
python3 tools/scraper/scrape.py --refresh
```

O scraper guarda cache em `tools/scraper/.cache/` e espera 1 s entre requisições. Correções manuais vão em `ForeverEndgameBiS/Data/Overrides.lua`, que o scraper nunca sobrescreve.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `ForeverEndgameBiS/` | O addon |
| `ForeverEndgameBiS/Data/` | BiS lists, itens e encantamentos gerados pelo scraper |
| `tools/scraper/` | Scraper do wowtbc.gg e seus testes |
| `tools/link-addon.ps1` | Liga a pasta do addon à pasta de AddOns do jogo |
| `tests/` | Testes em Lua 5.1 com imitação da API do WoW |
| `docs/` | Planejamento e checklist de validação em jogo |

## Testes

```sh
lua5.1 tests/run.lua
python3 -m unittest discover -s tools/scraper/tests
```

O GitHub Actions roda os dois em cada PR. Uma tag `vX.Y.Z` (igual à `## Version` do `.toc`) gera o zip e publica a release.

## Créditos

Dados de BiS: [wowtbc.gg](https://wowtbc.gg/warcraftforever/bis-list/), com a data da extração no rodapé da janela. Este projeto não é afiliado ao wowtbc.gg nem ao addon Forever Leveling BiS, que serviu só de referência de funcionalidades; nenhum código ou arte dele foi usado.

Licença: [MIT](LICENSE).
