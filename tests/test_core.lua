local stubs = require("wow_stubs")

local CORE = "ForeverEndgameBiS/Core.lua"

local function Load(opts)
    local state = stubs.Install(opts)
    local ns = stubs.LoadAddonFile(CORE, {})
    return ns, state
end

local function Equal(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: esperado %s, veio %s", label or "valor",
            tostring(expected), tostring(actual)), 2)
    end
end

local T = {}

T["lê a versão do .toc e expõe o namespace global"] = function()
    local ns = Load()
    Equal(ns.version, "0.1.0", "version")
    Equal(_G.ForeverEndgameBiS, ns, "global")
end

T["registra os eventos de ciclo de vida"] = function()
    local _, state = Load()
    Equal(state.registered.ADDON_LOADED, true, "ADDON_LOADED")
    Equal(state.registered.PLAYER_LOGIN, true, "PLAYER_LOGIN")
    Equal(state.registered.GET_ITEM_INFO_RECEIVED, true, "GET_ITEM_INFO_RECEIVED")
end

T["ADDON_LOADED cria as SavedVariables com os padrões"] = function()
    local ns, state = Load()
    local loaded = false
    ns.On("LOADED", function() loaded = true end)
    stubs.FireEvent(state, "ADDON_LOADED", "OutroAddon")
    Equal(ns.db, nil, "ignora outro addon")
    stubs.FireEvent(state, "ADDON_LOADED", "ForeverEndgameBiS")
    Equal(loaded, true, "LOADED disparado")
    Equal(ForeverEndgameBiSDB.variant, nil, "sem variante (lista única)")
    Equal(ForeverEndgameBiSDB.dbVersion, 3, "dbVersion")
    Equal(ForeverEndgameBiSDB.tooltip.showUnlisted, true, "linha fora da lista ligada por padrão")
    Equal(ForeverEndgameBiSDB.tooltip.showOtherSpecs, false, "tooltip padrão")
    Equal(ForeverEndgameBiSChar.specOverride, false, "specOverride padrão")
    Equal(ns.db, ForeverEndgameBiSDB, "ns.db")
    Equal(state.registered.ADDON_LOADED, nil, "desregistra ADDON_LOADED")
end

T["padrões não sobrescrevem o que já foi salvo"] = function()
    local ns, state = Load({
        db = { dbVersion = 3, bagMarks = false, minimap = { hide = true } },
        char = { specOverride = "feral-tank" },
    })
    stubs.FireEvent(state, "ADDON_LOADED", "ForeverEndgameBiS")
    Equal(ns.db.bagMarks, false, "bagMarks salvo")
    Equal(ns.db.minimap.hide, true, "minimap.hide salvo")
    Equal(ns.db.minimap.angle, 215, "minimap.angle preenchido")
    Equal(ns.char.specOverride, "feral-tank", "override salvo")
end

T["migração v1 -> v2 apaga a variante salva"] = function()
    local ns, state = Load({ db = { dbVersion = 1, variant = "realistic", bagMarks = false } })
    stubs.FireEvent(state, "ADDON_LOADED", "ForeverEndgameBiS")
    Equal(ns.db.variant, nil, "variante removida")
    Equal(ns.db.dbVersion, 3, "versão atualizada")
    Equal(ns.db.bagMarks, false, "resto mantido")
end

T["migração v2 -> v3 liga a linha fora da lista"] = function()
    local ns, state = Load({ db = { dbVersion = 2, tooltip = { showUnlisted = false, showOtherSpecs = true } } })
    stubs.FireEvent(state, "ADDON_LOADED", "ForeverEndgameBiS")
    Equal(ns.db.tooltip.showUnlisted, true, "ligada")
    Equal(ns.db.tooltip.showOtherSpecs, true, "resto mantido")
    Equal(ns.db.dbVersion, 3, "versão")
end

T["v3 respeita a linha fora da lista desligada pelo jogador"] = function()
    local ns, state = Load({ db = { dbVersion = 3, tooltip = { showUnlisted = false } } })
    stubs.FireEvent(state, "ADDON_LOADED", "ForeverEndgameBiS")
    Equal(ns.db.tooltip.showUnlisted, false, "mantida desligada")
end

