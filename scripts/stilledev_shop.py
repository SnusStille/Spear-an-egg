#!/usr/bin/env python3
"""Mac / Python 3.9+. Only the owner runs this. No place publishing or key storage."""
import csv
import getpass
import http.client
import json
from pathlib import Path
import secrets
import subprocess
import sys
import time
from urllib.parse import urlencode

UNIVERSE = 10796398333
PLACE = 93554999187246
# Standalone installer. Check this against OwnerConfig when preparing an export.
OWNER = 8955443726
DIR = Path(__file__).resolve().parent
RECORD = DIR / "Stilledev-IDs-10.json"
ROOT = f"/cloud/v2/universes/{UNIVERSE}"
ENDPOINTS = {
    "Pass": (f"/game-passes/v1/universes/{UNIVERSE}/game-passes", "gamePasses", "gamePassId"),
    "Product": (f"/developer-products/v2/universes/{UNIVERSE}/developer-products", "developerProducts", "productId"),
}
# Public game pass IDs verified by universe, owner and product-info.
# Never POST an existing pass, even if a list page is missing or it was renamed.
VERIFIED_PASSES = {'x2Cash': 2134724932, 'x2Power': 2134353570}
CATALOG = [
    ("Pass", "x2Cash", "x2Cash", 85, "x2Cash your money"),
    ("Pass", "x2Power", "x2Power", 129, "x2Power"),
    ("Pass", "AutoTrain", "Auto Train", 199, "Enable automatic training in Settings. Requires a training machine."),
    ("Pass", "AutoSkip", "Quick Hatch", 199, "Skip hatch animations using Settings."),
]
for index, (cost, percent) in enumerate([(25, 8), (55, 45), (69, 95), (169, 300)], 1):
    CATALOG.append(("Product", f"Cash{index}", f"Cash Pack {index}", cost,
                    f"Adds {percent}% of your cash at delivery. Calculation uses a minimum base of 2500 cash."))
for index, (cost, percent) in enumerate([(35, 160), (85, 480), (155, 1000)], 1):
    CATALOG.append(("Product", f"Power{index}", f"Power Pack {index}", cost,
                    f"Adds {percent}% of your power at delivery, rounded down. Minimum base 25 power."))
CATALOG.append(("Product", "TrainingPotion", "Training Potion", 9, "Double training power for 15 minutes."))
for i, (name, cost, factor) in enumerate([
    ("Hexbound Executioner", 299, "2.5"), ("Eclipse Leviathan", 599, "5"),
    ("Abyssal Sovereign", 999, "8.5"), ("The Unwritten", 1499, "13"),
], 3):
    CATALOG.append(("Product", f"Exclusive_Rift_{i}", name, cost,
                    f"One guaranteed {name}. Earns {factor}x your best regular pet's base income. Minimum base 4/s. Mutations excluded."))


def check(ok, message):
    if not ok:
        raise ValueError(message)


def connect(key):
    def request(method, path, fields=None):
        headers = {"x-api-key": key, "Accept": "application/json"}
        body = None
        if fields is not None:
            boundary = secrets.token_hex(20)
            headers["Content-Type"] = "multipart/form-data; boundary=" + boundary
            parts = [f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'
                     for k, v in fields.items()]
            body = ("".join(parts) + f"--{boundary}--\r\n").encode()
            time.sleep(0.5)
        conn = http.client.HTTPSConnection("apis.roblox.com", timeout=25)
        try:
            conn.request(method, path, body=body, headers=headers)
            response = conn.getresponse()
            raw = response.read()
            check(response.status in (200, 201, 204), f"Roblox HTTP {response.status} vid {method} {path.split('?')[0]}")
            return json.loads(raw) if raw else {}
        finally:
            conn.close()
    return request


def row_id(kind, row):
    field = ENDPOINTS[kind][2]
    uid = int(str(row.get(field, "0")))
    check(0 < uid < 2**53, f"Saknar giltigt {field}")
    if kind == "Product":
        check(str(row.get("universeId")) == str(UNIVERSE), "Fel universum för produkten")
    return uid


