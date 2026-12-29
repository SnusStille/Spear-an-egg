# Spear an Egg! · Stilledev · TEST 10

> **Nyare spelfil** · [TEST 10 PASS](../TEST-10-PASS/README.md) innehåller två verifierade pass. Använd den för x2Cash och x2Power. Skapa inga kopior av dem. Rapporten nedan avser den äldre filen.

**Beslut för Stille** · Testa lokalt nu. Vänta med offentlig lansering och försäljning tills ni har verifierat sparning, rättigheter, prestanda och köp i Roblox.

[Öppna hela spelet i Studio](Spear-an-Egg-Stilledev-TEST-10.rbxl) · [De två nya djuren](TEST-10-Rescue-Pets.png) · [Alla 68 shopposter](Shop.csv) · [224 serverkontroller](Server-tests.txt)

Utgångspunkten är TEST 09 i commit `404d479`, säkrad med Git-taggen `backup/before-test10`. TEST 10 ligger på `stilledev/overhaul-test-10`. Den äldre filen `Spear and Hatch.rbxl` i roten är en återställningskopia. Ingen publicering, kontoändring, datarensning eller aktivering av försäljning har gjorts. Git-taggen innehåller projektet. Roblox lagrar spelardata separat.

## Börja här

1. Öppna **Spear-an-Egg-Stilledev-TEST-10.rbxl** med **File → Open from File**. Låt Rojo vara frånkopplat så en äldre gren inte skriver över de nya skripten.
2. Välj **Play**. Leta efter Shop, Index och Quests till vänster samt Pets och Titles till höger. Spjut köps vid ståndet. Admin ligger vid kugghjulet för behöriga. Prova sökning, placering och försäljning av djur.
3. Vänta till nästa jämna femminutersgräns. Prova både en lyckad räddning och en som går ut på tid. Spelet använder servertid. Ett nytt test kan börja mitt i nedräkningen.
4. Studio använder tillfälliga spelarprofiler och en märkt köpsimulering. Ett nytt Play-test kan börja med tom profil. Verklig sparning och betalning kräver separata tester nedan.

## Vad testerna visar

Grönt betyder godkänt inom angiven testmetod. Gult kräver test på plattformen. Rött blockerar motsvarande lanseringsdel.

| Status | Område | Underlag |
|---|---|---|
| 🟢 | Levererad fil | Rojo 7.8.1 och 7.4.4 gav samma 484 skript med samma sökvägar, typer och aktiveringsläge. Exporten lästes tillbaka. Även 10 ursprungliga skript utanför Rojo finns kvar oförändrade. Totalt 1 618 283 instanser och 2 854 MeshParts. |
| 🟢 | Kodkontroll | Luau-kompilering av källträdet och syntaxkontroll med StyLua. Skriptens innehåll kontrollerat mot exporten. |
| 🟢 | Serverlogik | 224 godkända kontroller och 0 fel med lokala ersättningar för Roblox-tjänster. Bland annat omladdning, serverstängning, avbruten inloggning, låskonflikt, misslyckad skrivning, kvittorepris, behörighet, träning, dagliga belöningar, uppdrag, Hunter Guild och spjutköp. |
| 🟢 | Räddningar | 1 000 schemapositioner gav 600 Standard, 300 Ember och 100 Aurora. Nio vunna rundor med tolv simulerade profiler, elva platser, två belönade spelare per runda, båda bonusdjuren exakt en gång per mottagare. Även timeout, död, avhopp, platsbyte och städning. Testet styr skada och tid. |
| 🟢 | Modeller och gränssnitt | 96 ordinarie djur i 16 världar, 16 jätteäggsprofiler med skal, fyra Rift-modeller, sex ljudmallar samt två nya djur. Silhuett och upplåst porträtt kontrollerade. 22 beräkningar för HUD-höjd och pekläge. |
| 🟢 | Lobby och bas | En guild-prompt, fem topplistor med simulerade 0, 1 och 12 spelare samt 90 återställningar av träningsmaskin inklusive byte av bas. Inventariet testat med 202 djur i en försäljning. |
| 🟢 | Köpkod | Åtta lokala tester av installationsverktyget. Prisändring, avlistning, cache, bortkoppling av lyssnare, okänd produkt, dubbla ID, fel ägare/universum, avbruten dialog och omleverans av kvitto testade med simulerade svar. |
| 🟡 | Roblox Studio och klienter | Studio och Studio MCP gick inte att nå på molndatorn. Riktiga knapptryck, kamera, synliga effekter, ljud, konsolfel, FPS, nätverk, minne och multiplayer på enheter är kvar att verifiera. |
| 🟡 | DataStore och produktion | Ingen åtkomst till produktionsdata. Sparning, serverbyte och lås är testade lokalt. Jämförelse med publicerad version, riktiga fel från Roblox och återställning av produktionsdata är inte verifierade. |
| 🔴 | Försäljning | 0 verifierade live-ID. Åtkomst till Roblox API från miljön stoppades med HTTP 403. Inga varor skapades. Fyra pass och tolv produkter har stöd i koden. Övriga 52 poster är avstängda. |

