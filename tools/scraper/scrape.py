#!/usr/bin/env python3
"""Extrai as BiS lists de nível 60 (Pre Raid) do wowtbc.gg e gera os arquivos
de dados do addon em ForeverEndgameBiS/Data/.

Uso (na raiz do repositório):
    python3 tools/scraper/scrape.py            # usa o cache local quando existe
    python3 tools/scraper/scrape.py --refresh  # baixa tudo de novo

Só usa a biblioteca padrão do Python (3.10+).
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

BASE_URL = "https://wowtbc.gg/page-data/warcraftforever/bis-list/{slug}/page-data.json"
USER_AGENT = "forever-endgame-bis-scraper"
REQUEST_INTERVAL = 1.0  # segundos entre requisições

ROOT = Path(__file__).resolve().parents[2]
CACHE_DIR = Path(__file__).resolve().parent / ".cache"
DATA_DIR = ROOT / "ForeverEndgameBiS" / "Data"

# Ordem do site (página https://wowtbc.gg/warcraftforever/bis-list/).
# A página índice não traz os links no JSON, então a lista é fixa.
SPECS: list[tuple[str, list[str]]] = [
    ("druid", ["balance", "feral-tank", "feral-dps", "restoration"]),
    ("hunter", ["beast-mastery", "marksmanship", "survival", "survival-melee"]),
    ("mage", ["arcane", "fire", "frost"]),
    ("paladin", ["holy", "protection", "retribution", "shockadin"]),
    ("priest", ["discipline", "holy", "shadow"]),
    ("rogue", ["assassination", "combat", "subtlety"]),
    ("shaman", ["elemental", "enhancement", "restoration"]),
    ("warlock", ["affliction", "demonology", "destruction"]),
    ("warrior", ["arms", "fury", "protection"]),
]

VARIANTS = {"pre-raid": "full", "pre-raid-realistic": "realistic"}

SLOT_KEYS = {
    "head": "head", "neck": "neck", "shoulder": "shoulder", "back": "back",
    "chest": "chest", "wrist": "wrist", "hands": "hands", "waist": "waist",
    "legs": "legs", "feet": "feet", "finger 1": "finger1", "finger 2": "finger2",
    "trinket 1": "trinket1", "trinket 2": "trinket2", "weapon": "weapon",
    "off hand": "offhand", "ranged": "ranged",
}
SLOT_ORDER = list(SLOT_KEYS.values())

SPECIAL_WORDS = {"dps": "DPS"}

QUALITY = {"poor": 0, "common": 1, "uncommon": 2, "rare": 3, "epic": 4, "legendary": 5}

# Masmorras (inclui as customizadas do WoW Forever), para classificar a fonte.
DUNGEONS = {
    "Ragefire Chasm", "Wailing Caverns", "The Deadmines", "Shadowfang Keep", "The Stockade",
    "Blackfathom Deeps", "Gnomeregan", "Razorfen Kraul", "Scarlet Monastery",
    "Scarlet Monastery: Graveyard", "Scarlet Monastery: Library", "Scarlet Monastery: Armory",
    "Scarlet Monastery: Cathedral", "Razorfen Downs", "Uldaman", "Zul'Farrak", "Maraudon",
    "The Temple of Atal'Hakkar", "Blackrock Depths", "Blackrock Spire", "Blackrock Spire: Lower",
    "Blackrock Spire: Upper", "Dire Maul", "Dire Maul: East", "Dire Maul: West", "Dire Maul: North",
    "Scholomance", "Stratholme", "Dungeons",
    # WoW Forever
    "Hall of Thanes", "Ruins of Lordaeron", "Excavation Site: Wetlands", "City of Dalaran",
    "The Drowned City", "Krol'dok Stronghold", "Alcaz Prison", "Blackmaw Hold",
    "Shaper's Terrace", "The Shaper's Terrace",
}
CRAFTED_SOURCES = {"Crafted", "Fishing", "Comprehend Scroll"}
VENDOR_SOURCES = {"Vendor", "Reputation"}
UNDERMINE_REAL = re.compile(r"^\d+ Tarnished Undermine Real$")
KINDS = ("quest", "crafted", "pvp", "vendor", "dungeon", "boe", "world")


def classify(item: dict) -> str | None:
    """Tipo de fonte do item: quest, crafted, pvp, vendor, dungeon, boe, world ou None."""
    source_type = item.get("source_type") or ""
    source = item.get("source") or ""
    bind = item.get("bind")
    if source_type.startswith("Quest"):
        return "quest"
    if source_type in CRAFTED_SOURCES:
        return "crafted"
    if source_type == "Honor Vendor" or source == "PvP" or item.get("name", "").startswith("Premier "):
        return "pvp"
    if source_type in VENDOR_SOURCES or UNDERMINE_REAL.match(source_type):
        return "vendor"
    # "Zul'Farrak (Rare Spawn)" -> "Zul'Farrak"; "Ruins of Lordaeron / Shadowfang Keep" -> as duas.
    places = [part.split(" (")[0].strip() for part in source_type.split(" / ")]
    if any(place in DUNGEONS for place in places):
        # BoE que cai em masmorra conta como BoE (como no Forever Leveling BiS).
        return "boe" if bind == "boe" else "dungeon"
    if bind == "boe":
        return "boe"
    if source_type or source:
        return "world"
    return None


class ScrapeError(Exception):
    """Formato inesperado ou dado inconsistente."""


def spec_slug(cls: str, spec: str) -> str:
    return f"{spec}-{cls}"


def title(key: str) -> str:
    return " ".join(SPECIAL_WORDS.get(part, part.capitalize()) for part in key.split("-"))


# ---------------------------------------------------------------------------
# Download com cache
# ---------------------------------------------------------------------------

def fetch(slug: str, refresh: bool, _last: list[float] = [0.0]) -> dict:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    cached = CACHE_DIR / f"{slug}.json"
    if cached.exists() and not refresh:
        return json.loads(cached.read_text(encoding="utf-8"))

    wait = REQUEST_INTERVAL - (time.monotonic() - _last[0])
    if wait > 0:
        time.sleep(wait)
    url = BASE_URL.format(slug=slug)
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            body = response.read().decode("utf-8")
    except urllib.error.HTTPError as err:
        raise ScrapeError(f"{slug}: HTTP {err.code} em {url}") from err
    finally:
        _last[0] = time.monotonic()
    cached.write_text(body, encoding="utf-8")
    return json.loads(body)


# ---------------------------------------------------------------------------
# Parser
# ---------------------------------------------------------------------------

def parse_spec(page: dict, slug: str) -> dict:
    """Extrai de um page-data.json as listas, encantamentos e itens usados."""
    try:
        context = page["result"]["pageContext"]
        bis = context["bisList"]
        gear_data = context["gearData"]
    except (KeyError, TypeError) as err:
        raise ScrapeError(f"{slug}: formato inesperado, falta {err} em result.pageContext") from err

    items_by_id = {item["id"]: item for item in gear_data}
    enchants_by_id = {e["id"]: e for e in context.get("enchantsData") or []}

    variants: dict[str, dict] = {}
    used_items: dict[int, dict] = {}
    used_enchants: dict[int, dict] = {}

    for site_key, key in VARIANTS.items():
        variant = bis.get(site_key)
        if not variant or "gear" not in variant:
            raise ScrapeError(f"{slug}: variante '{site_key}' ausente")
        slots: dict[str, dict] = {}
        for site_slot, entries in variant["gear"].items():
            if site_slot not in SLOT_KEYS:
                raise ScrapeError(f"{slug}/{site_key}: slot desconhecido '{site_slot}'")
            slot = SLOT_KEYS[site_slot]
            seen: set[int] = set()
            parsed = []
            for entry in entries:
                item_id = entry["id"]
                if item_id in seen:
                    raise ScrapeError(f"{slug}/{site_key}/{site_slot}: item {item_id} duplicado")
                seen.add(item_id)
                if item_id not in items_by_id:
                    raise ScrapeError(f"{slug}: item {item_id} ({entry.get('name')}) sem gearData")
                used_items[item_id] = items_by_id[item_id]
                delta = 0.0 if not entry.get("alternative") else entry.get("delta")
                parsed.append({"id": item_id, "delta": delta})
            if not parsed:
                continue
            # Ordenado por delta quando todas as alternativas têm delta
            # (lista simulada); senão vale a posição na lista do site.
            alternatives = parsed[1:]
            by_delta = all(e["delta"] is not None for e in alternatives)
            if not by_delta:
                for e in parsed:
                    e["delta"] = None
            slots[slot] = {"order": "delta" if by_delta else "position", "items": parsed}

        enchants = {}
        for site_slot, ench in (variant.get("enchants") or {}).items():
            if site_slot not in SLOT_KEYS or not ench:
                continue
            enchants[SLOT_KEYS[site_slot]] = ench["id"]
            used_enchants[ench["id"]] = enchants_by_id.get(ench["id"], {"name": ench.get("name", "")})
        variants[key] = {"slots": slots, "enchants": enchants}

    return {"variants": variants, "items": used_items, "enchants": used_enchants}


def build(pages: dict[tuple[str, str], dict]) -> dict:
    """Junta as specs parseadas num modelo único."""
    lists: dict[str, dict[str, dict]] = {}
    items: dict[int, dict] = {}
    enchants: dict[int, dict] = {}
    for (cls, spec), page in pages.items():
        parsed = parse_spec(page, spec_slug(cls, spec))
        lists.setdefault(cls, {})[spec] = parsed["variants"]
        items.update(parsed["items"])
        enchants.update(parsed["enchants"])
    for cls, specs in SPECS:
        for spec in specs:
            if (cls, spec) in pages and spec not in lists.get(cls, {}):
                raise ScrapeError(f"{cls}/{spec}: sem lista")
    return {"lists": lists, "items": items, "enchants": enchants}


# ---------------------------------------------------------------------------
# Geração de Lua
# ---------------------------------------------------------------------------

def lua_str(value: str) -> str:
    escaped = (value.replace("\\", "\\\\").replace('"', '\\"')
               .replace("\n", "\\n").replace("\r", ""))
    return f'"{escaped}"'


def lua_num(value: float) -> str:
    return str(int(value)) if float(value).is_integer() else repr(float(value))


def header(scraped_at: str) -> str:
    return (f"-- GERADO por tools/scraper/scrape.py em {scraped_at}. Não editar;\n"
            "-- correções manuais vão em Data/Overrides.lua.\n"
            "local _, ns = ...\n\n")


def render_bis_lists(model: dict, scraped_at: str) -> str:
    out = [header(scraped_at)]
    out.append("-- Classes e specs na ordem do site.\nns.SpecList = {\n")
    for cls, specs in SPECS:
        present = [s for s in specs if s in model["lists"].get(cls, {})]
        if not present:
            continue
        spec_items = ", ".join(f"{{key={lua_str(s)}, name={lua_str(title(s))}}}" for s in present)
        out.append(f"    {{class={lua_str(cls.upper())}, specs={{{spec_items}}}}},\n")
    out.append("}\n\n")

    out.append("-- ns.BisLists[CLASSE][spec][variante] = { slots = { [slot] = {order=, items={{id, delta}}} },\n"
               "--   enchants = { [slot] = id } }. order = \"delta\" (lista simulada; delta em % do BiS)\n"
               "--   ou \"position\" (sem delta: vale a posição na lista).\n")
    out.append("ns.BisLists = {\n")
    for cls, specs in SPECS:
        if cls not in model["lists"]:
            continue
        out.append(f"    {cls.upper()} = {{\n")
        for spec in specs:
            variants = model["lists"][cls].get(spec)
            if not variants:
                continue
            out.append(f"        [{lua_str(spec)}] = {{\n")
            for variant in ("full", "realistic"):
                data = variants[variant]
                out.append(f"            {variant} = {{\n                slots = {{\n")
                for slot in SLOT_ORDER:
                    entry = data["slots"].get(slot)
                    if not entry:
                        continue
                    rendered = []
                    for item in entry["items"]:
                        if item["delta"] is None:
                            rendered.append(f"{{id={item['id']}}}")
                        else:
                            rendered.append(f"{{id={item['id']}, delta={lua_num(item['delta'])}}}")
                    out.append(f"                    {slot} = {{order={lua_str(entry['order'])}, "
                               f"items={{{', '.join(rendered)}}}}},\n")
                out.append("                },\n                enchants = {")
                enchant_parts = [f"{slot}={data['enchants'][slot]}" for slot in SLOT_ORDER
                                 if slot in data["enchants"]]
                out.append(", ".join(enchant_parts))
                out.append("},\n            },\n")
            out.append("        },\n")
        out.append("    },\n")
    out.append("}\n")
    return "".join(out)


def render_items(model: dict, scraped_at: str) -> str:
    out = [header(scraped_at)]
    out.append("-- ns.Items[id] = dados do wowtbc.gg, usados enquanto o cliente não carrega o item.\n"
               "-- equip = tipo de slot do item no site; source/sourceType = de onde vem;\n"
               "-- bind = boe/bop; kind = quest|crafted|pvp|vendor|dungeon|boe|world (classify).\n")
    out.append("ns.Items = {\n")
    for item_id in sorted(model["items"]):
        item = model["items"][item_id]
        fields = [f"name={lua_str(item['name'])}",
                  f"quality={QUALITY.get(item.get('rarity', ''), 1)}",
                  f"equip={lua_str(item.get('slot', ''))}"]
        if item.get("type"):
            fields.append(f"type={lua_str(item['type'])}")
        if item.get("ilvl"):
            fields.append(f"ilvl={int(item['ilvl'])}")
        if item.get("icon"):
            fields.append(f"icon={lua_str(item['icon'])}")
        if item.get("source"):
            fields.append(f"source={lua_str(item['source'])}")
        if item.get("source_type"):
            fields.append(f"sourceType={lua_str(item['source_type'])}")
        if item.get("bind"):
            fields.append(f"bind={lua_str(item['bind'])}")
        kind = classify(item)
        if kind:
            fields.append(f"kind={lua_str(kind)}")
        out.append(f"    [{item_id}] = {{{', '.join(fields)}}},\n")
    out.append("}\n")
    return "".join(out)


def render_enchants(model: dict, scraped_at: str) -> str:
    out = [header(scraped_at), "-- ns.Enchants[id] = encantamento recomendado.\nns.Enchants = {\n"]
    for ench_id in sorted(model["enchants"]):
        ench = model["enchants"][ench_id]
        fields = [f"name={lua_str(ench.get('name', ''))}"]
        if ench.get("text"):
            fields.append(f"text={lua_str(ench['text'])}")
        if ench.get("source"):
            fields.append(f"source={lua_str(ench['source'])}")
        out.append(f"    [{ench_id}] = {{{', '.join(fields)}}},\n")
    out.append("}\n")
    return "".join(out)


def render_meta(model: dict, scraped_at: str) -> str:
    spec_count = sum(len(specs) for specs in model["lists"].values())
    return (header(scraped_at) +
            f"ns.Meta = {{scrapedAt={lua_str(scraped_at)}, source=\"wowtbc.gg\", "
            f"url=\"https://wowtbc.gg/warcraftforever/bis-list/\", specs={spec_count}, "
            f"items={len(model['items'])}}}\n")


OVERRIDES_TEMPLATE = """-- Correções manuais aplicadas por cima dos dados gerados (Data/Items.lua).
-- Exemplo: ns.Overrides = { [12345] = { name = "Nome correto" } }
-- Use false para esconder um item: ns.Overrides = { [12345] = false }
local _, ns = ...

