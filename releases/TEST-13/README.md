# Spear an Egg! · TEST 13

[Öppna hela spelet i Studio](Spear-an-Egg-Stilledev-TEST-13.rbxl) · [TikTok, 12,8 sekunder](../../media/TEST-13/Spear-an-Egg-TikTok-Final.mp4) · [Santa-produkter](Santa-Shop.csv)

Bygget utgår från TEST 12 på grenen `stilledev/overhaul-test-10`. Filen `Spear and Hatch.rbxl` i projektroten är den äldre säkerhetskopian. TEST 13 har inte publicerats på Roblox.

## Testa i Studio på Mac

1. Öppna TEST 13 med **File → Open from File**. Starta med den blå Play-knappen. Studio använder testdata och simulerade köp.
2. Välj **Shop → Featured → Santa Shop**. Kontrollera sex porträtt, namn och odds. Avbryt ett testköp. Köp sedan tre testägg, öppna ett och kontrollera att två är kvar och att djuret är låst i Pets.
3. Prova portalen med en ny profil. Även Owner och Admin ska nekas utan alla 16 världar. Gör klart introduktionen.
4. Vill du snabba upp ett lokalt solotest kan du växla till **Server** under Play och klistra in koden nedan i **Command Bar**. Den använder spelets ordinarie upplåsning. Den körs bara i Studio och värdena försvinner när du stoppar Play.
5. Växla till **Client**, gå fram till portalen, bekräfta och testa första övergången. Utforska skogen. Prova **Return to Lobby** och sedan den kortare andra resan. Prova också att gå tillbaka över ankomstplattan. Kontrollera att himlen i lobbyn återställs. Testa två spelare och låg grafik om möjligt.

```luau
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local player = assert(game.Players:GetPlayers()[1])
local data = require(game.ServerScriptService.Modules.DataService)
assert(data.IsStudio and data.Get(player) and data.Get(player).TutorialStep == 0, "Finish the tutorial first")
local economy = require(game.ReplicatedStorage.Shared.EconomyConfig)
data.AddPower(player, economy.WorldUnlockPower("ShatteredReality"))
```

## Originalkartan

Underlaget är `Void Map2.rbxl` från Stille. Den importerade modellen ligger i `ServerStorage.VoidedForest`. Alla 3 215 byggdelar finns kvar, inklusive 2 894 meshdelar. Skogen flyttas som en enhet när den första behöriga resan startar. Ankomstpunkten ligger bredvid en befintlig platta i Tower Spawns. Skogens Galaxy-himmel och atmosfär visas lokalt under besöket. Den gamla kartan i lobbyn och de 16 världarna ligger kvar.

Kartans delar är förankrade. Inga skript från kartfilen körs. Vatteneffekten vid ankomsten är nyskriven, har färre partiklar på låg grafik och utgår vid reducerad rörelse. Den bifogade Aquatic Aura-modellen har användningsbegränsningar och ingår inte. Pets-Pack var en HTML-sida. Alla sex belöningar hämtas ur spelets befintliga djur.

## Santa Shop

| Djur | Chans per ägg |
| --- | ---: |
| Frostfang Wolf | 39 % |
| Glacier Behemoth | 24 % |
| Cryofang Sabertooth | 18 % |
| Frozen Colossus | 12 % |
| Avalanche Wyvern | 6,5 % |
| Ocean Sovereign (Divine) | 0,5 % |

Varje ägg har samma odds. Dubbletter är möjliga. Luck och mutationer påverkar inte dessa ägg. Inget paket garanterar en Divine. Utfallet för varje ägg sparas tillsammans med kvittot, så en återanslutning inte ska ge en ny dragning. Servern kontrollerar Robloxs regler för betalda slumpföremål och blockerar om besked saknas. Varorna kan inte ges bort via butiken.

De fyra nya Developer Products är skapade under **Stille6912** i universum **10796398333** med startplats **93554999187246**. Priserna är 80, 200, 640 och 2 800 Robux för 1, 3, 10 och 50 ägg. Alla fyra står som **Off Sale**. De 16 tidigare artiklarna är fortsatt till salu. Inga verkliga köp gjordes.

### Innan försäljningen aktiveras

- Kontrollera i Studio att djuren, kartans texturer, himlen och övergångarna fungerar. Granska Output efter nekade assetbehörigheter. Mät särskilt mobilprestanda i skogen med dess 1 044 punktljus.
- Testa balansen innan försäljning. Djuren ger sin ordinarie inkomst i spelet även på en ny profil.
- Kontrollera formuläret för innehållsmognad och frågor om betalda slumpföremål i Creator Dashboard. Publicera den godkända filen över den befintliga startplatsen. Migrera äldre servrar. TEST 12 har inte stöd för dessa nya kvitton eller profilschema 4.
- Aktivera därefter de fyra befintliga produkterna i **Monetization → Developer Products**. ID:n står i [Santa-Shop.csv](Santa-Shop.csv). Skapa inga dubbletter. Kontrollera det visade Roblox-priset och leveransen på en tillåten testprofil innan bred lansering.

## Kontroller och kommande förslag

Lokala tester med Luau och Lune omfattar portalen, två samtidiga besök, nekad åtkomst, förlorad behörighet under färd, återresa, samtliga 1 000 utfall, policyfel, avbrutna testköp, misslyckad sparning, kvittorepris och återanslutning. Den fullständiga filen granskas separat mot källkoden, modellens geometri och 20 produktkopplingar. GUI-testet kör den riktiga menybyggaren med simulerade Roblox-tjänster. Studio, riktiga enheter och riktiga Robux-transaktioner återstår.

Tre idéer för ett senare bygge i skogen

- **Kristalljakten** kan låta olika spelare träffa tre lysande kristaller med spjuten inom tio sekunder. Träffarna laddar ett gemensamt sköldbrott.
- **Skogsväktaren** kan vakna vid militärbasen. Spelarna undviker markerade stötvågor och träffar blottade svagheter med perfekt tajmade kast.
- **Forskarnas dagbok** kan använda kartans sex befintliga loggboksanteckningar som ledtrådar. Den som löser gåtan får en kosmetisk spjutglöd.

Filmen använder den uppladdade Studio-inspelningen från före TEST 13. Den visar spelets djur och världar. Ljudet är en ny instrumentalinspelning av Griegs *I bergakungens sal*, Peer Gynt-svit nr 1, op. 46, sats IV, C. F. Peters, Leipzig 1888.