## Ändringar i spelet

### Menyer, placering och kast

- Högersidans Spears-knapp och dess kopplingar togs bort. Pets och Titles delar storlek och avstånd och centreras tillsammans. Pekskärm, mus och handkontroll får återkoppling vid val. Spjutsystemet finns kvar.
- Shoppen visar tydligare procent, läser aktuella Roblox-priser och hanterar otillgängliga priser. Den obestyrkta märkningen för bästa köp och genvägen för ofärdiga gåvor togs bort. Köpknappar i Settings följer samma prisstatus. Avbruten dialog kan återgå till köp.
- Inventariet visar sällsynthet och låsta djur. Sökning för storlek och mutation, uppdatering av Rift-inkomst och frigöring av 3D-visningar vid stängning har förbättrats. Aviseringar anpassar sig vid rotation. Långsam inloggning ger synlig återkoppling. Reducerad rörelse stöds i de ändrade vyerna.
- Rättat olika stavning av PickUp, utrustning från inventory, Equip Best och Unequip All. Servern väljer utifrån faktisk inkomst och bevarar placeringar vid likvärdiga val. Placerade djur använder samma tidsreferens för landningsanimationen.
- Försäljning kräver rätt bekräftelse och visar faktiskt belopp. Sålda djur rensas ur snabbfält och placering. Låsta djur skyddas. Massförsäljning räknar om referensinkomsten en gång.
- Ogiltiga äggval ska inte förbruka kastet. Avbrutna kast slutförs högst en gång och platsen frigörs även vid respawn eller frånkoppling. Utan startad mätning används grundvärdet.

### Jätteägget och den nya räddningen

I projektet fanns en inaktiv automatisk jätteäggshändelse med 20 minuters intervall. Jag hittade ingen återkommande byggnad som förstördes var femte minut. Därför byggde jag ett tillfälligt valv vid jätteägget. Den permanenta kartan påverkas inte.

- Ägget landar var 300:e sekund. Standard ger 45 sekunder. Ember ger två extra dragningar vid ordinarie urval och Aurora ger tio sekunder extra. Utseendet roterar mellan 16 världar.
- De sista tio sekunderna varnar valvet med ljus, eld, rök och ljud. Vid seger lyfter delarna. Vid timeout rasar valvet och rundan ger ingen belöning. Delarna saknar kollision, så spelare kan inte fastna i en vägg. Spelet skadar inga avatarer vid återställning.
- Servern kontrollerar karaktär, avstånd på högst 46 studs, deltagande, takt och kombinationer. En specialserie kräver tolv godkända träffar. Äggets styrka skalar med deltagare som träffat. Vid seger behövs minst en giltig träff, en levande karaktär och närhet till ägget.
- Belöningen utgår från spelarens högsta upplåsta värld. Grundchanserna är 70 % för bäst av två, 23 % för bäst av fyra, 6,5 % för bäst av tolv och 0,5 % för världens högsta grundinkomst. Minst Gold efter högst tio lyckade räddningar sedan förra Gold eller bättre. Gold är en belöningsnivå. Den separata Golden-mutationen har egna odds.
- Efter tre räddningar får spelaren **Cinder Kite** med 12 i grundinkomst per sekund. Efter åtta kommer **Aurora Fawn** med 24 per sekund. De levereras låsta och får egna rörelser. Upptäcktsregistret förhindrar att en försäljning ger en ny kopia. De ligger utanför de 96 ordinarie indexplatserna för att bevara befintlig progression.

![Cinder Kite och Aurora Fawn, renderade från modellernas geometri utanför Studio](TEST-10-Rescue-Pets.png)

### Ekonomi och säkerhet

