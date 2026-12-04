-- Comandos de chat: /febis (e /bis, se nenhum outro addon o usar).
local _, ns = ...

local Commands = {}
ns.Commands = Commands

local handlers = {}

-- Registra um subcomando: /febis <name> [args].
function Commands.Register(name, fn)
    handlers[name] = fn
end

local function PrintHelp()
    ns.Print("commands: /febis [" .. table.concat((function()
        local names = {}
        for name in pairs(handlers) do names[#names + 1] = name end
        table.sort(names)
        return names
    end)(), " | ") .. "]")
end

function Commands.Run(msg)
    local name, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    name = (name or ""):lower()
    if name == "" then name = "toggle" end
    local fn = handlers[name]
    if fn then fn(rest) else PrintHelp() end
end

Commands.Register("help", PrintHelp)

Commands.Register("debug", function()
    local p = ns.Player.Get()
    ns.Printf("class %s (%s) | spec %s | source %s | detected %s via %s | override %s",
        tostring(p.className), tostring(p.class), tostring(p.spec), tostring(p.source),
        tostring(p.detected), tostring(p.method), tostring(ns.char and ns.char.specOverride))
    for _, slot in ipairs(ns.SLOTS) do
        local id = ns.Equipped.Get(slot.key)
        ns.Printf("  %s: %s", slot.label, id and (ns.ItemLink(id) .. " (" .. id .. ")") or "-")
    end
end)

-- Só /febis: /bis é do Forever Leveling BiS, e os dois addons podem conviver.
SLASH_FOREVERENDGAMEBIS1 = "/febis"
SlashCmdList.FOREVERENDGAMEBIS = Commands.Run