def inventory(api):
    info = api("GET", ROOT)
    check(info.get("user") == f"users/{OWNER}" and not info.get("group")
          and info.get("rootPlace") == f"universes/{UNIVERSE}/places/{PLACE}", "Fel ägare eller startplats")
    by_name = {}
    for kind, (base, rows, _) in ENDPOINTS.items():
        seen = set()
        query = {"pageSize": 50}
        while True:
            result = api("GET", base + "/creator?" + urlencode(query))
            check(isinstance(result.get(rows), list), "Okänt katalogformat")
            for row in result[rows]:
                key = (kind, "".join(row["name"].split()).casefold())
                by_name.setdefault(key, []).append(row)
            nxt = result.get("nextPageToken")
            if not nxt:
                break
            check(nxt not in seen, "Roblox upprepade samma sida")
            seen.add(nxt)
            query["pageToken"] = nxt
    return by_name


def inspect(api, previous):
    rows = inventory(api)
    current, inactive = {}, set()
    for kind, key, name, price, desc in CATALOG:
        matches = rows.get((kind, "".join(name.split()).casefold()), [])
        check(len(matches) <= 1, "Dubbla namn i Creator Hub för " + name)
        if not matches:
            check(key not in VERIFIED_PASSES, "Befintligt pass saknas i listan. Ingen kopia skapas för " + name)
            check(key not in previous, "Sparat ID saknas i Roblox-listan för " + name)
            continue
        row = matches[0]
        uid = row_id(kind, row)
        check(row["name"] == name and row.get("description") == desc, "Kontrollera namn/beskrivning för " + name)
        check(uid == previous.get(key, uid), "Ändrat ID för " + name)
        listed = row.get("isForSale")
        check(isinstance(listed, bool), "Okänd säljstatus för " + name)
        cost = (row.get("priceInformation") or {}).get("defaultPriceInRobux")
        check(str(cost) == str(price) or (not listed and cost in (None, 0, "0")), "Avvikande pris för " + name)
        if not listed:
            inactive.add(key)
        current[key] = uid
    validate(current)
    return current, inactive


def validate(ids):
    check(isinstance(ids, dict) and set(ids) <= {row[1] for row in CATALOG}, "Okänd ID-lista")
    for key, expected in VERIFIED_PASSES.items():
        check(ids.get(key, expected) == expected, "Fel ID för befintligt pass " + key)
    for kind in ENDPOINTS:
        values = [ids[k] for t, k, *_ in CATALOG if kind == t and k in ids]
        check(all(type(v) is int and 0 < v < 2**53 for v in values), "Ogiltigt ID")
        check(len(values) == len(set(values)), "Samma ID på flera varor")


def studio(ids):
    validate(ids)
    check(set(ids) == {row[1] for row in CATALOG}, "Ofullständig koppling")
    entries = ", ".join(f"Stille{kind}_{key}={ids[key]}" for kind, key, *_ in CATALOG)
    return f'''do
assert(not game:GetService("RunService"):IsRunning(), "Stop Play first")
assert(game.GameId == 0 or (game.GameId == {UNIVERSE} and game.PlaceId == {PLACE} and game.CreatorType == Enum.CreatorType.User and game.CreatorId == {OWNER}), "Wrong place")
local rs = game:GetService("ReplicatedStorage")
assert(rs.Shared:FindFirstChild("RescueVault") and rs.Shared.ShopBindings.Source:find("STILLEDEV_CATALOG", 1, true), "Open TEST 10")
local ids = {{ {entries} }}
for key,id in pairs(ids) do
    local prev = rs:GetAttribute(key)
    assert(not prev or prev == 0 or prev == id, "Conflicting ID for " .. key)
end
rs:SetAttribute("StilleCheckout", false)
for key,id in pairs(ids) do rs:SetAttribute(key,id) end
rs:SetAttribute("StilleCheckout", true)
print("16 shop links installed. Save a local copy. No publish performed.")
end
'''


def save(ids):
    validate(ids)
    tmp = RECORD.with_suffix(".tmp")
    tmp.write_text(json.dumps(ids, indent=2))
    tmp.replace(RECORD)


def prepare(api, known, record):
    ids, _ = inspect(api, known)
    for kind, key, name, price, desc in CATALOG:
        if key in ids:
            continue
        row = api("POST", ENDPOINTS[kind][0], {
            "name": name, "description": desc, "price": price, "isForSale": "false"})
        ids[key] = row_id(kind, row)
        record(ids)
        check(row.get("isForSale") is False, "Kontrollera säljstatus för " + name)
    verified, _ = inspect(api, ids)
    check(verified == ids, "Katalogen uppdateras fortfarande")
    record(verified)
    return studio(verified)