ns.Overrides = {
}
"""


def write_outputs(model: dict, out_dir: Path, scraped_at: str) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    files = {
        "BisLists.lua": render_bis_lists(model, scraped_at),
        "Items.lua": render_items(model, scraped_at),
        "Enchants.lua": render_enchants(model, scraped_at),
        "Meta.lua": render_meta(model, scraped_at),
    }
    for name, text in files.items():
        (out_dir / name).write_text(text, encoding="utf-8", newline="\n")
    overrides = out_dir / "Overrides.lua"
    if not overrides.exists():
        overrides.write_text(OVERRIDES_TEMPLATE, encoding="utf-8", newline="\n")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--refresh", action="store_true", help="ignora o cache e baixa de novo")
    parser.add_argument("--out", type=Path, default=DATA_DIR, help="pasta de saída")
    args = parser.parse_args(argv)

    pages = {}
    for cls, specs in SPECS:
        for spec in specs:
            slug = spec_slug(cls, spec)
            print(f"  {slug}", flush=True)
            pages[(cls, spec)] = fetch(slug, args.refresh)

    try:
        model = build(pages)
    except ScrapeError as err:
        print(f"ERRO: {err}", file=sys.stderr)
        return 1
    scraped_at = dt.date.today().isoformat()
    write_outputs(model, args.out, scraped_at)
    print(f"{len(pages)} specs, {len(model['items'])} itens, {len(model['enchants'])} encantamentos "
          f"-> {args.out}")
    counts: dict[str, int] = {}
    for item in model["items"].values():
        kind = classify(item) or "sem fonte"
        counts[kind] = counts.get(kind, 0) + 1
    print("fontes: " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items(), key=lambda kv: -kv[1])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
