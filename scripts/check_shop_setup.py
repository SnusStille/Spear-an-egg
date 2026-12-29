"""Offline Creator Hub fixtures. No outbound traffic or credentials."""
import re
from copy import deepcopy
from pathlib import Path
from unittest import TestCase, main

import stilledev_shop as shop


class RobloxFixture:
    def __init__(self):
        self.items = {t: [] for t in shop.ENDPOINTS}
        for key, cost, desc in [("x2Cash", 85, "x2Cash your money"), ("x2Power", 129, "x2Power")]:
            self.items["Pass"].append({"gamePassId": shop.VERIFIED_PASSES[key], "name": key,
                "description": desc, "isForSale": True, "priceInformation": {"defaultPriceInRobux": cost}})
        self.owner = shop.OWNER
        self.writes = []
        self.interrupt = False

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
            if method == "POST":
                assert fields["isForSale"] == "false"
                row = {id_key: len(items)+1, "name": fields["name"], "description": fields["description"],
                       "isForSale": False, "universeId": shop.UNIVERSE,
                       "priceInformation": {"defaultPriceInRobux": fields["price"]}}
                items.append(row)
                self.writes.append(method)
                if self.interrupt and len(self.writes) == 5:
                    raise TimeoutError()
                return deepcopy(row)
            uid = int(path[len(base)+1:].split("/")[0])
            row = items[uid-1]
            if method == "GET":
                return deepcopy(row)
            assert method == "PATCH" and fields["isForSale"] == "true"
            assert fields["price"] == row["priceInformation"]["defaultPriceInRobux"]
            row["isForSale"] = True
            self.writes.append(method)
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
        self.assertEqual(self.api.writes, ["POST"]*14)
        shop.activate(self.api, self.ids)
        shop.activate(self.api, self.ids)
        self.assertEqual(self.api.writes, ["POST"]*14+["PATCH"]*14)

    def test_lost_response(self):
        self.api.interrupt = True
        self.assertRaises(TimeoutError, self.prepare)
        self.assertEqual(len(self.ids), 6)
        self.prepare()
        self.assertEqual(len(self.api.writes), 14)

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
        self.assertEqual(len(self.api.writes), 14)

    def test_altered_price(self):
        self.prepare()
        self.api.items["Pass"][1]["priceInformation"]["defaultPriceInRobux"] = 1
        self.assertRaises(ValueError, shop.activate, self.api, self.ids)
        self.assertEqual(len(self.api.writes), 14)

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