T["os padrões são copiados, não compartilhados"] = function()
    local ns, state = Load()
    stubs.FireEvent(state, "ADDON_LOADED", "ForeverEndgameBiS")
    ns.db.minimap.angle = 10
    Equal(ns.ACCOUNT_DEFAULTS.minimap.angle, 215, "padrão intacto")
end

T["PLAYER_LOGIN imprime a versão e dispara READY"] = function()
    local ns, state = Load()
    local ready = false
    ns.On("READY", function() ready = true end)
    stubs.FireEvent(state, "PLAYER_LOGIN")
    Equal(ready, true, "READY")
    Equal(#state.chat, 1, "uma mensagem")
    assert(state.chat[1]:find("v0.1.0 loaded", 1, true), "mensagem: " .. state.chat[1])
end

T["Fire entrega argumentos e isola erros de handlers"] = function()
    local ns, state = Load()
    local got
    ns.On("X", function() error("quebrou") end)
    ns.On("X", function(a, b) got = a .. b end)
    ns.Fire("X", "a", "b")
    Equal(got, "ab", "segundo handler rodou")
    Equal(#state.errors, 1, "erro reportado")
end

T["Off remove o handler"] = function()
    local ns = Load()
    local count = 0
    local function fn() count = count + 1 end
    ns.On("Y", fn)
    ns.Fire("Y")
    ns.Off("Y", fn)
    ns.Fire("Y")
    Equal(count, 1, "chamadas")
end

T["RegisterEvent devolve false para evento desconhecido"] = function()
    local ns = Load({ unknownEvents = { NAO_EXISTE = true } })
    Equal(ns.RegisterEvent("NAO_EXISTE", function() end), false, "desconhecido")
    Equal(ns.RegisterEvent("BAG_UPDATE", function() end), true, "conhecido")
end

T["GET_ITEM_INFO_RECEIVED vira ITEM_LOADED"] = function()
    local ns, state = Load()
    local loaded
    ns.On("ITEM_LOADED", function(id) loaded = id end)
    stubs.FireEvent(state, "GET_ITEM_INFO_RECEIVED", 12640, true)
    Equal(loaded, 12640, "id")
end

T["ItemIdFromLink extrai o id"] = function()
    local ns = Load()
    Equal(ns.ItemIdFromLink("|cffa335ee|Hitem:12640::::::::60:::::|h[Lionheart Helm]|h|r"), 12640, "link")
    Equal(ns.ItemIdFromLink(15411), 15411, "número")
    Equal(ns.ItemIdFromLink(nil), nil, "nil")
end

T["ItemLink usa a API quando o item está carregado"] = function()
    local ns = Load({ items = { [12640] = { name = "Lionheart Helm", link = "LINK", quality = 4 } } })
    Equal(ns.ItemLink(12640), "LINK", "link da API")
end

T["ItemLink monta fallback e pede o item uma vez só"] = function()
    local ns, state = Load()
    ns.Items = { [284086] = { name = "Scarlet Executioner's Guise", quality = 3 } }
    local link = ns.ItemLink(284086)
    Equal(link, "|cff0070dd|Hitem:284086::::::::::::|h[Scarlet Executioner's Guise]|h|r", "fallback")
    ns.ItemLink(284086)
    Equal(#state.requested, 1, "pedido único")
end

T["ItemIcon cai no ponto de interrogação"] = function()
    local ns = Load()
    Equal(ns.ItemIcon(1), 134400, "ícone padrão")
end

T["ItemIcon usa o ícone dos dados do site"] = function()
    local ns = Load()
    ns.Items = { [12640] = { name = "Lionheart Helm", icon = "inv_helmet_36" } }
    Equal(ns.ItemIcon(12640), "Interface\\Icons\\inv_helmet_36", "ícone dos dados")
end

T["ApplyOverrides mescla, adiciona e remove itens"] = function()
    local ns = Load()
    ns.Items = { [1] = { name = "Errado", quality = 3 }, [2] = { name = "Some" } }
    ns.Overrides = { [1] = { name = "Certo" }, [2] = false, [3] = { name = "Novo" } }
    ns.ApplyOverrides()
    Equal(ns.Items[1].name, "Certo", "mesclado")
    Equal(ns.Items[1].quality, 3, "campo mantido")
    Equal(ns.Items[2], nil, "removido")
    Equal(ns.Items[3].name, "Novo", "adicionado")
end

return T
