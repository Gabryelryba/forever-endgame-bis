# Forever Endgame BiS

Addon de **WoW Forever** que mostra, dentro do jogo, quais itens de endgame (nível 60) são upgrade para o seu personagem, com base nas BiS lists do [wowtbc.gg](https://wowtbc.gg/warcraftforever/bis-list/).

> Em desenvolvimento. O plano completo (épicos, histórias e sub-tarefas) está em [docs/planejamento.md](docs/planejamento.md).

## Funcionalidades planejadas

- Janela principal com o BiS e as alternativas ranqueadas de cada slot, para a sua spec ou qualquer outra spec de qualquer classe.
- Tooltip em qualquer item mostrando a posição dele na BiS list e se ele está acima ou abaixo do item que você está usando.
- Listas Completa e Realistic do wowtbc.gg, alternáveis.
- Setas de upgrade nas bolsas, botão no minimapa e comando `/febis`.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `ForeverEndgameBiS/` | O addon (copie ou faça link desta pasta em `Interface\AddOns`) |
| `tools/scraper/` | Script Python que extrai as BiS lists do wowtbc.gg e gera `ForeverEndgameBiS/Data/*.lua` |
| `docs/` | Planejamento e documentação |
| `tests/` | Testes em Lua 5.1 com stubs da API do WoW |

## Testes

Na raiz do repositório, com Lua 5.1 instalado:

```sh
lua5.1 tests/run.lua
```

## Créditos

Dados de BiS: [wowtbc.gg](https://wowtbc.gg/warcraftforever/bis-list/). Este projeto não é afiliado ao wowtbc.gg nem ao addon Forever Leveling BiS.
