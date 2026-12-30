# Spear an Egg! · TEST 12

[Öppna hela spelfilen](Spear-an-Egg-Stilledev-TEST-12.rbxl) · [16 artiklar, ID och priser](Shop-live.csv) · [Lokala köptester](Shop-live-tests.txt) · [Lokala portaltester](Portal-tests.txt)

Bygger vidare på TEST 11 i `7d7d5cd`. Säkerhetskopian finns under `backup/before-test12`. Originalet i projektroten är äldre. Stille har bekräftat att TEST 12 är publicerad på Roblox.

## Testa i Studio

1. Öppna TEST 12 med **File → Open from File** utan en äldre Rojo-synk. Välj **Play**.
2. Jämför Shop med Index och Quests. Alla tre använder samma mörka, genomskinliga bakgrund och ram. Shop har kvar den röda korgen och öppnar samma butik.
3. Öppna **Admin** längst upp till höger. Vid platsbrist går knappen ned en rad på höger sida. Vanliga spelare ska sakna knappen i Roblox. Studio behandlar lokala testare som personal.
4. Välj **Realm II → Try the trip (only me)**. Du ska komma direkt till ön utan att få några världar upplåsta. Gå fram till ringen eller välj **Return to Lobby**. Testa också att gå in genom den lila portalen från lobbyn och välj **Enter**.
5. Prova **Pause Entry**. Vanliga besökare ska fortfarande kunna lämna ön. **Reopen Entry** öppnar ingången i den aktuella servern. Admin kan använda sin privata testknapp även under paus.
6. Prova ett köp och ett avbrutet köp i Studio. Kontrollera även att Auto Train med träningsmaskin och Quick Hatch kan aktiveras i Settings. Studio simulerar betalningar, även när en artikel är avstängd på Roblox.

## Vad portalen leder till

Roblox listade bara startplatsen 93554999187246 i upplevelsen 10796398333. Den gamla servern nekade varje resa och den gamla konfigurationen pekade på andra upplevelser. Den nya portalen använder en kopia av spelets egen Shattered Reality-modell som en besökbar förhandsvisning i samma server. En fullständig andra värld med egen progression ingår inte. Spelaren kan lämna via ringen eller knappen och återförs även vid fall. Inga sparade framsteg eller belöningar delas ut för besök.

För vanliga spelare krävs avslutad introduktion och alla 16 världar. Servern kontrollerar avstånd, karaktär, behörighet och öppet läge vid både start och ankomst. En biljett gäller för en spelare och karaktär, kan användas en gång och upphör efter 45 sekunder. Den gamla panelens inaktiva globala lanseringsknappar har ersatts med reglage för den aktuella servern.

## Shop efter publicering

Den 30 december 2026 kl. 10.10 UTC bekräftade Roblox Open Cloud att **alla 4 pass och 12 Developer Products är till salu** i upplevelse 10796398333. Efter att Stille bekräftat publiceringen av TEST 12 aktiverades Auto Train, Quick Hatch, Training Potion och de fyra exklusiva Rift-djuren. ID:n och grundpriser är oförändrade. Äldre erbjudanden utanför katalogen är fortsatt avstängda.

- [Aktuell kontroll](Shop-live.csv) omfattar namn, ID, grundpris och säljstatus för varje artikel. [Tidigare kontroll](Shop.csv) visar läget före aktivering.
- Den befintliga filen för TEST 12 innehåller alla 16 kopplingar. Aktiveringen kräver ingen ny publicering.
- [86 lokala kontroller](Shop-live-tests.txt) med alla 16 till salu godkändes. De omfattar bland annat simulerade kvitton, avbrutna passköp, nekad lagring och återanslutning. Kör `python3 -B scripts/check_server.py --shop-live` för att upprepa dem utan kontakt med Roblox.
- Ett riktigt köp och leverans efter återanslutning återstår att bekräfta i Roblox. Ett köp kan kosta riktiga Robux. Vid ett planerat test av Training Potion, jämför återstående tid före och efter köp samt efter återanslutning. Ett kvitto ska ge 15 minuters effekt en gång. Köp inte en gång till om ett kvitto dröjer.

## Verifiering

- 🟢 Två Rojo-byggen matchade. Exporten behöll alla 494 skript, inklusive 484 synkade via Rojo. Tio skript ändrades. Kartans sparade geometri, köp-ID:n och spelarprofiler är oförändrade.
- 🟢 32 lokala portaltester med simulerade Roblox-tjänster. Knappplaceringen kontrollerades med 78 olika kombinationer av bredd och höjd för den övre raden samt 22 storleksfall för sidoknapparna.
- 🟢 224 lokala serverkontroller, 93 butikskontroller med simulerade köp och 13 katalogtester. Sviterna överlappar. Dessa utfördes före aktiveringen.
- 🟡 Bild, rörelse, kollision, streaming och ljud behöver kontrolleras i Studio. Verklig leverans och återanslutning med riktiga köp behöver provas i Roblox.
