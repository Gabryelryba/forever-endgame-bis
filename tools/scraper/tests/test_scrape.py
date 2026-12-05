"""Testes do scraper. Rodar na raiz do repositório:
    python3 -m unittest discover -s tools/scraper/tests -v
"""
import copy
import json
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

import scrape  # noqa: E402

FIXTURE = json.loads((HERE / "fixture_fury_warrior.json").read_text(encoding="utf-8"))


def page():
    return copy.deepcopy(FIXTURE)


class ParseSpecTests(unittest.TestCase):
    def test_bis_primeiro_com_delta_zero(self):
        parsed = scrape.parse_spec(page(), "fury-warrior")
        head = parsed["variants"]["full"]["slots"]["head"]
        self.assertEqual(head["order"], "delta")
        self.assertEqual(head["items"][0], {"id": 12640, "delta": 0.0})
        self.assertEqual(head["items"][1], {"id": 20521, "delta": -1.5})

    def test_normaliza_slots(self):
        slots = scrape.parse_spec(page(), "fury-warrior")["variants"]["full"]["slots"]
        self.assertEqual(set(slots), {"head", "finger1", "finger2", "weapon"})

    def test_duas_variantes_e_encantamentos(self):
        variants = scrape.parse_spec(page(), "fury-warrior")["variants"]
        self.assertEqual(set(variants), {"full", "realistic"})
        self.assertEqual(variants["full"]["enchants"]["head"], 22840)

    def test_lista_sem_delta_vira_posicao(self):
        data = page()
        for entry in data["result"]["pageContext"]["bisList"]["pre-raid"]["gear"]["head"]:
            entry.pop("delta", None)
        head = scrape.parse_spec(data, "x")["variants"]["full"]["slots"]["head"]
        self.assertEqual(head["order"], "position")
        self.assertTrue(all(e["delta"] is None for e in head["items"]))

    def test_coleta_so_itens_usados(self):
        parsed = scrape.parse_spec(page(), "fury-warrior")
        self.assertIn(12640, parsed["items"])
        self.assertEqual(parsed["items"][12640]["name"], "Lionheart Helm")

    def test_formato_alterado_gera_erro_claro(self):
        data = page()
        del data["result"]["pageContext"]["bisList"]
        with self.assertRaisesRegex(scrape.ScrapeError, "formato inesperado"):
            scrape.parse_spec(data, "fury-warrior")

    def test_slot_desconhecido(self):
        data = page()
        gear = data["result"]["pageContext"]["bisList"]["pre-raid"]["gear"]
        gear["tabard"] = gear["head"]
        with self.assertRaisesRegex(scrape.ScrapeError, "slot desconhecido"):
            scrape.parse_spec(data, "fury-warrior")

    def test_item_duplicado(self):
        data = page()
        head = data["result"]["pageContext"]["bisList"]["pre-raid"]["gear"]["head"]
        head.append(dict(head[1]))
        with self.assertRaisesRegex(scrape.ScrapeError, "duplicado"):
            scrape.parse_spec(data, "fury-warrior")

    def test_item_sem_gear_data(self):
        data = page()
        data["result"]["pageContext"]["gearData"] = [
            g for g in data["result"]["pageContext"]["gearData"] if g["id"] != 12640]
        with self.assertRaisesRegex(scrape.ScrapeError, "sem gearData"):
            scrape.parse_spec(data, "fury-warrior")


class RenderTests(unittest.TestCase):
    def setUp(self):
        self.model = scrape.build({("warrior", "fury"): page()})

    def test_lua_str_escapa(self):
        self.assertEqual(scrape.lua_str('Scarlet "Executioner\'s" \\ Guise'),
                         '"Scarlet \\"Executioner\'s\\" \\\\ Guise"')

    def test_title(self):
        self.assertEqual(scrape.title("feral-dps"), "Feral DPS")
        self.assertEqual(scrape.title("beast-mastery"), "Beast Mastery")

    def test_bis_lists_lua(self):
        text = scrape.render_bis_lists(self.model, "2026-12-04")
        self.assertIn('WARRIOR = {', text)
        self.assertIn('head = {order="delta", items={{id=12640, delta=0}, {id=20521, delta=-1.5}', text)
        self.assertIn('{class="WARRIOR", specs={{key="fury", name="Fury"}}}', text)

    def test_items_lua_com_apostrofo(self):
        text = scrape.render_items(self.model, "2026-12-04")
        self.assertIn('name="Scarlet Executioner\'s Guise"', text)
        self.assertIn('[12640] = {name="Lionheart Helm", quality=4, equip="head"', text)

    def test_write_outputs_preserva_overrides(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp)
            (out / "Overrides.lua").write_text("-- meu ajuste\n", encoding="utf-8")
            scrape.write_outputs(self.model, out, "2026-12-04")
            self.assertEqual((out / "Overrides.lua").read_text(encoding="utf-8"), "-- meu ajuste\n")
            for name in ("BisLists.lua", "Items.lua", "Enchants.lua", "Meta.lua"):
                self.assertTrue((out / name).exists(), name)


class ClassifyTests(unittest.TestCase):
    def kind(self, **item):
        item.setdefault("name", "Item")
        return scrape.classify(item)

    def test_quest(self):
        self.assertEqual(self.kind(source_type="Quest (Horde)", bind="bop"), "quest")

    def test_crafted(self):
        self.assertEqual(self.kind(source_type="Crafted", bind="boe"), "crafted")
        self.assertEqual(self.kind(source_type="Fishing"), "crafted")

    def test_pvp(self):
        self.assertEqual(self.kind(source="PvP", source_type="Honor Vendor"), "pvp")
        self.assertEqual(self.kind(name="Premier Warlord's Helm", source_type=""), "pvp")

    def test_vendor(self):
        self.assertEqual(self.kind(source_type="Reputation"), "vendor")
        self.assertEqual(self.kind(source_type="75 Tarnished Undermine Real"), "vendor")

    def test_dungeon_bop_e_boe(self):
        self.assertEqual(self.kind(source_type="Blackrock Depths", bind="bop"), "dungeon")
        self.assertEqual(self.kind(source_type="Blackrock Depths", bind="boe"), "boe")
        self.assertEqual(self.kind(source_type="Zul'Farrak (Rare Spawn)", bind="bop"), "dungeon")
        self.assertEqual(self.kind(source_type="Ruins of Lordaeron / Shadowfang Keep", bind="bop"), "dungeon")
        self.assertEqual(self.kind(source_type="Blackmaw Hold", bind="bop"), "dungeon")

    def test_boe_e_world(self):
        self.assertEqual(self.kind(source="World drop", bind="boe"), "boe")
        self.assertEqual(self.kind(source_type="Wetlands (Rare Spawn)", bind="boe"), "boe")
        self.assertEqual(self.kind(source_type="Wetlands (Rare Spawn)", bind="bop"), "world")

    def test_sem_fonte(self):
        self.assertIsNone(self.kind(bind="bop"))

    def test_items_lua_tem_kind_e_bind(self):
        model = scrape.build({("warrior", "fury"): page()})
        text = scrape.render_items(model, "2026-12-05")
        self.assertIn('bind="boe", kind="crafted"', text)  # Lionheart Helm


if __name__ == "__main__":
    unittest.main()