- I 200 000 reproducerbara färgslag blev utfallet 191 904 Normal, 5 640 Golden, 1 606 Chrome, 602 Void, 211 Rainbow och 37 Astral. Vid grundtur är chansen för en visuell mutation 4 % per ägg, eller cirka 24,9 % att se minst en bland sju val. Storlek har en egen grundchans på 7 %. 896 serveralternativ kontrollerades. En förenklad progression gav cirka 309 minuter till Celestial. Detta är en beräkning, inte uppmätt speltid.
- Spelarens anslutning har egen låsidentitet. En avbruten inläsning får bara släppa sitt eget lås. Felaktiga underliggande tabeller, misslyckad läsning och okänd senare dataversion blockerar sparning. Samma lagringsnamn och profilschema används. Profil och sessionslås ligger i två separata DataStores. Avbrott mellan två skrivningar är en kvarvarande risk.
- Servern begränsar upprepade anrop per åtgärd, kontrollerar koordinater, kastval, skada, behörigheter och belöningar samt avvisar dubbla djur-ID. Owner är Stille enligt projektets konfiguration. prinsenEmil har Admin. Utvecklare i Studio har utökad behörighet.
- [Scripts.csv](Scripts.csv) inventerar 494 skript. Sökningen gav noll direkta träffar på numerisk require, loadstring, LoadAsset och GetObjects. Statisk sökning kan missa dynamiska anrop. [Remotes.csv](Remotes.csv) redovisar 46 RemoteEvents och 28 RemoteFunctions i filen. ChatAnnounce, OfflineIncomeEvent, CreatureGiftEvent och AdminNotice saknar direkt serverreferens i sökningen. Kontrollera dynamiska kopplingar före borttagning. Alla anropsvägar har inte körts.
- 190 textträffar för bildruteanslutningar och 336 för GetDescendants är granskningspunkter. De visar inte hur många som körs samtidigt. Valvet använder 26 delar normalt och 14 i prestandaläge. Prestandaläge dämpar effekter och begränsar vissa animationer. Jag har behållit befintliga streaminginställningar. Nya ljud-ID eller musik har inte lagts till. Verifiera rättigheterna till befintliga ljud och bilder före lansering.

## Koppla shoppen till Stille