def activate(api, known):
    ids, inactive = inspect(api, known)
    check(len(ids) == len(CATALOG) and ids == known, "Kör SKAPA och installera ID-kopplingen först")
    for kind, key, name, price, description in CATALOG:
        if key in inactive:
            row = api("GET", ENDPOINTS[kind][0] + f"/{ids[key]}/creator")
            check(row_id(kind, row) == ids[key] and row.get("isForSale") is False
                  and row["name"] == name and row.get("description") == description, "Varan ändrades. Kontrollera " + name)
            api("PATCH", ENDPOINTS[kind][0] + f"/{ids[key]}", {"price": price, "isForSale": "true"})
    final, remaining = inspect(api, known)
    check(final == known and not remaining, "Verifiera säljstatus i Creator Hub")


def write_csv(path):
    with path.open("x", encoding="utf-8-sig", newline="") as file:
        w = csv.writer(file)
        w.writerow(["Type", "Key", "Name", "Robux", "Description", "ID"])
        for row in CATALOG:
            w.writerow([*row, VERIFIED_PASSES.get(row[1], "")])


def main():
    print(f"Stilledev TEST 10   Universe {UNIVERSE}   Start {PLACE}")
    for kind, key, name, price, _ in CATALOG:
        print(f"{kind:8} {name:24} {price:4} Robux")
    print("LISTA skapar en lokal CSV. MANUELL läser din ifyllda CSV utan API.")
    print("KOLLA läser Roblox. SKAPA lägger till saknade artiklar med försäljning av.")
    print("AKTIVERA slår på försäljning för kopplade artiklar. Inget läge publicerar spelet.")
    action = input("Välj läge eller avsluta med Enter > ").strip().upper()
    known = json.loads(RECORD.read_text()) if RECORD.exists() else {}
    validate(known)
    path = DIR / "Stilledev-10.csv"
    if action == "LISTA":
        write_csv(path)
        print(path)
        return
    if action == "MANUELL":
        with path.open(encoding="utf-8-sig", newline="") as file:
            rows = list(csv.DictReader(file))
        check(len(rows) == len(CATALOG), "Fel antal rader")
        ids = {}
        for (kind, key, name, price, _), row in zip(CATALOG, rows):
            check([kind, key, name, str(price)] == [row[x] for x in ("Type","Key","Name","Robux")], "Kontrollera CSV-raderna")
            ids[key] = int(row["ID"].strip())
        check(all(ids.get(k) == v for k,v in known.items()), "Konflikt med tidigare ID")
        print("CSV kan inte verifiera Roblox-ägare eller priser. Kontrollera alla ID manuellt.")
        check(input("Bekräfta med GRANSKAT > ") == "GRANSKAT", "Avbrutet")
        cmd = studio(ids)
        save(ids)
    elif action in ("KOLLA", "SKAPA", "AKTIVERA"):
        check(sys.stdin.isatty(), "Använd Terminal")
        api = connect(getpass.getpass("Tillfällig Open Cloud-nyckel, sparas aldrig > ").strip())
        ids, inactive = inspect(api, known)
        for kind, key, name, price, _ in CATALOG:
            print(name, ids.get(key, "saknas"), "av" if key in inactive else "på" if key in ids else "")
        if action == "KOLLA":
            return
        if action == "AKTIVERA":
            check(input("Är den kopplade versionen testad och publicerad? Skriv STARTA FÖRSÄLJNING > ") == "STARTA FÖRSÄLJNING", "Avbrutet")
            activate(api, known)
            print("Alla 16 artiklar rapporteras till salu. Testa verklig leverans separat.")
            return
        check(input(f"Skapa {len(CATALOG)-len(ids)} artiklar med försäljning av? Bekräfta med {UNIVERSE} > ") == str(UNIVERSE), "Avbrutet")
        cmd = prepare(api, known, save)
    else:
        return
    out = DIR / "Stilledev-Koppla-10.luau"
    out.write_text(cmd, encoding="utf-8")
    print("Öppna TEST 10 i Studio. Stoppa Play och klistra in koden i Command Bar.", out)
    if sys.platform == "darwin":
        subprocess.run(["/usr/bin/pbcopy"], input=cmd.encode(), check=True)
        print("Studio-koden kopierades utan nyckeln.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError, http.client.HTTPException, EOFError, KeyboardInterrupt) as exc:
        print(str(exc) if type(exc) is ValueError else type(exc).__name__)
        sys.exit("Stopp. Kontrollera status i Creator Hub innan ett nytt försök. Inga automatiska omförsök.")
