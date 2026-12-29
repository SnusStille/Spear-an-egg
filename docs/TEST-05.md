# Spear an Egg! · TEST 05

## Börja här

1. Öppna ditt nuvarande spel i Studio. Spara en säkerhetskopia på datorn. Kontrollera om du har gjort egna ändringar i exempelvis kartan sedan förra filen. För då först över dem till en testkopia.
2. Öppna **Spear-an-Egg-Stilledev-TEST-05.rbxl** från leveransen. Filen innehåller hela kartan och de nya skripten. Den äldre **Spear and Hatch.rbxl** i GitHub är en återställningskopia. Du behöver varken Rojo eller Supabase för att öppna TEST 05.
3. Starta Play. Testa ett köp med både Cancel och Buy i Studio. Studio använder simulerade köp och sparar inga riktiga spelarprofiler. Kontrollera att x2 Cash påverkar djurinkomsten och att x2 Power påverkar träning. Prova även ett Cash- och ett Power-paket. Stoppa Play.
4. Spela med kontot **Stille6912** för att kontrollera den guldfärgade Owner-taggen. Lokala testspelare med påhittade ID:n får ingen Owner-tagg. Studio tillåter admin för redigerare. Kontrollera därför spelarens behörigheter även i en privat Roblox-session med ett annat konto.

## Koppla butiken till Stille