Öppna [Creator Hub för Spear an Egg](https://create.roblox.com/dashboard/creations/experiences/10796398333/overview). Kontrollera under **Creations → Experiences** att ägaren är **Stille6912** med UserId **8955443726**, att Experience ID är **10796398333** och att **Places** visar **93554999187246** som startplats. Dessa ID kommer från projektet och behöver bekräftas i Roblox. Avbryt vid avvikelse. Roblox betalar enligt den faktiska ägaren och sina avgifter. Namnet Stilledev eller en Owner-skylt styr inga utbetalningar.

### Förslag att granska före försäljning

Samtliga sexton nedan saknar verifierat ID i denna fil. [Shop.csv](Shop.csv) anger exakt namn, engelsk beskrivning, prisförslag, status och attribut för varje artikel. Den listar dessutom alla avstängda poster med orsak. Beloppen är förslag i Robux. Spelet hämtar aktuellt pris från Roblox vid aktiv försäljning.

| Typ | Namn | Robux | Serverns leverans |
|---|---|---:|---|
| Pass | x2 Cash | 85 | Dubbel inkomst från placerade djur |
| Pass | x2 Power | 129 | Dubbel träningsstyrka per träff |
| Pass | Auto Train | 199 | Automatik i Settings med träningsmaskin |
| Pass | Quick Hatch | 199 | Hoppa över kläckningsanimationer via Settings |
| Produkt | Cash Pack 1 | 25 | +8 % pengar |
| Produkt | Cash Pack 2 | 55 | +45 % pengar |
| Produkt | Cash Pack 3 | 69 | +95 % pengar |
| Produkt | Cash Pack 4 | 169 | +300 % pengar |
| Produkt | Power Pack 1 | 35 | +160 % styrka |
| Produkt | Power Pack 2 | 85 | +480 % styrka |
| Produkt | Power Pack 3 | 155 | +1 000 % styrka |
| Produkt | Training Potion | 9 | Dubbel träning i 15 minuter |
| Produkt | Hexbound Executioner | 299 | Ett garanterat djur, faktor 2,5 |
| Produkt | Eclipse Leviathan | 599 | Ett garanterat djur, faktor 5 |
| Produkt | Abyssal Sovereign | 999 | Ett garanterat djur, faktor 8,5 |
| Produkt | The Unwritten | 1 499 | Ett garanterat djur, faktor 13 |

Kontant- och styrkepaket beräknas vid leverans med minst 2 500 pengar respektive 25 styrka som bas. Styrkan avrundas nedåt. Rift-djuren skalar med bästa ordinarie grundinkomst utan mutation, med lägst 4 per sekund som bas. Testa särskilt de stora multiplikatorerna mot gratis progression innan ni sätter slutpriser.

Betalda slumpägg, snurr och turbonusar förblir avstängda. Det gäller även ofärdiga förmåner, exempelvis VIP och x2 Speed, och köp som gåva. Skapa bara de 16 godkända artikeltyperna. Roblox måste tillåta försäljningen och samtliga belöningar måste kunna levereras. Återanvänd aldrig tidigare ägares produkt-ID.

I GitHub-repot finns [shopverktyget](../../scripts/stilledev_shop.py) och [Studio-mätningen](../../scripts/studio_sample.luau) under scripts. Båda följer även med i zip-paketet.

### Väg A · Creator Hub utan API-nyckel

1. Packa upp guiden. Öppna Terminal på Mac. Skriv `python3` följt av ett mellanslag, dra in filen `stilledev_shop.py` från mappen scripts och tryck Retur. Verktyget kräver Python 3.9 eller senare. Det använder standardbiblioteket och publicerar aldrig spelet.
2. Välj **LISTA** för att skapa **Stilledev-10.csv** bredvid verktyget. Den är en separat inmatningsfil med 16 rader. Behåll namn, ordning, nycklar och priser. Skydda ID-kolumnen genom att välja textformat i kalkylbladet.
3. I rätt upplevelse, öppna **Monetization → Passes**. Skapa de fyra passen eller använd motsvarande befintliga pass som tillhör spelet. Använd angivna namn och beskrivningar och egna godkända ikoner. Kopiera varje **Game Pass ID** till kolumnen ID. Låt försäljning vara avstängd där det är möjligt.
4. Öppna **Monetization → Developer Products**. Gör samma sak för de tolv produkterna. Kopiera varje **Product ID**. Undvik ikonens asset-ID. Kontrollera säljstatus efter varje artikel och att externt köp är av tills leveransen är testad.
5. Spara som kommaavgränsad UTF-8 CSV utan decimaler eller exponenter i ID. Kör verktyget igen, välj **MANUELL**, kontrollera alla ID och skriv **GRANSKAT**. Det här läget kan inte verifiera ägarskap hos Roblox. Gå till installationen nedan.

### Väg B · Valfri automatisering via Open Cloud

1. Använd endast en dator du litar på. Skapa en kortlivad nyckel under [Creator Hub → Credentials](https://create.roblox.com/dashboard/credentials). Begränsa åtkomst till rätt upplevelse och din IP. Ge läsbehörighet för upplevelsen, `game-pass:read` och `developer-product:read`. Lägg bara till `game-pass:write` och `developer-product:write` om du väljer att skapa eller aktivera artiklar.
2. Kör samma Python-fil och välj **KOLLA**. Klistra enbart in nyckeln i den dolda Terminal-frågan. Dela den aldrig i chatt, Studio eller Git. Verktyget kontrollerar ägare, startplats, katalogsidor, beskrivningar, säljstatus, ID och priser.
3. Kör igen och välj **SKAPA** om listan stämmer. Bekräfta med **10796398333**. Verktyget försöker skapa saknade artiklar med försäljning av och återanvänder matchande poster. Kontrollera separat om befintliga artiklar ligger ute för försäljning. Spara **Stilledev-IDs-10.json** lokalt. Vid timeout eller delvis lyckat försök ska du först kontrollera Creator Hub och köra **KOLLA** igen. Byt till väg A vid behörighetsproblem.
4. Återkalla nyckeln efter användning. Verktyget är testat mot lokala API-svar. Robloxs aktuella behörigheter och de verkliga API-svaren är ännu inte verifierade.

### Installera ID och testa

1. Stoppa Play och öppna den levererade TEST 10-filen. Öppna **Command Bar** via Window eller View. Kör innehållet i den genererade **Stilledev-Koppla-10.luau** en gång. På Mac kopieras detta automatiskt efter lyckad körning. Kommandot innehåller endast kopplingen, ingen nyckel.
2. Kontrollera meddelandet om 16 kopplingar i **Output**. Under **ReplicatedStorage → Attributes** ska fyra numeriska `StillePass_…`, tolv numeriska `StilleProduct_…` och booleska `StilleCheckout` finnas. Kontrollera alla mot [Shop.csv](Shop.csv). Spara med **Save to File As** som en ny lokal kopia. Kontrollera att produkterna fortfarande är avstängda på Roblox.
3. Studio kan enbart simulera köp. I riktiga servrar öppnar koden bara kassan för rätt användarägt universum och aktiverad konfiguration. Servern verifierar pris, säljstatus, produktkatalog eller passägare. Ett pass godkänns efter ägarkontroll. För repetitiva köp sparas PurchaseId och belöning i profilen. Vid sparfel väntar kvittot på nytt försök. Okända produkter godkänns inte.
4. Efter godkänd privat QA och ditt uttryckliga publiceringsbeslut, distribuera den kopplade filen enligt checklistan nedan. Kontrollera att inga äldre servrar hanterar kvitton. Aktivera helst **en vara i taget** i Creator Hub med begränsad publik och kontrollera pris och leverans. Det alternativa kommandot **AKTIVERA** använder den sparade ID-listan och en ny kortlivad nyckel. Bekräftelsen **STARTA FÖRSÄLJNING** försöker öppna samtliga 16. Kontrollera varje artikel även vid fel och återkalla nyckeln.
5. Verifiera med godkänd testare i Roblox-klienten. Verkliga köp kan kosta riktiga Robux. Avbryt ett köp, testa därefter ett pass och en produkt, lämna och anslut igen. Kontrollera förmån, exakt en leverans, beständighet och ägarens transaktioner. Verifiera varje övrig vara innan allmän åtkomst. Om något avviker, stoppa försäljningen i Creator Hub. Sätt `StilleCheckout` till false i nästa godkända version och behåll produkt-ID för sena kvitton.

## Checklista före publicering

- **Separat testmiljö** · Använd en privat testupplevelse med ett annat Universe ID för att testa verklig sparning med nya konton. En ny plats i samma universum delar DataStores. Låt produktionens API-åtkomst för Studio vara av. Den separata upplevelsen spärrar avsiktligt produktionsköp.
- **Test på flera enheter** · Starta Server & Clients med minst två klienter. Prova telefon, surfplatta och dator, inklusive rotation och pekskärm. Kontrollera samtliga menyer, köpavbrott, träning efter återanslutning, äggval efter död, upplåsning, guild, topplistor och adminflikarna. Testa även med en vanlig användare i privat Roblox-klient eftersom Studio ger utvecklaråtkomst.
- **Långtest** · Kör minst sex femminuterscykler. Växla mellan vinst och timeout. Anslut sent, lämna och byt bas. Kontrollera Output samt Developer Console för laddningsfel, nätverk och minne. Öppna och stäng Shop och Pets 30 gånger. Jämför samma vy före och efter.
- **Mätning** · I Play-läge kan du köra hela `scripts/studio_sample.luau` från Command Bar i klienten och därefter på servern. Efter 60 sekunder kopplas mätningen bort. Läs medel-FPS eller Heartbeat-frekvens, 95:e percentilen för intervalltider, antal intervall över 50 ms och minnesprov i Output. Verktyget är syntaxkontrollerat och ligger utanför spelfilen. Studio kan ge andra värden än en fysisk telefon.
- **Creator Hub** · Kontrollera ägare, startplats, kollaboratörer, publik, enheter, ålders- och innehållsformulär, lokalisering, ikoner, miniatyrer, ljud- och modellbehörigheter, tredjepartslicenser samt prissättning. Se till att eventuell community är din. Ange då dess numeriska ID i `ReplicatedStorage.StilleCommunityId` som attribut och namnet i `StilleCommunityName`. Utan giltigt ID förblir medlemsbelöningen avstängd.
- **Återställningspunkt** · Spara en lokal kopia av den aktuella Roblox-versionen och anteckna versionsnumret i Version History. Kontrollera separat hur ni återställer testprofilen. Ett versionsbyte i Studio återställer inte spelardata.
- **När du godkänt lansering** · Välj **File → Publish to Roblox As…** i Studio. Välj befintliga Spear an Egg och den stjärnmärkta startplatsen **93554999187246**. Kontrollera ID innan **Overwrite**. Knappen **Add** skapar en extra plats. Använd aldrig den för en uppdatering av startplatsen. Kontrollera upplevelsen i en ny server, håll publiken begränsad under köptester och följ fel, sparningar och kvitton efter öppning.

## Kvarvarande beslut

Låt försäljning och offentlig lansering vänta på ovanstående verifiering. Prioritera en verklig återanslutning med bibehållna djur och pengar, följt av tvåspelarprov och ett övervakat kvitto. Granska befintlig Crossing Preview och eventuella kvarvarande inaktiva funktioner innan ni marknadsför dem. Färdigställ säker gåvoöverföring innan gåvor visas igen. Justera ekonomin först efter att ni har mätt hur lång tid nya spelare faktiskt behöver för första djuret, första uppgraderingen och nästa värld.
