# Spear an Egg! · TEST 10 PASS

> **Nyare spelfil** · [TEST 10 SHOP](../TEST-10-SHOP/README.md) innehåller alla 16 kopplingar. Skapa inga fler produkter från instruktionerna i den här äldre rapporten.

[Öppna hela spelet i Roblox Studio](Spear-an-Egg-Stilledev-TEST-10-PASS.rbxl)

Den här kopian av TEST 10 har två verifierade, befintliga Game Passes från Stille6912. Robloxs offentliga katalog visade båda till salu. Priser kan variera per region. Roblox kopplar intäkterna till upplevelsens ägare.

| Pass | Game Pass ID | Grundpris | Effekt |
|---|---|---|---|
| x2Cash | 2134724932 | 85 Robux | Dubbel inkomst från placerade djur |
| x2Power | 2134353570 | 129 Robux | Dubbel träningsstyrka |

Roblox bekräftade Universe ID 10796398333, startplats 93554999187246 och ägaren Stille6912 med UserId 8955443726. Båda passen kontrollerades i [spelets passlista](https://apis.roblox.com/game-passes/v1/universes/10796398333/game-passes?pageSize=50&passView=Full) samt via [x2Cash](https://apis.roblox.com/game-passes/v1/game-passes/2134724932/product-info) och [x2Power](https://apis.roblox.com/game-passes/v1/game-passes/2134353570/product-info).

## Öppna och kontrollera

Öppna filen med File → Open from File i Studio. Under ReplicatedStorage → Attributes finns StillePass_x2Cash, StillePass_x2Power och StilleCheckout. Den lokala filen har kassan aktiverad för dessa två pass när den körs av rätt ägare i rätt upplevelse utanför Studio. Studio använder simulerade köp. Ingen version har publicerats och inga priser eller säljinställningar har ändrats.

En jämförelse av 3 065 datablock visade endast ändrade attribut i ReplicatedStorage. Lune läste in hela filen och bekräftade att fel ägarkonto, fel universum och Studio spärrar kassan. Simulerade kontroller bekräftade avbrutet köp, ägarverifiering efter återanslutning och fördubbling exakt en gång. Verkliga köp och leveranser återstår att kontrollera i Roblox.

## Återstående 14 kopplingar

Auto Train, Quick Hatch och tolv Developer Products saknar verifierade ID. De är spärrade för köp. [Listan i TEST 10](../TEST-10/Shop.csv) anger de föreslagna varorna. Statusen för de två passen ovan ersätter uppgifterna i den äldre guiden.

Använd den uppdaterade versionen av [installationsverktyget](../../scripts/stilledev_shop.py). Den känner igen de befintliga passens exakta namn och ID. LISTA fyller i de två ID-numren. SKAPA kontrollerar båda före registrering och begär att nya artiklar lämnas utanför försäljning. Vid saknat pass, ID-konflikt eller dubbla namn avbryts arbetet. Förvara Open Cloud-nyckeln utanför spel och Git. Se [guiden](../TEST-10/README.md) för de övriga stegen. Skapa inga kopior av x2Cash eller x2Power.
