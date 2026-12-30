# Spear an Egg! · TEST 10 SHOP

[Hämta hela spelet](Spear-an-Egg-Stilledev-TEST-10-SHOP.rbxl) · [Produktlista och förmåner](Shop.csv) · [ID-koppling](Stilledev-IDs-10.json) · [Köptester](Shop-tests.txt)

Den här filen innehåller hela kartan och de 16 kontrollerade kopplingarna. Den ersätter TEST 10 PASS. Använd inga tidigare Mac-installationspaket. Alla produkter är redan skapade. Det behövs ingen nyckel i spelet, ingen Command Bar-kod och ingen Rojo-anslutning för att öppna filen.

## Status i Roblox

Stille6912 äger upplevelsen 10796398333 med startplats 93554999187246. Roblox Open Cloud har bekräftat namn, typ, ID, startplats, ägare, säljstatus och grundpris. Två pass och sju produkter var redan till salu. Två nya pass och fem nya produkter skapades med försäljningen avstängd. De tidigare artiklarna har behållit sina inställningar. Regionala priser kan variera.

| Typ | Artikel | ID | Robux | Vid kontroll |
|---|---|---:|---:|---|
| Game Pass | x2Cash | 2134724932 | 85 | Till salu |
| Game Pass | x2Power | 2134353570 | 129 | Till salu |
| Game Pass | Auto Train | 2134989123 | 199 | Avstängd |
| Game Pass | Quick Hatch | 2135048772 | 199 | Avstängd |
| Developer Product | Cash1 | 3754840537 | 25 | Till salu |
| Developer Product | Cash2 | 3754840882 | 55 | Till salu |
| Developer Product | Cash3 | 3754841011 | 69 | Till salu |
| Developer Product | Cash4 | 3754841183 | 169 | Till salu |
| Developer Product | Power1 | 3754841398 | 35 | Till salu |
| Developer Product | Power2 | 3754841553 | 85 | Till salu |
| Developer Product | Power3 | 3754841657 | 155 | Till salu |
| Developer Product | Training Potion | 3755653978 | 9 | Avstängd |
| Developer Product | Hexbound Executioner | 3755654007 | 299 | Avstängd |
| Developer Product | Eclipse Leviathan | 3755654030 | 599 | Avstängd |
| Developer Product | Abyssal Sovereign | 3755654049 | 999 | Avstängd |
| Developer Product | The Unwritten | 3755654067 | 1499 | Avstängd |

## Från test till försäljning

1. Öppna **Spear-an-Egg-Stilledev-TEST-10-SHOP.rbxl** med **File → Open from File**. Prova **Play → Shop**. I Studio simuleras köp av de 16 artiklarna med tillfällig profil. Kontrollera till exempel ett pengapaket, en dryck och ett exklusivt djur. Prova Auto Train och Quick Hatch via Settings. Auto Train kräver en träningsmaskin.
2. Spara en säkerhetskopia av nuvarande startplats. När du själv godkänt versionen, välj **File → Publish to Roblox As…** och befintliga Spear an Egg med startplats **93554999187246**. Kontrollera ägare och ID innan du skriver över. Behåll begränsad publik medan du verifierar verklig leverans.
3. Säkerställ att äldre servrar har ersatts. Testa ett redan aktivt köp med ett behörigt testkonto i Roblox-klienten. Detta kan kosta riktiga Robux. Verifiera i en ny server att pengarna eller styrkan ökade exakt en gång och att passägande känns igen efter återanslutning.
4. Slå först därefter på de sju raderna märkta Avstängd via [Creator Hub](https://create.roblox.com/dashboard/creations/experiences/10796398333/overview) under **Monetization → Passes** respektive **Developer Products**. Kontrollera varje pris och testa en vara i taget. Riktiga klienter kan visa OFF tills Roblox har bekräftat säljstatus och pris igen. Installera aldrig gamla produkt-ID:n över de här.
5. Vid problem, stäng av berörda artiklar i Creator Hub. Behåll ID-kopplingen så sena kvitton fortfarande kan behandlas. Kontrollera Roblox-transaktionerna. Ta bort tillfälliga Open Cloud-nycklar efter arbetet. För framtida administration räcker behörighet för just denna upplevelse.

## Vad som provats

- Båda Creator Hub-katalogerna och de enskilda artiklarna lästes tillbaka. Spelfilen har kontrollerats med Lune mot samtliga 16 ID:n. Endast det permanenta Auto Train-passet är kopplat. Det gamla förbrukningsköpet för Auto Train saknar aktivt ID.
- Auto Train-knappen i träningsvyn hämtar nu samma pris och använder samma köpfunktion som shoppen. Ett ägt pass kan användas även om det inte längre säljs. Fördröjd kvittosparning ger ett meddelande och samma kvitto ska inte ge dubbel belöning.
- 84 kontroller med release-ID:n och simulerade Roblox-tjänster, 224 kontroller i serverns bredare testsvit och 13 tester av katalogverktyget gick igenom. Sviterna överlappar. Köpsimuleringen omfattar fyra pass, tolv produkter, spärrade priser, avbrott, försök efter sparfel och kvittorepris efter serverbyte.
- De 52 äldre katalogposterna för bland annat betald slump, gåvor och äldre paket har inte aktiverats. De ingår inte i de 16 köp som visas i den aktuella shoppen. Köp med spelets pengar för spjut och uppgraderingar finns kvar.
- Riktiga Robux-köp, bildskärmskontroller på mobil och speltester i Studio återstår. Inga köp har debiterats i testerna. Ingen version har publicerats på Roblox.

## Upprepa kontrollerna

Kör från projektets rot med Luau och Lune installerade.

```sh
python3 scripts/check_server.py
python3 scripts/check_server.py --shop
python3 scripts/check_shop_setup.py
lune run scripts/check_prices.luau
lune run scripts/check_shop.luau
lune run scripts/check_shop_place.luau
```

[Shopverktyget](../../scripts/stilledev_shop.py) känner igen samtliga ID:n och skapar inga nya varor. KOLLA läser katalogen. KOPPLA kan återställa attributen i en lokal kopia. AKTIVERA är ett separat läge för ägaren efter lanseringsbeslutet. Det kräver uttrycklig bekräftelse och får endast öppna de sju nya artiklarna. Verktyget publicerar aldrig upplevelsen.
