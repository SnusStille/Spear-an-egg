"""Offline Creator Hub fixtures. No outbound traffic or credentials."""
import json
import re
from copy import deepcopy
from pathlib import Path
from unittest import TestCase, main

import stilledev_shop as shop


class RobloxFixture:
    def __init__(self):
        self.items = {t: [] for t in shop.ENDPOINTS}
        for kind, key, name, price, desc in shop.CATALOG:
            field = shop.ENDPOINTS[kind][2]
            self.items[kind].append({field: shop.VERIFIED_IDS[key], "name": name, "description": desc,
                "universeId": shop.UNIVERSE, "isForSale": key not in shop.NEW_ITEMS,
                "priceInformation": {"defaultPriceInRobux": price}})
        self.owner = shop.OWNER
        self.writes = []

    def __call__(self, method, path, fields=None):
        if path == shop.ROOT:
            return {"user": f"users/{self.owner}", "rootPlace": f"universes/{shop.UNIVERSE}/places/{shop.PLACE}"}
        for kind, (base, rows, id_key) in shop.ENDPOINTS.items():
            if not path.startswith(base):
                continue
            items = self.items[kind]
            if path.startswith(base + "/creator?"):
                if "pageToken=next" in path:
                    return {rows: deepcopy(items[2:])}
                return {rows: deepcopy(items[:2]), "nextPageToken": "next" if len(items)>2 else ""}
            assert method != "POST"
            uid = int(path[len(base)+1:].split("/")[0])
            row = next(item for item in items if item[id_key] == uid)
            if method == "GET":
                return deepcopy(row)
            assert method == "PATCH" and fields["isForSale"] == "true"
            assert fields["price"] == row["priceInformation"]["defaultPriceInRobux"]
            row["isForSale"] = True
            self.writes.append(uid)
            return {}
        raise AssertionError(path)


class ShopTests(TestCase):
    def setUp(self):
        self.api = RobloxFixture()
        self.ids = {}

    def prepare(self):
        return shop.prepare(self.api, self.ids, self.ids.update)

    def test_roundtrip(self):
        cmd = self.prepare()
        self.assertEqual(len(self.ids), 16)
        self.assertEqual(len(re.findall(r"Stille(Pass|Product)_\w+=", cmd)), 16)
        self.assertEqual(cmd, self.prepare())
        self.assertFalse(self.api.writes)
        shop.activate(self.api, self.ids)
        shop.activate(self.api, self.ids)
        self.assertCountEqual(self.api.writes, [shop.VERIFIED_IDS[k] for k in shop.NEW_ITEMS])

    def test_missing_product_never_recreated(self):
        self.api.items["Product"].pop()
        self.assertRaises(ValueError, self.prepare)
        self.assertFalse(self.api.writes)

    def test_paused_original_untouched(self):
        self.prepare()
        self.api.items["Product"][0]["isForSale"] = False
        self.assertRaises(ValueError, shop.activate, self.api, self.ids)
        self.assertFalse(self.api.writes)

    def test_release_ids(self):
        ids = json.loads(Path("releases/TEST-10-SHOP/Stilledev-IDs-10.json").read_text())
        self.assertEqual(shop.VERIFIED_IDS, ids)
        self.assertEqual(len(set(ids.values())), 16)
        self.assertEqual(len(shop.NEW_ITEMS), 7)

    def test_missing_existing_pass_never_created(self):
        self.api.items["Pass"].pop()
        self.assertRaises(ValueError, self.prepare)
        self.assertFalse(self.api.writes)

    def test_wrong_pass_id_stops_before_writing(self):
        self.api.items["Pass"][0]["gamePassId"] += 1
        self.assertRaises(ValueError, self.prepare)
        self.assertFalse(self.api.writes)

    def test_alias_collision(self):
        clone = deepcopy(self.api.items["Pass"][0])
        clone["name"] = "x2 Cash"
        self.api.items["Pass"].append(clone)
        self.assertRaises(ValueError, self.prepare)
        self.assertFalse(self.api.writes)

    def test_wrong_owner(self):
        self.api.owner = 0
        self.assertRaises(ValueError, self.prepare)
        self.assertEqual(self.api.writes, [])

    def test_duplicate(self):
        self.prepare()
        self.api.items["Pass"].append(self.api.items["Pass"][0])
        self.assertRaises(ValueError, self.prepare)

    def test_foreign_product(self):
        self.prepare()
        self.api.items["Product"][0]["universeId"] = 0
        self.assertRaises(ValueError, shop.activate, self.api, self.ids)
        self.assertFalse(self.api.writes)

    def test_altered_price(self):
        self.prepare()
        self.api.items["Pass"][1]["priceInformation"]["defaultPriceInRobux"] = 1
        self.assertRaises(ValueError, shop.activate, self.api, self.ids)
        self.assertFalse(self.api.writes)

    def test_conflicts(self):
        self.prepare()
        self.ids["x2Power"] = self.ids["x2Cash"]
        self.assertRaises(ValueError, shop.studio, self.ids)
        self.assertRaises(ValueError, shop.activate, self.api, self.ids)

    def test_matches_game(self):
        owner = Path("src/shared/OwnerConfig.luau").read_text()
        bindings = Path("src/shared/ShopBindings.luau").read_text()
        self.assertIn(f"OwnerConfig.OWNER_USER_ID = {shop.OWNER}", owner)
        self.assertIn(f"game.GameId == {shop.UNIVERSE}", bindings)
        for kind, key, *_ in shop.CATALOG:
            self.assertIn(f'"{key}"', bindings.split("-- Place attributes")[1])


if __name__ == "__main__":
    main()
