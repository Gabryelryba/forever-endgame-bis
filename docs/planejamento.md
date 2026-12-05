# Forever Endgame BiS — Planejamento

> Addon de WoW Forever que mostra, dentro do jogo, quais itens de endgame (nível 60) são upgrade para o personagem, com base nas BiS lists do [wowtbc.gg](https://wowtbc.gg/warcraftforever/bis-list/).
> Gerado em 2026-12-04 com a skill `jira-planejamento` (saída em arquivo, sem criar cards no Jira).

## Convenções

| Item | Valor |
|---|---|
| Repositório | `forever-endgame-bis` (GitHub, **público**, criado com o `gh` autenticado no WSL Ubuntu) |
| Nome do addon | Forever Endgame BiS (pasta `ForeverEndgameBiS`) |
| Cliente | WoW Forever, `## Interface: 16001` (mesmo do Forever Leveling BiS) |
| Pasta de AddOns | `C:\Games\World of Warcraft\_forever_\Interface\AddOns` |
| Idioma | Cards e código comentado em português; interface do addon em inglês (sem localização no MVP) |
| Prefixos de sub-tarefa | `[Repo]` infraestrutura do repositório/CI · `[Scraper]` ferramenta Python em `tools/scraper/` · `[Addon]` código Lua do addon. Um repositório só; o prefixo indica a área. |
| IDs dos cards | Cada sub-tarefa tem um ID `H<épico>.<história>.<n>` (ex.: `H1.1.2`), usado em branches, commits e PRs |
| Branch / commit | `feature/<id>-<resumo>` (ex.: `feature/h1.1.3-link-addon`); commits curtos em português, sem coautoria do Claude |

Sugestão: depois do repositório criado, rodar `plan-flow` para gerar um `projeto.md` com estas convenções.

## Status

Legenda: ⬜ pendente · 🔄 em andamento · 🔍 em PR ou aguardando outra etapa · ✅ concluído (código mesclado na `main`)

Coluna **Jogo**: validação dentro do WoW Forever pelo checklist [docs/validacao.md](validacao.md). Fica ⏳ até a revisão em jogo; ➖ quando não se aplica.

Ao mudar o status de um card, atualize o ícone na sub-tarefa e a tabela abaixo. Desvios do que estava planejado ficam registrados no próprio card, numa linha **Notas de execução**. A execução foi feita com **um PR por história** (um commit por história, com os IDs das sub-tarefas na descrição), mesclado com squash na ordem de dependência.

| ID | Sub-tarefa | Status | PR | Jogo |
|---|---|---|---|---|
| `H1.1.1` | Criar repositório no GitHub | ✅ | commit inicial | ➖ |
| `H1.1.2` | Esqueleto: `.toc`, namespace e eventos | ✅ | [#1](https://github.com/Gabryelryba/forever-endgame-bis/pull/1) | ⏳ |
| `H1.1.3` | Script de link para teste local | ✅ | [#2](https://github.com/Gabryelryba/forever-endgame-bis/pull/2) | ⏳ |
| `H1.2.1` – `H1.2.4` | Scraper, dados gerados e testes | ✅ | [#3](https://github.com/Gabryelryba/forever-endgame-bis/pull/3) | ➖ |
| `H1.3.1` – `H1.3.2` | Spec e equipamento (`/febis debug`) | ✅ | [#4](https://github.com/Gabryelryba/forever-endgame-bis/pull/4) | ⏳ |
| `H2.1.1` – `H2.1.3` | Motor de ranking e testes | ✅ | [#5](https://github.com/Gabryelryba/forever-endgame-bis/pull/5) | ⏳ |
| `H2.2.1` – `H2.2.3` | Tooltip | ✅ | [#6](https://github.com/Gabryelryba/forever-endgame-bis/pull/6) | ⏳ |
| `H3.1.1` – `H3.1.2` | Tema, componentes e janela | ✅ | [#7](https://github.com/Gabryelryba/forever-endgame-bis/pull/7) | ⏳ |
| `H3.2.1` – `H3.2.3` | Lista de BiS por slot | ✅ | [#8](https://github.com/Gabryelryba/forever-endgame-bis/pull/8) | ⏳ |
| `H3.3.1` – `H3.3.2` | Seletores de spec e de lista | ✅ | [#9](https://github.com/Gabryelryba/forever-endgame-bis/pull/9) | ⏳ |
| `H4.1.1` – `H4.1.2` | Minimapa, comando e atalho | ✅ | [#10](https://github.com/Gabryelryba/forever-endgame-bis/pull/10) | ⏳ |
| `H4.3.1` | Configurações | ✅ | [#11](https://github.com/Gabryelryba/forever-endgame-bis/pull/11) | ⏳ |
| `H4.2.1` | Setas de upgrade nas bolsas | ✅ | [#12](https://github.com/Gabryelryba/forever-endgame-bis/pull/12) | ⏳ |
| `H5.1.1` | README completo | 🔍 | PR do `H5.1` | screenshots depois da revisão em jogo |
| `H5.1.2` | CI e release por tag | 🔍 | PR do `H5.1` | tag `v0.1.0` só depois da revisão em jogo |
| `H5.1.3` | Checklist de validação em jogo | 🔍 | PR do `H5.1` | ⏳ preencher na revisão |
| `H6.1.1` – `H6.1.2` | Ranking combinado Full + Realistic | ✅ | [#14](https://github.com/Gabryelryba/forever-endgame-bis/pull/14) | ⏳ |
| `H6.2.1` – `H6.2.2` | Remover alternância, marcar Realistic | ✅ | [#14](https://github.com/Gabryelryba/forever-endgame-bis/pull/14) | ⏳ |
| `H7.1.1` – `H7.1.2` | Classificação de fonte no scraper | ✅ | [#15](https://github.com/Gabryelryba/forever-endgame-bis/pull/15) | ➖ |
| `H7.2.1` – `H7.2.2` | Etiquetas na janela e no tooltip | ✅ | [#15](https://github.com/Gabryelryba/forever-endgame-bis/pull/15) | ⏳ |
| `H8.1.1` – `H8.1.3` | Painel ao lado da janela de personagem | ✅ | [#16](https://github.com/Gabryelryba/forever-endgame-bis/pull/16) | ⏳ |

## Decisões tomadas

1. **Forever Leveling BiS só como referência.** O `LICENSE` dele é "All rights reserved" e proíbe copiar, modificar ou redistribuir código e dados. O novo addon reproduz **layout, fluxos e funcionalidades**, mas código, texturas e skin são escritos do zero. Nenhum arquivo de `ForeverLevelingBiS/` entra no repositório.
2. **Fonte de dados = JSON público do wowtbc.gg.** Cada spec tem `https://wowtbc.gg/page-data/warcraftforever/bis-list/<spec>/page-data.json` com:
   - `bisList["pre-raid"]` e `bisList["pre-raid-realistic"]`: `gear[slot]` = lista de `{id, name, alternative, delta}`. O BiS tem `alternative=false`; as alternativas trazem `delta` (% em relação ao BiS, ex.: `-1.5`; pode ser positivo na lista realistic);
   - `enchants[slot]`: o encantamento recomendado;
   - `gearData`: cerca de 650 itens, com `rarity`, `slot`, `type`, `ilvl`, `source`, `source_type`, `zone` e stats;
   - slots: `head, neck, shoulder, back, chest, wrist, hands, waist, legs, feet, finger 1, finger 2, trinket 1, trinket 2, weapon, off hand, ranged`.
   - Só a fase **Pre Raid** (nível 60) é usada: sem seletor de nível.
3. **Base local.** O scraper roda manualmente e gera arquivos `Data/*.lua`; o addon não acessa a internet. O README e a janela dão crédito ao wowtbc.gg e mostram a data da extração.
4. *(substituída pela decisão 8 na fase 2)* **As duas listas (Completa e Realistic)**, alternáveis na janela e nas configurações. O tooltip e as setas usam a lista escolhida.
5. **Ranking = ordem por `delta`** dentro do slot (BiS = 0). Regras de comparação:
   - *(ajuste na execução)* nem toda lista é simulada: specs com `simmed=false` (ex.: Holy Paladin) e slots "pinned" vêm **sem `delta`**. Nesses slots (`order="position"`) vale a posição na lista do site (1º = BiS) e o tooltip mostra só a posição, sem %. Itens "Premier" (PvP) podem ter `delta` positivo, ou seja, acima do BiS listado;
   - um item equipado que não está na lista conta como "abaixo de qualquer item da lista";
   - `finger 1/2` e `trinket 1/2` viram um ranking único (união deduplicada, menor perda vence) e comparam com o **pior** dos dois equipados;
   - um item que aparece em `weapon` e em `off hand` é avaliado nos dois slots, e o tooltip mostra o melhor resultado.
6. **Specs (30 no site — corrigido de 36 na execução —, 27 abas de talento).** A detecção automática usa a aba com mais pontos. Os casos ambíguos são Feral Tank/Feral DPS, Survival/Survival Melee e Retribution/Shockadin: o addon escolhe uma spec padrão e guarda um override manual por personagem (seletor na janela).
7. **Escopo:** janela principal, seletor de classe/spec, tooltip, botão no minimapa, `/comando` com key binding, setas de upgrade nas bolsas e configurações. **Fora do escopo:** painel do personagem, localização, wish list, quests, busca no leilão, níveis abaixo de 60.

## Riscos e pontos de atenção

- **Formato do JSON** (site em Gatsby): o caminho `page-data` pode mudar num deploy. O scraper falha de forma clara e testes com fixture protegem o parser.
- **Termos do wowtbc.gg:** não há `robots.txt` (404). O scraper baixa poucas páginas (30), com intervalo entre requisições e cache local. O crédito fica visível; se o site pedir, removemos ou atualizamos.
- **IDs custom do WoW Forever** (ex.: 271956, 284086): a API do cliente pode demorar para carregar nome e ícone. A UI usa `C_Item.RequestLoadItemDataByID` e redesenha no evento `GET_ITEM_INFO_RECEIVED`, com o nome do `Data/Items.lua` como fallback.
- **Tooltip:** usar `TooltipDataProcessor.AddTooltipPostCall` quando existir, senão `OnTooltipSetItem` (o cliente 16001 tem os dois caminhos, como o addon de referência trata).
- **Lista "não ordenada":** o aviso geral do site diz que os itens não estão em ordem, mas as listas por spec trazem `delta`. Se algum slot vier sem `delta`, o item entra como "listado, sem posição" e não gera seta de upgrade.

---

## Ordem de execução sugerida

```
E1 Fundação e dados
  H1.1 Repositório e esqueleto ──┐
  H1.2 Scraper ──────────────────┼─► H1.3 Personagem ─► E2 Ranking e tooltip ─► E3 Janela ─► E4 Acesso e bolsas ─► E5 Release
                                 │
  (H1.1 e H1.2 em paralelo) ─────┘
```

1. H1.1 → H1.2 (pode começar em paralelo com H1.1 depois do repositório existir) → H1.3
2. H2.1 → H2.2: depende de `Data/BisLists.lua` (H1.2) e de `Player`/`Equipped` (H1.3)
3. H3.1 → H3.2 → H3.3: depende do motor de ranking (H2.1)
4. H4.1 e H4.3 em paralelo; H4.2 depende de H2.1 e H4.3
5. E5 por último

**Total:** 5 épicos, 12 histórias, 29 sub-tarefas.

---

## Épico 1 — Fundação: repositório, base de dados e personagem

**Objetivo:** o addon carrega no jogo, conhece todas as BiS lists de nível 60 do wowtbc.gg e sabe a classe, a spec e o equipamento do personagem (verificável com `/febis debug`).

### H1.1 — Repositório e esqueleto do addon
Repositório público criado e um addon vazio que carrega no WoW Forever sem erros.

1. ✅ `H1.1.1` **[Repo] Criar repositório `forever-endgame-bis` no GitHub**
   - No WSL: `gh auth status` para confirmar a conta e depois `gh repo create forever-endgame-bis --public --clone`.
   - Arquivos iniciais: `README.md` (objetivo e crédito ao wowtbc.gg), `LICENSE` (MIT para o código próprio), `.gitignore` (`tools/scraper/.cache/`, `__pycache__/`, `*.zip`), `.editorconfig`.
   - Estrutura: `ForeverEndgameBiS/` (o addon) e `tools/scraper/`.
   - **Aceite:** repositório público visível, `main` com o commit inicial e nenhum arquivo do Forever Leveling BiS.
   - **Notas de execução:** o repositório foi iniciado localmente (`git init`) e criado com `gh repo create` sem `--clone`. Entraram também arquivos fora do card, pedidos pelo usuário para impedir coautoria do Claude nos commits: `.gitattributes`, `.claude/settings.json` (`attribution` vazio) e o hook `.githooks/commit-msg` (ativado com `git config core.hooksPath .githooks`, a ser repetido em cada clone). O planejamento foi movido para `docs/planejamento.md`.
2. ✅ `H1.1.2` **[Addon] Esqueleto: `.toc`, namespace e eventos**
   - `ForeverEndgameBiS/ForeverEndgameBiS.toc`: `Interface: 16001`, `SavedVariables: ForeverEndgameBiSDB`, `SavedVariablesPerCharacter: ForeverEndgameBiSChar` e a ordem de carga (`Core.lua`, `Data/*.lua`, módulos).
   - `Core.lua`: `local addonName, ns = ...`, `ns.Print`, um barramento de eventos simples (`ns.On(event, fn)`), defaults de SavedVariables em `PLAYER_LOGIN` e helpers de item (`ns.ItemLink`, `ns.RequestItem`).
   - **Aceite:** o addon aparece na lista de AddOns, carrega sem erro no `/console scriptErrors 1` e imprime a versão no login.
   - **Notas de execução:** [PR #1](https://github.com/Gabryelryba/forever-endgame-bis/pull/1), branch `feature/esqueleto-addon` (criada antes da convenção de IDs).
     - Os padrões das SavedVariables são aplicados no `ADDON_LOADED` (não no `PLAYER_LOGIN`), porque é nesse evento que o cliente entrega as SavedVariables; o `PLAYER_LOGIN` imprime a versão e dispara a mensagem interna `READY`.
     - Além de `ns.On`, o Core tem `ns.Off`, `ns.Fire` (mensagens internas), `ns.RegisterEvent`/`ns.UnregisterEvent` (eventos do jogo, tolerante a eventos desconhecidos) e `ns.ItemName`, `ns.ItemQuality`, `ns.ItemIcon`, `ns.ItemIdFromLink`.
     - O `.toc` lista só `Core.lua` por enquanto; `Data/*.lua` e os módulos entram nos cards que os criam.
     - Validação em jogo pendente (checklist `docs/validacao.md`, seção 1).
3. ✅ `H1.1.3` **[Repo] Script de link para teste local**
   - `tools/link-addon.ps1`: cria uma junction (`New-Item -ItemType Junction`) de `C:\Games\World of Warcraft\_forever_\Interface\AddOns\ForeverEndgameBiS` para a pasta do repositório e recusa se já existir uma pasta real com esse nome.
   - **Aceite:** depois de rodar o script, um `/reload` no jogo reflete as mudanças do repositório.

### H1.2 — Scraper do wowtbc.gg gerando a base local
`python tools/scraper/scrape.py` gera os arquivos de dados a partir do site.

1. ✅ `H1.2.1` **[Scraper] Descobrir specs e baixar os JSONs com cache**
   - `tools/scraper/scrape.py` (Python 3.11+, `requests`), com `requirements.txt`.
   - Lê `page-data/warcraftforever/bis-list/page-data.json` (ou a lista fixa dos 36 slugs, se a página índice não trouxer os links) e baixa `page-data/warcraftforever/bis-list/<slug>/page-data.json`.
   - Cache em `tools/scraper/.cache/`, 1 s entre requisições, User-Agent genérico (`forever-endgame-bis-scraper`) e flag `--refresh`.
   - **Aceite:** baixa as 36 specs; a segunda execução não faz requisições sem `--refresh`.
2. ✅ `H1.2.2` **[Scraper] Gerar `Data/BisLists.lua`**
   - Estrutura: `ns.BisLists[classFile][specKey] = { full = { [slot] = { {id=, delta=0}, ... } }, realistic = {...}, enchants = { full = {[slot]=id}, realistic = {...} } }`.
   - Mapear classes para o `classFile` do jogo (`WARRIOR`, `DRUID`...) e o slug para `specKey` (`fury`, `feral-tank`, `survival-melee`, `shockadin`...).
   - Ordenar por `delta` decrescente, com o BiS primeiro. Normalizar os slots (`finger 1` vira `finger1` etc.).
   - Cabeçalho `-- GERADO por tools/scraper/scrape.py em <data>. Não editar; correções em Data/Overrides.lua`.
   - **Aceite:** o arquivo carrega no jogo sem erro e `ns.BisLists.WARRIOR.fury.full.head[1].id == 12640` (Lionheart Helm, na data do planejamento).
3. ✅ `H1.2.3` **[Scraper] Gerar `Data/Items.lua`, `Data/Enchants.lua` e `Data/Meta.lua`**
   - `ns.Items[id] = {name=, quality=, slot=, type=, ilvl=, source=, sourceType=, zone=}`, só com os itens referenciados pelas listas (união dos `gearData` de todas as specs).
   - `ns.Enchants[id] = {name=, text=, source=}`.
   - `ns.Meta = {scrapedAt="AAAA-MM-DD", source="wowtbc.gg", specs=36}`.
   - Cria um `Data/Overrides.lua` vazio (correções manuais aplicadas por cima).
   - **Aceite:** todo id citado em `BisLists` existe em `Items`; o script falha se faltar algum.
4. ✅ `H1.2.4` **[Scraper] Testes e validações**
   - `tools/scraper/tests/` com `pytest`, usando a fixture de um JSON real reduzido (fury-warrior).
   - Testes: parser, ordenação, normalização de slot, escape de strings Lua (aspas e apóstrofos, ex.: "Scarlet Executioner's Guise").
   - Validações em runtime: slot desconhecido, id duplicado no mesmo slot, spec sem lista e mudança de formato (chave `pageContext.bisList` ausente), sempre com mensagem clara.
   - **Aceite:** `pytest` verde; uma fixture com formato alterado gera erro legível.

**Notas de execução (H1.2):**
- A página índice (`bis-list/page-data.json`) não traz os links das specs; o scraper usa a lista fixa, que tem **30** specs (não 36).
- Só biblioteca padrão do Python (`urllib`, `unittest`): sem `requests`, sem `requirements.txt`, sem `pytest` (não há pip/sudo no WSL). Testes: `python3 -m unittest discover -s tools/scraper/tests`.
- A estrutura gerada ficou `ns.BisLists[CLASSE][spec][full|realistic] = { slots = { [slot] = { order = "delta"|"position", items = { {id=, delta=}, ... } } }, enchants = { [slot] = id } }`, com os itens na **ordem do site** (o ranking calcula a ordem em `H2.1`). Slots sem `delta` ficam com `order="position"`. Também é gerado `ns.SpecList` (classes e specs na ordem do site, com nome de exibição).
- `ns.Items` guarda `name, quality, equip (tipo de slot do site), type, ilvl, icon, source, sourceType`. O ícone vira fallback em `ns.ItemIcon`. Resultado da primeira extração: 30 specs, 1603 itens, 40 encantamentos.
- `Data/Overrides.lua` é aplicado por `ns.ApplyOverrides()` no `ADDON_LOADED` e nunca é sobrescrito pelo scraper.
- `tests/test_data.lua` (Lua) verifica a integridade dos dados gerados.

### H1.3 — Detecção de personagem e equipamento
O addon sabe quem é o personagem e o que ele veste.

1. ✅ `H1.3.1` **[Addon] `Player.lua`: classe e spec**
   - Classe via `UnitClass("player")`; spec pela aba com mais pontos (`GetTalentTabInfo`), mapeada para o `specKey`.
   - Specs ambíguas: Druid aba Feral → `feral-dps` por padrão; Hunter Survival → `survival`; Paladin Retribution → `retribution`. O override manual fica em `ForeverEndgameBiSChar.specOverride`.
   - Recalcula em `PLAYER_TALENT_UPDATE`, `CHARACTER_POINTS_CHANGED` e `ACTIVE_TALENT_GROUP_CHANGED` (se existir) e dispara `ns.Fire("SPEC_CHANGED")`.
   - **Aceite:** `/febis debug` mostra classe, spec detectada e override; trocar talentos atualiza sem `/reload`.
2. ✅ `H1.3.2` **[Addon] `Equipped.lua`: leitura do equipamento**
   - Mapeia os slots da lista para os inventory slots (`INVSLOT_HEAD`... `INVSLOT_RANGED`; `finger1/2` → 11/12; `trinket1/2` → 13/14).
   - `ns.Equipped.Get(slot)` → itemId; cache invalidado em `PLAYER_EQUIPMENT_CHANGED`, que dispara `ns.Fire("GEAR_CHANGED")`.
   - **Aceite:** `/febis debug` lista o item equipado em cada slot; trocar um item atualiza na hora.

**Notas de execução (H1.3):**
- O Forever Leveling BiS registra que o WoW Forever "não tem API que informe a spec" e que o cliente usa o sistema de talentos estilo Retail. Por isso a detecção tenta, nesta ordem: `GetSpecialization()` (estilo Retail; druida com 4 specs separa `feral-tank`), depois os pontos por aba (`GetTalentTabInfo`, aceitando as duas assinaturas conhecidas) e, se nada funcionar, cai na 1ª spec do site com `source="default"`. **Validar em jogo** qual método responde: `/febis debug` mostra `detected ... via <método>`.
- Eventos ouvidos: `PLAYER_TALENT_UPDATE`, `CHARACTER_POINTS_CHANGED`, `ACTIVE_TALENT_GROUP_CHANGED`, `ACTIVE_COMBAT_CONFIG_CHANGED` e `PLAYER_SPECIALIZATION_CHANGED` (os que o cliente não conhece são ignorados).
- O override fica em `ForeverEndgameBiSChar.specOverride` (`false` = automático), definido por `ns.Player.SetOverride`.
- Slots e inventory slots ficaram em `ns.SLOTS` (`Equipped.lua`), compartilhado com a UI.
- `Commands.lua` foi criado já aqui (com `/febis debug` e um registro de subcomandos); `H4.1.2` só acrescenta os outros subcomandos. Decidido usar **só `/febis`**: registrar `/bis` depois do carregamento não funciona de forma confiável e conflita com o Forever Leveling BiS.

---

## Épico 2 — Ranking e tooltip

**Objetivo:** ao passar o mouse em qualquer item (bolsa, link no chat, loot, vendedor, painel do personagem), o tooltip diz a posição dele na BiS list da spec e se é melhor ou pior que o item equipado.

### H2.1 — Motor de ranking
Uma API interna única que a UI, o tooltip e as setas usam.

1. ✅ `H2.1.1` **[Addon] `Ranking.lua`: índice e posição**
   - Na carga, monta `index[class][spec][variant][itemId] = { {slotGroup, rank, delta}, ... }`.
   - Grupos de slot: `finger` (união de finger1/2), `trinket` (união de trinket1/2), `weapon`, `offhand` e os demais. Na união vale o menor `delta` do item, sem duplicatas.
   - `ns.Ranking.Get(itemId, class, spec, variant)` → entradas ou `nil`.
   - **Aceite:** coberto pelos testes da sub-tarefa 3.
2. ✅ `H2.1.2` **[Addon] `Ranking.Compare`: veredito contra o equipado**
   - `ns.Ranking.Compare(itemId, ctx)` → `{rank, total, delta, equippedId, equippedDelta, verdict = "bis"|"upgrade"|"sidegrade"|"downgrade"|"unlisted"}`.
   - Regras da seção "Decisões tomadas", item 5: equipado fora da lista = pior; finger e trinket comparam com o pior dos dois; weapon e off hand ficam com o melhor slot.
   - Um item idêntico ao equipado → `equipped` (sem seta).
   - **Aceite:** coberto pelos testes da sub-tarefa 3.
3. ✅ `H2.1.3` **[Addon] Testes unitários em Lua 5.1**
   - `tests/` com um runner mínimo (`lua tests/run.lua`) e stubs de `UnitClass`, `GetInventoryItemID` e `C_Item`.
   - Casos: BiS, alternativa melhor e pior que o equipado, equipado fora da lista, anéis (o pior dos dois), item nas duas mãos e variante realistic com delta positivo.
   - **Aceite:** todos os casos passam localmente (Lua 5.1 no WSL: `sudo apt install lua5.1`).
   - **Notas de execução:** a base foi adiantada no PR #1 (`H1.1.2`) para testar o Core: `tests/run.lua` (runner), `tests/wow_stubs.lua` (stubs de `CreateFrame`, `DEFAULT_CHAT_FRAME`, `C_AddOns`, `C_Item`, `geterrorhandler`) e `tests/test_core.lua` (14 testes). Novos arquivos de teste entram na lista `TEST_FILES` do runner. Sem sudo no WSL, o Lua 5.1 foi extraído dos pacotes oficiais do Ubuntu (`apt-get download lua5.1 liblua5.1-0` + `dpkg -x`) em `~/.local/opt/lua51`. Concluído no PR de `H2.1`: stubs de personagem (`UnitClass`, talentos, `GetInventoryItemID`), `M.LoadAddon`/`M.Login` e `tests/test_ranking.lua` com todos os casos do card (15 testes, listas falsas e estáveis).

**Notas de execução (H2.1):**
- `Ranking.lua` pontua cada item pelo `delta` (slots `order="delta"`) ou por `-posição` (slots `order="position"`) e ordena de forma estável (empate mantém a ordem do site). Por isso um item "Premier" com `delta` +1.5 fica em 1º, acima do BiS listado pelo site.
- Grupos de comparação em `Ranking.GROUPS`: `finger` (finger1+finger2) e `trinket` (trinket1+trinket2) unidos; os demais 1:1. Se um dos slots do grupo não tem delta, o grupo inteiro usa posição.
- `ns.Ranking.Compare(itemId, ctx)` → `{group, mode, rank, total, delta, isBis, verdict, gain, equippedId, equippedRank, equippedDelta}`. O "BiS" virou o campo `isBis` (rank 1), separado do `verdict`, que fica `equipped|upgrade|sidegrade|downgrade`. `gain` é em pontos de % (delta) ou posições, e `nil` quando o equipado está fora da lista ou o slot está vazio.
- Off hand vazia (inclusive com arma de duas mãos equipada) conta como "fora da lista": qualquer off hand listada aparece como upgrade. Revisar em jogo se incomodar.
- Extras: `ns.Ranking.Group(...)` (lista ordenada para a UI), `ns.Ranking.GroupOfSlot(slot)`, `ns.Ranking.PlayerContext()`, `ns.Ranking.IsUpgrade(itemId)` e `ns.Ranking.Reset()`.

### H2.2 — Informações no tooltip
O jogador vê o veredito em qualquer tooltip de item.

1. ✅ `H2.2.1` **[Addon] `Tooltip.lua`: hook nos tooltips**
   - `TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, ...)` quando disponível; senão `HookScript("OnTooltipSetItem")` em `GameTooltip`, `ItemRefTooltip` e `ShoppingTooltip1/2`.
   - Extrai o itemId do link e não adiciona linhas duplicadas se o hook disparar duas vezes.
   - **Aceite:** passar o mouse em itens de bolsa, chat, loot e vendedor aciona o hook, sem erros.
2. ✅ `H2.2.2` **[Addon] Linhas do veredito**
   - Formato: `Forever Endgame BiS · Fury (Completa)`, depois `BiS` ou `#3 de 10 · -2.0%`, depois `Upgrade sobre <item equipado> (+1.5%)` em verde, ou `Abaixo do seu (-0.5%)` em vermelho / `Equipado`.
   - Um item fora da lista da spec não ganha linha (ou ganha uma linha cinza "Fora da lista", configurável).
   - Mostra o encantamento recomendado do slot em uma linha discreta.
   - **Aceite:** com o Lionheart Helm, um Fury Warrior vê "BiS"; com o Eye of Rend equipado, o Fury Visor aparece como upgrade (+0.5%).
3. ✅ `H2.2.3` **[Addon] Outras specs da classe no tooltip (opcional)**
   - Uma linha por spec da mesma classe em que o item está listado (`Arms: #2`), desligada por padrão.
   - **Aceite:** com a opção ligada, aparecem as outras specs; desligada, só a spec ativa.

**Notas de execução (H2.2):**
- Textos em inglês (interface sem localização): `Endgame BiS | <Spec> · Full/Realistic`, `Best in slot` ou `#N of M · -x.x%`, `Upgrade over <item> (+x.x%)`, `Upgrade: slot is empty`, `Upgrade: <item> is not on the list`, `Same rank as <item>`, `Below <item> (-x.x%)`, `Equipped`, `Enchant: <nome>`. Em listas por posição, o ganho aparece em posições (`+2 positions`).
- O hook vale só para `GameTooltip` e `ItemRefTooltip`. Os tooltips de comparação (`ShoppingTooltip1/2`) ficaram de fora, ao contrário do card, para não repetir o bloco ao lado do item sob o mouse.
- Hook instalado um frame depois do login (`C_Timer.After(0)`), para o bloco ficar abaixo das linhas de outros addons. Erros no hook são reportados uma vez só.
- O tooltip é refeito a cada atualização (bolsas a cada ~0,2 s), então não há trava permanente por item: a proteção só evita duas inserções no mesmo preenchimento.
- `ns.Tooltip.Lines(itemId, ctx)` devolve as linhas sem tocar na UI (testável e reaproveitável).

---

## Épico 3 — Janela principal

**Objetivo:** `/febis` abre uma janela com o melhor item de cada slot e as alternativas ranqueadas, para a spec do personagem ou qualquer outra spec de qualquer classe.

### H3.1 — Base visual própria
Componentes e tema próprios (sem reaproveitar a skin "Elwynn").

1. ✅ `H3.1.1` **[Addon] `Theme.lua` e `Widgets.lua`**
   - Paleta e fontes próprias; componentes: janela com título e botão de fechar, botão, dropdown, checkbox/toggle, scroll frame e linha de item (ícone + nome + texto à direita).
   - Texturas só do próprio cliente (`Interface\Buttons\...`) ou criadas para o projeto.
   - **Aceite:** um frame de demonstração (`/febis widgets`, removido depois) mostra todos os componentes funcionando.
2. ✅ `H3.1.2` **[Addon] `UI.lua`: janela principal**
   - Janela movível com posição salva em `ForeverEndgameBiSDB.window`; fecha com ESC (`UISpecialFrames`); tamanho fixo com scroll.
   - Rodapé: "Dados: wowtbc.gg · extraídos em `<ns.Meta.scrapedAt>`".
   - **Aceite:** abre e fecha, lembra a posição depois de `/reload` e fecha com ESC.

**Notas de execução (H3.1):**
- `Theme.lua`: paleta escura e plana com dourado de destaque; só texturas sólidas (`SetColorTexture`) e fontes padrão do cliente. Nenhuma textura do Forever Leveling BiS.
- `Widgets.lua`: `Panel`, `Window` (borda de 1 px sem `BackdropTemplate`, título arrastável, botão de fechar, ESC via `UISpecialFrames`, posição salva em `ns.db.window`), `Button`, `Toggle` (segmentado), `Checkbox`, `Dropdown` próprio (sem `UIDropDownMenu`), `Scroll` (roda do mouse + barra fina) e `ItemRow`.
- O frame de demonstração `/febis widgets` do card não foi criado: os componentes ficam cobertos pelos testes da janela (`tests/test_ui.lua`, com widgets falsos em `tests/wow_stubs.lua`).
- `UI.lua` nesta etapa: janela 470×600 com rodapé `Data: wowtbc.gg · scraped <data> · v<versão>`, `/febis` (sem argumento) abre/fecha.

### H3.2 — Lista de BiS por slot
O conteúdo central da janela.

1. ✅ `H3.2.1` **[Addon] Linhas por slot com o BiS**
   - Uma linha por slot, na ordem do site: ícone, nome na cor da qualidade, `source` / `zone` (ex.: "Warchief Rend Blackhand · Blackrock Spire: Upper"), encantamento recomendado e marca "equipado" ou "você tem: #N".
   - **Aceite:** para Fury Warrior (Completa), os 17 slots batem com o site na data da extração.
2. ✅ `H3.2.2` **[Addon] Alternativas expansíveis**
   - Clicar na linha expande as alternativas com posição e `delta`; o item equipado fica destacado.
   - **Aceite:** expandir Head mostra as 10 opções do site, na mesma ordem e com os mesmos deltas.
3. ✅ `H3.2.3` **[Addon] Interações e carregamento de itens**
   - Hover mostra o tooltip do jogo (com as linhas do E2); Shift+clique linka no chat; Ctrl+clique abre o provador (`DressUpItemLink`).
   - Itens não carregados usam `ns.RequestItem` e redesenham em `GET_ITEM_INFO_RECEIVED`, sem loop de requisições.
   - **Aceite:** sem nomes "Retrieving item information" persistentes; nenhuma requisição repetida para o mesmo id na sessão.

**Notas de execução (H3.2):**
- Cada linha mostra o **1º da lista ordenada do slot** (`ns.Ranking.Slot`, mesma regra do ranking): um item Premier com `delta` positivo aparece no lugar do BiS do site, e o BiS do site vira `#2`. A janela mostra os slots como o site (`finger1` e `finger2` separados); o tooltip compara anéis e trinkets pelo grupo unido, então a posição pode diferir em 1 ou 2 entre os dois.
- Situação do personagem (só para a própria classe): `Equipped`, `You: #N`, `You: not listed`, `Empty`. O item equipado ganha fundo verde.
- Deltas iguais a 0 não são exibidos (janela e tooltip), para não aparecer `+0.0%`.
- Hover usa `GameTooltip:SetHyperlink("item:<id>")`, que também recebe as linhas do tooltip do addon. Redesenho em `GEAR_CHANGED`, `SPEC_CHANGED`, `SETTINGS_CHANGED` e, agrupado em 0,1 s, em `ITEM_LOADED`.

### H3.3 — Seletores de spec e de lista
O jogador navega por qualquer classe e spec.

1. ✅ `H3.3.1` **[Addon] Seletor de classe e spec**
   - Dois dropdowns (classe com cor e ícone, spec com ícone); a janela abre na spec detectada ou no override.
   - Botão "Minha spec" volta para a do personagem. Escolher uma spec da própria classe pergunta se é para salvar como override (resolve Feral Tank, Survival Melee e Shockadin).
   - Com uma spec de outra classe, a marca "equipado" e as comparações ficam ocultas.
   - **Aceite:** dá para ver as 30 specs; o override persiste por personagem e é usado pelo tooltip.
2. ✅ `H3.3.2` **[Addon] Alternância Completa / Realistic**
   - Toggle no topo da janela, salvo em `ForeverEndgameBiSDB.variant`; dispara `ns.Fire("SETTINGS_CHANGED")`, e o tooltip e as setas acompanham.
   - **Aceite:** alternar muda a lista na hora e o veredito do tooltip segue a variante escolhida.

**Notas de execução (H3.3):**
- `UIControls.lua`: dropdown de classe (cor da classe), dropdown de spec, botão `My spec` (só aparece vendo outra spec), alternador `Full | Realistic` e linha `Your spec: <spec> (from talents | saved | default, pick yours)`.
- Escolher outra spec da própria classe abre um `StaticPopup` ("Use <spec> as your spec for tooltips and bag arrows?"). Com override salvo aparece o botão `Use talents`, que volta à detecção automática.
- Ao trocar de classe, a janela abre na 1ª spec da classe na ordem do site.

---

## Épico 4 — Acesso rápido, setas nas bolsas e configurações

**Objetivo:** abrir o addon com um clique ou tecla e ver de relance, nas bolsas, quais itens são upgrade.

### H4.1 — Botão no minimapa, comando e atalho
1. ✅ `H4.1.1` **[Addon] `Minimap.lua`: botão arrastável**
   - Botão em volta do minimapa, posição (ângulo) salva; clique abre e fecha a janela; tooltip com o nome e o atalho. Registra também `AddonCompartmentFunc` no `.toc`.
   - **Aceite:** arrastar e reposicionar persiste; pode ser escondido nas configurações.
2. ✅ `H4.1.2` **[Addon] `Commands.lua` e `Bindings.xml`**
   - `/febis` (e `/bis` só se nenhum outro addon tiver registrado, já que o Forever Leveling BiS usa `/bis`): sem argumento abre e fecha a janela; também aceita `settings`, `minimap` e `debug`.
   - Key binding "Abrir/fechar Forever Endgame BiS".
   - **Aceite:** os comandos funcionam com o Forever Leveling BiS instalado ao mesmo tempo, sem conflito.

**Notas de execução (H4.1):**
- Ícone do botão e do `## IconTexture`: `Interface\Icons\INV_Helmet_36`, textura do próprio cliente. Moldura com as texturas padrão de botão de minimapa do cliente.
- Clique esquerdo abre/fecha a janela; clique direito abre as configurações (`H4.3`); arrastar muda o ângulo, salvo em `ns.db.minimap.angle`.
- `/febis minimap` mostra/esconde. Atalho em `Bindings.xml` (`FOREVERENDGAMEBIS_TOGGLE`), definido no menu de teclas do jogo, em "Forever Endgame BiS".
- Comando: só `/febis` (ver notas de `H1.3`).

### H4.2 — Setas de upgrade nas bolsas
1. ✅ `H4.2.1` **[Addon] `BagMarks.lua`: marcar upgrades**
   - Hook nos frames de bolsa padrão (`ContainerFrame_Update` / `hooksecurefunc`, conforme o cliente) e também no banco.
   - Mostra uma seta verde no canto do slot quando `Ranking.Compare` → `upgrade` para a spec e variante ativas; atualiza em `BAG_UPDATE_DELAYED`, `GEAR_CHANGED`, `SPEC_CHANGED` e `SETTINGS_CHANGED`.
   - Arte da seta própria.
   - **Aceite:** um item listado melhor que o equipado ganha a seta; equipar o item faz a seta sumir; desligar nas configurações remove todas.

**Notas de execução (H4.2):**
- Hook nos frames de bolsa modernos do cliente (`ContainerFrameCombinedBags`/`ContainerFrameN` com `UpdateItems` + `EnumerateValidItems`), com fallback para `ContainerFrame_Update`, e em `BankFrameItemButton_Update` para o banco. Links via `C_Container.GetContainerItemLink`.
- A seta é a textura `Interface\Buttons\UI-MicroStream-Green` do próprio cliente, invertida para apontar para cima, no canto superior direito do slot. **Validar o visual em jogo.**
- Só as bolsas padrão do jogo: addons de bolsa (Baganator, Bagnon etc.) ficam fora do escopo.
- Repinta em `GEAR_CHANGED`, `SPEC_CHANGED`, `SETTINGS_CHANGED` e `ITEM_LOADED`; as próprias bolsas repintam ao mudar de conteúdo.

### H4.3 — Configurações
1. ✅ `H4.3.1` **[Addon] `Options.lua`: painel de opções**
   - Painel na interface de opções do jogo (`Settings.RegisterCanvasLayoutCategory`, ou `InterfaceOptions_AddCategory` como fallback) e também acessível pela janela.
   - Opções: lista Completa/Realistic, setas nas bolsas, botão no minimapa, linha "Fora da lista" no tooltip, outras specs no tooltip, override de spec.
   - **Aceite:** cada opção persiste após `/reload` e tem efeito imediato.

**Notas de execução (H4.3):**
- `Options.lua` registra o painel com `Settings.RegisterCanvasLayoutCategory` + `Settings.RegisterAddOnCategory`, com fallback para `InterfaceOptions_AddCategory`. Abre por `/febis settings`, pelo clique direito no minimapa ou na lista de addons das opções do jogo.
- Opções: lista `Full/Realistic`, spec (`Automatic (talents)` ou uma spec fixa da classe), setas nas bolsas, botão do minimapa, linha "fora da lista" no tooltip e posição nas outras specs. Tudo salva na hora e dispara `SETTINGS_CHANGED`.

---

## Épico 5 — Release

**Objetivo:** qualquer pessoa consegue baixar e instalar o addon a partir do GitHub.

### H5.1 — Documentação, empacotamento e validação em jogo
1. 🔍 `H5.1.1` **[Repo] README completo**
   - Instalação, screenshots (janela, tooltip, seta), comandos, como atualizar os dados (`scrape.py`), crédito e link ao wowtbc.gg e nota de que o projeto não é afiliado ao Forever Leveling BiS.
   - **Aceite:** um usuário novo instala seguindo só o README.
2. 🔍 `H5.1.2` **[Repo] Empacotamento e release por tag**
   - GitHub Actions: em tag `v*`, gera `ForeverEndgameBiS-vX.Y.Z.zip` só com a pasta do addon e publica como Release. Também roda os testes Python (`unittest`) e Lua nos PRs.
   - **Aceite:** a tag `v0.1.0` gera um release com um zip instalável.
3. 🔍 `H5.1.3` **[Addon] Checklist de validação em jogo**
   - `docs/validacao.md`: testar com 3 classes (Warrior, Druid feral, Priest), as duas variantes, troca de talentos, troca de equipamento, os 17 slots, anéis e trinkets, arma 2H e dual wield, e convivência com o Forever Leveling BiS instalado.
   - **Aceite:** checklist preenchido sem erros de Lua (`/console scriptErrors 1`).

**Notas de execução (H5.1):**
- README reescrito: funcionalidades, instalação (zip da release ou `tools/link-addon.ps1`), comandos, regra do ranking, atualização dos dados, estrutura, testes e créditos. **Screenshots entram depois da revisão em jogo.**
- `.github/workflows/ci.yml`: em PRs e na `main`, roda a checagem de sintaxe (`luac5.1 -p`), os testes Lua e os do scraper. Em tag `v*`, confere se a tag bate com o `## Version` do `.toc`, gera `ForeverEndgameBiS-<tag>.zip` e publica a release com `gh release create`, sem actions de terceiros.
- A tag `v0.1.0` **não foi criada**: a release fica para depois da revisão em jogo e das correções que ela trouxer.
- `docs/validacao.md`: checklist em 7 seções (carregamento, spec, tooltip, janela, minimapa/atalho, setas, configurações), com os pontos marcados "validar em jogo" nas notas dos cards.

---

# Fase 2 — Ajustes pedidos em 2026-12-05

Pedidos do usuário:
1. Rodar as duas listas (Full e Realistic) ao mesmo tempo, com os itens da Full na frente dos da Realistic na ordem de qualidade.
2. Mostrar de onde vem o item (quest, dungeon, BoE, craftado...), como o Forever Leveling BiS faz.
3. Mostrar uma lista de itens ao lado da janela de personagem, como o Forever Leveling BiS faz.

## Decisões da fase 2

8. **Lista única.** Cada slot passa a ter uma lista combinada:
   - primeiro os itens da Full (camada 1), na ordem de pontuação da Full;
   - depois os itens que só existem na Realistic (camada 2), na ordem de pontuação da Realistic;
   - um item que está nas duas fica na camada 1, com a pontuação da Full.
   - A comparação é por (camada, pontuação): um item da Full sempre fica acima de um que só está na Realistic. O ganho em % só aparece entre itens da mesma camada; entre camadas o veredito sai sem número.
   - A **alternância Full/Realistic é removida** da janela e das configurações, e `ns.db.variant` deixa de existir (migração `dbVersion` 2). Itens da camada 2 ganham a marca `Realistic` na janela e no tooltip.
   - Encantamento recomendado: o da Full, com o da Realistic como reserva.
   - Esta decisão substitui a 4 ("as duas listas, alternáveis").
9. **Etiqueta de fonte** com cores próprias, na **janela principal** (linha do BiS e alternativas) e no **tooltip**. Fica fora do painel do personagem, por escolha do usuário. Classificação feita no scraper, nesta ordem de regras:
   - `quest`: `source_type` começa com "Quest";
   - `crafted`: "Crafted" (também profissões como "Fishing" e "Comprehend Scroll");
   - `pvp`: "Honor Vendor", fonte "PvP" ou nome começando por "Premier";
   - `vendor`: "Vendor", "Reputation" ou "<N> Tarnished Undermine Real";
   - `dungeon`: `source_type` é uma masmorra conhecida (lista fixa no scraper, incluindo as customizadas do Forever: Hall of Thanes, Ruins of Lordaeron, Excavation Site: Wetlands, City of Dalaran, The Drowned City, Krol'dok Stronghold, Alcaz Prison, Blackmaw Hold, Shaper's Terrace) e o item é BoP. Item BoE de masmorra vira `boe`, como no Leveling BiS;
   - `boe`: `bind = "boe"` (inclui "World drop" e rare spawns BoE);
   - `world`: o que sobra com fonte conhecida (zona aberta, rare spawn BoP, world boss);
   - sem fonte: sem etiqueta.
   - Rótulos: `Quest`, `Dungeon`, `Crafted`, `BoE`, `Vendor`, `PvP`, `World`.
10. **Painel do personagem.** Painel encostado à direita da janela de personagem (`CharacterFrame`), que abre e fecha junto com ela. Uma linha por slot:
    - o item equipado, com a posição dele (`BiS`, `#N`, `Not listed`, `Empty`);
    - abaixo, o melhor item da lista quando o equipado não é o melhor (`Best: <item>`).
    - Clicar numa linha abre a janela principal com aquele slot expandido. Pode ser desligado nas configurações.
    - Simplificação em relação ao Leveling BiS: sem reposicionamento automático em volta de outras janelas e painéis de addons. Validar em jogo.

## Ordem de execução da fase 2

```
E6 Lista única ─┬─► E7 Etiquetas de fonte
                └─► E8 Painel do personagem
```

E6 vem primeiro porque muda o ranking que a janela, o tooltip, as setas e o painel usam. E7 e E8 podem ir em paralelo depois.

**Total da fase 2:** 3 épicos, 5 histórias, 11 sub-tarefas.

---

## Épico 6 — Lista única Full + Realistic

**Objetivo:** janela, tooltip e setas usam uma lista só por slot, com os itens da Full na frente dos da Realistic, sem precisar alternar.

### H6.1 — Ranking combinado

1. ✅ `H6.1.1` **[Addon] `Ranking.lua`: lista combinada por camadas**
   - O índice passa a ser por classe e spec (sem variante). Cada entrada guarda `tier` (1 = Full, 2 = só Realistic), `score` (da sua lista), `delta` e `list = "full"|"realistic"`.
   - Ordenação e comparação por (`tier` crescente, `score` decrescente). O `mode` de cada camada segue a regra atual (delta ou posição).
   - `Compare` devolve `gain` só quando item e equipado estão na mesma camada; entre camadas, `gain = nil` e o veredito vale pela camada.
   - Grupos `finger`/`trinket` e as listas por slot (`Ranking.Slot`) usam a mesma combinação.
   - `PlayerContext` deixa de ter `variant`.
   - **Aceite:** testes da sub-tarefa 2.
2. ✅ `H6.1.2` **[Addon] Testes do ranking combinado**
   - `tests/test_ranking.lua`: um item da Full fica acima de um só da Realistic mesmo com delta menor; um item nas duas listas usa a posição da Full; equipado só da Realistic contra um item da Full vira `upgrade` sem `gain`; a camada 2 em lista sem delta usa a posição; anéis unidos com camadas.
   - **Aceite:** `lua5.1 tests/run.lua` verde.

### H6.2 — Remover a alternância e marcar a camada Realistic

1. ✅ `H6.2.1` **[Addon] Janela, tooltip, configurações e setas sem variante**
   - `UIControls.lua`: sai o alternador `Full | Realistic`, e os seletores se reorganizam no espaço.
   - `Options.lua`: sai a opção de lista.
   - `Core.lua`: `DB_VERSION = 2`, apagando `ns.db.variant` de quem já tinha.
   - `Tooltip.lua`: cabeçalho `Endgame BiS | <Spec>`; item da camada 2 mostra `#N of M · Realistic`.
   - `UI.lua`: alternativas da camada 2 mostram `Realistic` (cor apagada); encantamento da Full com a Realistic como reserva.
   - `BagMarks.lua`: sem `SETTINGS_CHANGED` de variante.
   - **Aceite:** não há mais referência a `variant` no addon; a janela mostra a lista combinada.
2. ✅ `H6.2.2` **[Addon] Testes e documentação da lista única**
   - Atualizar `tests/test_ui.lua`, `test_tooltip.lua`, `test_options.lua` e `test_bagmarks.lua`; teste da migração `dbVersion` 1 → 2.
   - README (seção de ranking e funcionalidades) e `docs/validacao.md` (tirar os itens de alternância, incluir os da lista única).
   - **Aceite:** testes verdes; documentação sem menção à alternância.

**Notas de execução (E6):**
- As duas histórias foram juntas num PR só: mudar a assinatura do ranking (sem `variant`) e tirar o alternador na mesma mudança evita deixar a `main` com um alternador que não faz nada.
- API do ranking sem variante: `Ranking.Index(class, spec)`, `Ranking.Group(class, spec, group)`, `Ranking.Slot(class, spec, slot)` e o novo `Ranking.Enchant(class, spec, slot)` (Full, com a Realistic como reserva). As entradas ganharam `tier`, `list` e `mode` próprios; `Compare` devolve também `tier`, `list` e `equippedList`.
- Um slot que só existe na Realistic vira uma lista só de camada 2 (o 1º dela aparece como BiS do slot).
- Migração `dbVersion` 2 apaga `ns.db.variant`. Nas configurações, a opção de lista virou um texto explicando a lista única.
- Janela: as alternativas da camada 2 mostram `#N · delta · Realistic` (coluna da direita mais larga). Tooltip: `#N of M · delta · Realistic`.

## Épico 7 — Etiquetas de fonte

**Objetivo:** na janela e no tooltip, cada item mostra de onde vem (Quest, Dungeon, Crafted, BoE, Vendor, PvP, World), em cores diferentes.

### H7.1 — Classificação no scraper

1. ✅ `H7.1.1` **[Scraper] Guardar `bind` e classificar `kind`**
   - `tools/scraper/scrape.py`: função `classify(item) -> kind` com as regras da decisão 9, a lista fixa `DUNGEONS` e os padrões de vendor e PvP.
   - `ns.Items[id]` ganha `bind` e `kind`. Regenerar `ForeverEndgameBiS/Data/`.
   - **Aceite:** todo item com fonte conhecida tem `kind`; o script mostra a contagem por tipo no final.
2. ✅ `H7.1.2` **[Scraper] Testes da classificação**
   - `tools/scraper/tests/test_scrape.py`: casos de cada regra ("Quest (Horde)", "Crafted", "Honor Vendor", "75 Tarnished Undermine Real", "Blackrock Depths" BoP e BoE, "World drop", "Wetlands (Rare Spawn)" BoP, item sem fonte).
   - `tests/test_data.lua`: `kind` sempre num dos valores válidos.
   - **Aceite:** testes Python e Lua verdes.

**Notas de execução (H7.1):**
- `classify(item)` em `scrape.py` com as regras da decisão 9; `"Zul'Farrak (Rare Spawn)"` e `"Ruins of Lordaeron / Shadowfang Keep"` são reconhecidos pelo nome da masmorra. A lista `DUNGEONS` inclui também `Dungeons` (fonte genérica do site) e as duas grafias de Shaper's Terrace.
- Classificação na extração atual: dungeon 540, quest 354, crafted 240, pvp 168, boe 164, vendor 113, world 19, sem fonte 5. O script mostra essa contagem no final.
- `ns.Items` ganhou `bind` e `kind`.

### H7.2 — Etiquetas na janela e no tooltip

1. ✅ `H7.2.1` **[Addon] `Sources.lua`: rótulos e cores**
   - `ns.Sources.LABEL[kind]`, `ns.Sources.COLOR[kind]` e `ns.Sources.Tag(id)` → texto colorido (ex.: `|cff...Dungeon|r`), ou `""` sem fonte.
   - Cores próprias e distintas por tipo, combinando com o `Theme.lua`.
   - **Aceite:** coberto pelos testes da sub-tarefa 2.
2. ✅ `H7.2.2` **[Addon] Etiqueta na janela e no tooltip**
   - `UI.lua`: a linha do BiS mostra `<Tag> · <fonte>` na segunda linha; as alternativas mostram a etiqueta antes da posição à direita.
   - `Tooltip.lua`: a linha de posição ganha a etiqueta (`#3 of 12 · -2.0% · Dungeon`).
   - Testes em `test_ui.lua` e `test_tooltip.lua`.
   - **Aceite:** item de quest mostra `Quest` na janela e no tooltip; item sem fonte não mostra etiqueta.

**Notas de execução (H7.2):**
- `Sources.lua` com cores próprias por tipo; `ns.Sources.Tag(id)` lê `ns.Items[id].kind`.
- Janela: a 2ª linha do BiS mostra `<Etiqueta> · <fonte>`; nas alternativas a etiqueta vai depois do nome, para não apertar a coluna de posição.
- Tooltip: a etiqueta entra só na linha de posição do item, não nas linhas de outras specs.

## Épico 8 — Painel ao lado da janela de personagem

**Objetivo:** ao abrir a janela de personagem (C), um painel ao lado mostra, slot a slot, a posição do item equipado na lista e o melhor item para buscar.

### H8.1 — Painel do personagem

1. ✅ `H8.1.1` **[Addon] `CharacterPanel.lua`: painel com o equipado e o melhor item**
   - Frame filho de `CharacterFrame`, ancorado em `TOPLEFT` → `TOPRIGHT` da janela, com a altura dela, usando o `Theme`/`Widgets` do addon. Aparece e some com `CharacterFrame` (`HookScript` em `OnShow`/`OnHide`); o botão de fechar esconde até a próxima abertura.
   - Uma linha por slot (`ns.SLOTS`): rótulo, ícone e nome do equipado, posição à direita (`BiS` em dourado, `#N` em amarelo, `Not listed` / `Empty` em vermelho) e, quando o equipado não é o 1º da lista do slot, uma segunda linha `Best: <item>`.
   - Usa a lista combinada de `E6` (`Ranking.Slot` e `Ranking.Compare`) para a spec do personagem.
   - **Aceite:** com a janela de personagem aberta, o painel lista os 17 slots com a posição certa.
2. ✅ `H8.1.2` **[Addon] Interações e atualização**
   - Hover numa linha mostra o tooltip do item equipado (ou do melhor, na 2ª linha). Clique abre a janela principal com o slot expandido e rolado até ele (`ns.UI.FocusSlot(slot)`, novo).
   - Atualiza em `GEAR_CHANGED`, `SPEC_CHANGED`, `ITEM_LOADED` (agrupado) e `SETTINGS_CHANGED`.
   - **Aceite:** trocar um item com o painel aberto atualiza a linha; clicar numa linha abre a janela no slot certo.
3. ✅ `H8.1.3` **[Addon] Opção e testes do painel**
   - `ns.db.characterPanel` (padrão `true`) e a opção "Panel beside the Character window" em `Options.lua`.
   - `tests/test_character_panel.lua` com um `CharacterFrame` falso: abre/fecha junto, conteúdo das linhas, clique chama `FocusSlot`, opção desligada esconde. Atualizar `docs/validacao.md`.
   - **Aceite:** testes verdes.

**Notas de execução (H8.1):**
- `CharacterPanel.lua`: o painel é filho de `CharacterFrame`, ancorado à direita dele, e criado na primeira abertura. A altura das linhas se ajusta à altura da janela de personagem (26 a 32 px).
- A linha `Best:` aparece só quando o 1º da lista do slot é de fato upgrade sobre o equipado (`Ranking.Compare`), o que também resolve anéis e trinkets.
- Shift+clique numa linha linka o item equipado no chat; clique simples chama `ns.UI.FocusSlot(slot)`, que abre a janela na spec do personagem, expande o slot e rola até ele.
- Opção `ns.db.characterPanel` (padrão `true`) com checkbox nas configurações. Sem etiqueta de fonte no painel, conforme decisão 9.

---

# Ajustes da revisão em jogo

## 2026-12-05 — tooltip

Na revisão, um item de masmorra (Verek's Loyal Wraps, que não está em nenhuma lista de Paladin) e o tooltip de comparação "Equipped" não mostravam nada, o que pareceu defeito. Mudanças (branch `feature/tooltip-ajustes-revisao`):
- A linha cinza `Not on the <Spec> list` passa a vir **ligada** (`ns.db.tooltip.showUnlisted = true`), com migração `dbVersion` 3 que a liga para quem já tinha o addon. Quem desligar depois nas configurações continua com ela desligada.
- O bloco também aparece nos **tooltips de comparação** (`ShoppingTooltip1/2`, `ItemRefShoppingTooltip1/2`, e qualquer tooltip cujo nome contenha `ShoppingTooltip<n>`). Isso reverte a escolha registrada nas notas de `H2.2`.


## 2026-12-05 — layout do painel do personagem

Na revisão, a coluna de rótulos do painel aparecia atravessada por ícones grandes de outro frame encostado à direita da janela de personagem, e os rótulos eram cortados ("Shoul"). Mudanças (branch `fix/painel-layout`):
- **Encaixe:** ao abrir (e de novo 0,2 s e 1 s depois), o painel procura frames visíveis encostados em sequência à direita da janela de personagem: filhos dela, até 3 níveis, e filhos de `UIParent`. Ele se posiciona depois do último. Ignora frames escondidos, transparentes, tooltips, os que ficam dentro da janela, longe dela, fora da altura dela ou com mais de 400 px de largura. Isso desfaz a simplificação da decisão 10.
- **Nível:** `SetFrameLevel` 20 acima da janela de personagem, para nada atravessar o painel.
- **Rótulos:** coluna de 62 px e painel de 320 px.
- **Diagnóstico:** `/febis panel` mostra o deslocamento e os nomes dos frames vizinhos encontrados.

## 2026-12-05 — painel sumiu depois do encaixe

Depois do PR #18, o painel deixou de aparecer. Causa provável: ao ler a posição de frames vizinhos, um frame protegido do jogo (forbidden) ou de outro addon dava erro. Como a âncora era removida antes do cálculo, o painel ficava sem posição e invisível. Correção (branch `fix/painel-encaixe-seguro`):
- Cada frame é lido dentro de `pcall`, e frames protegidos (`IsForbidden`) são pulados. Se o cálculo inteiro falhar, o painel fica colado na janela (deslocamento 2) e `/febis panel` mostra o erro.
- O deslocamento é calculado antes de soltar a âncora; o painel é mostrado e preenchido antes do encaixe.
- Deslocamento limitado a 420 e `SetClampedToScreen`, para o painel nunca ir para fora da tela.