Öppna [Creator Dashboard](https://create.roblox.com/dashboard/creations/experiences/10796398333/overview). Kontrollera att **Stille6912** är personlig ägare och att rätt upplevelse har ID **10796398333**. Kontrollera under **Places** att startplatsen med stjärna är **93554999187246**. Vid andra ID:n behöver kopplingen ses över först.

Under **Monetization → Passes → Create a Pass** anger du bild, namn och beskrivning. Välj passet, öppna **Sales**, aktivera **Item for Sale**, ange pris och spara när du vill sälja. Under **Monetization → Developer Products → Create a Developer Product** anger du namn, pris och beskrivning per produkt. Använd ⋯ eller produktens sida för att kopiera rätt **Pass ID** respektive **Product ID**. Håll externa produktköp avstängda.

Du kan börja med de två passen. Resten är valfria. Följande priser är grundpriser som redan finns i spelet. Det slutliga priset visas av Roblox.

| Typ | Nyckel i verktyget | Robux | Belöning |
|---|---|---:|---|
| Pass | x2Cash | 85 | Dubbel inkomst från placerade djur |
| Pass | x2Power | 129 | Dubbel Power från träningen |
| Produkt | Cash1 | 25 | +8 % Cash |
| Produkt | Cash2 | 55 | +45 % Cash |
| Produkt | Cash3 | 69 | +95 % Cash |
| Produkt | Cash4 | 169 | +300 % Cash |
| Produkt | Power1 | 35 | +160 % Power |
| Produkt | Power2 | 85 | +480 % Power |
| Produkt | Power3 | 155 | +1 000 % Power |

Beloppen beräknas på saldot när servern behandlar kvittot, med minst 2 500 Cash respektive 25 Power som beräkningsgrund. Power avrundas nedåt. Skriv gärna detta i produktbeskrivningen. Sälj enbart de varor som finns i tabellen. Bland annat gåvor, VIP, slumpmässiga köp och övriga äldre varor är spärrade.

Roblox sköter betalningen. Personligt ägda pass och produkter i din egen upplevelse ger intäkter till ditt Roblox-konto efter Roblox avgifter och eventuell väntetid. Kontrollera [My Transactions](https://www.roblox.com/transactions) och försäljningsstatistiken i Dashboard. Det här är ingen direktutbetalning i kronor. Du behöver inga API-nycklar.

## Skapa communityn

1. Gå till [Roblox Communities](https://www.roblox.com/communities) med Stille6912. Välj **Create Community**, fyll i exempelvis **Stilledev**, beskrivning och ikon. Kontrollera avgiften som Roblox visar innan du godkänner.
2. Välj öppet medlemskap om alla ska kunna gå med direkt. Kopiera det numeriska ID:t från communityns webbadress. Behåll personligt ägarskap av spelet.
3. Ange communityns ID i verktyget. Studio hämtar gruppnamnet och kontrollerar att gruppen tillhör Stille. Utan ID visas att funktionen kommer senare. Medlemmar får 5 000 Cash och ett djur en gång per spelarprofil. Spelare som redan hämtat belöningen får behålla sitt tidigare anspråk.

## Lägg in ID:n i Studio

1. Ladda ner och öppna **Stilledev-TEST-05.html** i webbläsaren. Verktyget fungerar lokalt. Fyll i dina ID:n. Tomma fält lämnar tidigare värden orörda. Behåll köp avstängda under förberedelserna.
2. Klicka på **Kopiera kommando**. Tillbaka i Studio med TEST 05 öppet, stoppa Play och öppna **Command Bar** via fliken **View** eller menyn **Window**. Klistra in hela kommandot och kör. Kontrollera meddelandena i **Output**. Spara en ny lokal fil. Inställningarna finns nu under **ReplicatedStorage → Attributes**.
3. När alla angivna ID:n är kontrollerade väljer du **Aktivera köp** i verktyget och kör det nya kommandot. Du kan också stänga av köpfönstren med ett nytt kommando. Behåll tidigare sålda produkt-ID:n så att väntande kvitton kan slutföras.
4. Kontrollera med ett begränsat test i Roblox innan du släpper in fler spelare. Riktiga köp kräver en publicerad Roblox-server i rätt upplevelse med rätt ägare. Dessa köp kostar riktiga Robux. Studio ger ingen intäkt. En helt separat testupplevelse behöver egna produkt-ID:n och en separat konfiguration. Aktivera aldrig Studio-åtkomst till produktionsdata för de här testerna.
5. När du själv vill publicera, välj **File → Publish to Roblox As…** och ersätt det befintliga spelets stjärnmarkerade startplats. **Add** skapar en extra plats. Avbryt om ägare eller ID avviker. Kontrollera därefter en ny server och versionshistoriken. Den lokala filen har inte publicerats.

## Kontrollera i spelet

- **Träning** Uppgradera, lämna och anslut igen i en privat testupplevelse med sparning. Kontrollera modellen och kostnaden på skylten före nästa uppgradering. Nivå 0 saknar maskin tills den första har köpts.
- **Spawn** Stille står vid Spear Shop och visas på Dev. @prinsenEmil visas vid Blizzard och Hunter Guild. Jämför med Roblox-avatarerna i Play, inklusive hår, kläder, skylt och interaktioner. Vid fel, kontrollera Output efter [SpawnAvatars]. De ursprungliga figurerna ligger kvar i redigeringsläget.
- **Taggar** UIverse-märket ingår i befintliga namnskyltar. Lägg inte in paketet igen. Paketets separata rollpanel, mikrofon och landsflagga ingår inte. Owner följer det konfigurerade användar-ID:t. Avatarerna ger inga rättigheter.
- **Admin** Testa Home och Events, särskilt pengar, Power, djur, Void Spears, spins, tidsstyrda boosts, Blizzard, Giant Egg och filtrerade meddelanden. Kontrollera med två spelare att en gåva till en enskild spelare når rätt person. Serveråtgärder och historik gäller aktuell server. Automatisk Giant Egg aktiveras med Every 20 min. Realm II visar lokal status. Resor och lansering saknar målplats. Global utdelning, offlinegåvor och flera äldre modereringskommandon saknar stöd.
- **Community** Testa gärna med ett nytt konto före och efter inträde. Dubbeltryck och återanslut. Belöningen ska bara delas ut en gång. Medlemskap kan dröja innan Roblox bekräftar det.
- **Köp** Kontrollera att namn och pris i Roblox-fönstret matchar knappen, att avbrutet köp inte ger något och att köp och pass finns kvar efter återanslutning. Kontrollera intäkten hos Roblox.

## Teststatus

🟢 Filen har lästs tillbaka. 490 skript kontrollerades, varav 480 synkroniseras via Rojo. 96 djurmodeller i 16 världar hittades. Alla 18 maskinnivåer på fem tomter klarade modelltestet med simulerad positionering. Serverkoden klarade 96 lokala kontroller med simulerade Roblox-tjänster, inklusive kvittorepris, sparfel, behörighet, belöningar och Giant Egg.

🟡 Avatarernas utseende, taggens placering, knapparna i Studio, mobilläget, multiplayer och verklig återanslutning återstår att bekräfta i Roblox. Kontrollera även att externa ljud, animationer och andra resurser får användas av upplevelsen.

🔴 Inga riktiga pass, produkter eller någon community har skapats eller kopplats. Betalning, intäkter och den publicerade versionen kunde inte verifieras från utvecklingsmiljön.
