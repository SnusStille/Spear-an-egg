# Spear an Egg! · TEST 08

Stilledevs privata testversion bygger direkt på TEST 07, commit `285ea8a`. Inga ändringar från Arena ingår. Ingen publicering har gjorts till Roblox.

## Öppna rätt fil

Öppna **Spear-an-Egg-Stilledev-TEST-08.rbxl** lokalt i Roblox Studio. Låt Rojo vara frånkopplat vid första testet så att en äldre källkodsmapp inte skriver över ändringarna. Klicka på Play. Kolla att Update Log bara visar **Update soon!**. Filen `Spear and Hatch.rbxl` i repots rot är det gamla återställningsoriginalet.

Spara en kopia av den nuvarande liveplatsen innan du byter version. Kontrollera särskilt eventuella ändringar som bara finns i Studio, exempelvis egna attribut i ReplicatedStorage. Den här exporten bygger på GitHub och spelets sparade karta. Jag har inte kunnat jämföra mot en senare publicerad Roblox-version.

## Vad du ska se

- Starter Pack för 15 Robux och den roterande 9 Robux-knappen för Luck och Power är borta från HUD. Shoppen finns kvar. Inga köp har aktiverats.
- Öppna **Settings → Admin** eller tryck **F8**. På Mac kan du behöva hålla ned fn. Raid Control finns i adminpanelen. Den lilla raidkontrollen visas fortfarande under en aktiv raid.
- **Stille** är Owner. **prinsenEmil** är Admin, den högsta befintliga behörigheten under Owner. Servern använder Roblox-kontots numeriska ID. Ett visningsnamn eller en NPC ger inga rättigheter. Admin kan bland annat starta serverevent, ge belöningar på servern och läsa filtrerad feedback. Owner-utrustning och ägarskapet förblir Stilles. Samlartitlar är separata från behörigheterna.
- Studio litar redan på lokala utvecklare. Jämför därför Emil och en vanlig testspelare i ett privat Roblox-test med rättigheter för respektive konto. Kontrollera att den vanliga spelaren saknar Admin.
- Gå nära Hunter Guild efter att profilen laddats och ett eventuellt kast avslutats. Använd E, X på handkontroll eller tryck på den befintliga interaktionsknappen. Öppna uppdragen, slutför ett och kontrollera att belöningen bara kan hämtas en gång.
- De fem tavlorna visar de tio bästa på **aktuell server**. Egen placering visas även efter plats tio. De uppdateras vid inträde, vid utträde och var 15:e sekund. Money, Most Caught och Time Played fungerar med en spelare. Rarest Animal kräver en kläckning och använder djurets grundbetyg. Top Supporters räknar bekräftade Developer Product-kvitton med belopp. Tidigare köp utan registrerat belopp och pass räknas inte retroaktivt.
- Testa träningsstationen före och efter återanslutning. Under aktiv träning kan en gratis bubbla visas ungefär var 45:e sekund. Tryck inom tre sekunder. Den visar en tillfällig bonus i 15 sekunder. Fördelningen är 70 % ×2, 25 % ×3 och 5 % ×4.

## Så fungerar djuren

Power och kastet bestämmer vilken värld du når. Servern drar sju alternativ och du behåller ett. Servern använder nu samma arttabell som jaktmenyn. Det särskilda Void-spjutet använder sin egen behörighetskontroll och filtrerar arter enligt spelets befintliga Void-tabell. Det är skilt från färgmutationen Void.

Varje alternativ får två separata slag, ett för färg och ett för storlek. Vid Luck ×1 gäller följande grundchanser per ägg.

| Färg | Chans | Inkomst |
| --- | ---: | ---: |
| Normal | 96 % | ×1 |
| Golden | 2,8 % | ×1,2 |
| Chrome | 0,8 % | ×1,4 |
| Void | 0,28 % | ×1,7 |
| Rainbow | 0,10 % | ×2,3 |
| Universe (sparas som Astral) | 0,02 % | ×3 |

| Slutstorlek | Chans | Inkomst |
| --- | ---: | ---: |
| Normal | 93 % | ×1 |
| Big | 4,76 % | ×1,15 |
| Huge | 1,344 % | ×1,3 |
| Giant | 0,7168 % | ×1,55 |
| Colossal | 0,1568 % | ×1,9 |
| Titan | 0,0224 % | ×2,5 |

Tidigare hade varje ägg 60 % chans till specialfärg och 65 % till större storlek. Nu har ett kast vid grundtur 24,86 % chans att visa minst ett färgmuterat alternativ. Vid Luck ×10 000 är färgchansen cirka 6,63 % per ägg. Det är fortfarande möjligt att få båda mutationerna samtidigt. En Golden Giant ger exempelvis 1,2 × 1,55 = 1,86 gånger grundinkomsten.

Placerade djur ger pengar per sekund. Tomtnivå och aktiva bonusar påverkar summan. Du köper bättre träningsstationer för pengar och tränar för att få Power. Första stationen kostar fortfarande 25. Senare stationer kostar mer och i ordinarie världen tar ett träningsslag 0,78 sekunder mot tidigare 0,50. Tidigare sparade djur, pengar och nivåer räknas inte om.

En förenklad simulering nådde sista världens Power-gräns på 309 minuter jämfört med 222 i TEST 07. Den antar tio djur av världens tredje art, omedelbara byten, oavbruten träning, uppgraderingar så fort pengarna räcker och inga boostar, mutationer eller uppdrag. Verklig speltid beror på hur du spelar. Testa särskilt stegen från Wasteland och Celestial innan du bestämmer den slutliga balansen.

## Teststatus och kvarstående arbete

🟢 **Lokalt kontrollerat.** Båda Rojo-versionerna gav samma skript. Exporten har 492 skript, varav 482 hanteras av Rojo. Modellerna för 96 djur i 16 världar finns kvar. Testerna omfattar 172 serverkontroller, 200 000 mutationsslag, 896 äggalternativ och 90 återställningar av träningsstationer. Testet av tavlorna använder de riktiga UI-objekten med simulerade spelare.

🟡 **Behöver Roblox Studio eller ett privat test.** Kontrollera riktiga knapptryck på dator och telefon, rollgränser utanför Studio, återanslutning med separata testdata, resursbehörigheter, laddningstider och bildfrekvens. Ett lokalt test av spar- eller köplogik bekräftar inte leverans i Roblox. Kontrollera Output när spelet körs.

🔴 **Inte aktiverat.** Shoppen saknar bekräftade Stilledev-ID:n i denna export. Skapa egna pass och Developer Products i rätt upplevelse och använd [köpguiden](TEST-05.md). Använd bara riktiga katalog-ID:n och provkör innan du slår på checkout. För communitykistan behöver du skapa en Roblox-community och sätta talattributet `StilleCommunityId` på ReplicatedStorage. Namnet kan anges i `StilleCommunityName`. Realm II saknar säker destination och serverhantering för övergången. Övergången är fortsatt spärrad. Vissa globala adminfunktioner saknar stöd och feedbackinkorgen gäller den aktuella servern.

Stille och Stilledev finns i ägarinställningarna. Den tidigare ägaren har ingen beviljad adminroll. Äldre interna objektnamn (till exempel Fyo), historik, inaktiva referenser och tredjepartskrediter finns kvar. Att döpa om objekt utan att flytta alla sökvägar kan bryta figurer och berättelse. Kontrollera rättigheter för externa mesh-, ljud- och animationsresurser i Roblox.

## Spela in de fyra riktiga modellerna på Mac

1. Öppna **Spear-an-Egg-Studio-Showcase.rbxl** separat och tryck Play. Den är en fristående inspelningsscen och ska aldrig ersätta spelet.
2. Vänta tills modellerna laddat. Den stående bilden går i en 12 sekunder lång loop med Sky Dragon, Inferno Phoenix, Verdant World Serpent och The Astral Emperor. Se Output vid resursfel. De ursprungliga meshreferenserna kräver åtkomst hos Roblox.
3. Tryck **⇧⌘5** och välj **Spela in markerad del**. Markera bara 9:16-bilden och starta inspelningen. Tryck **R** för att börja om. **H** döljer texten, **A/D** justerar vinkeln. Stoppa efter en hel loop och trimma till 12 sekunder.
4. Lägg vid behov till `Stilledev-Showcase-12s.wav` med start vid första bilden. Den medföljande MP4-trailern är en separat 3D-tolkning. Den är inte inspelad i Roblox.

## Upprepa kontrollerna

Kör från projektroten med Luau och Lune installerade. Ange den fullständiga spelfilen i variabeln PLACE. En fristående Rojo-export saknar delar av originalkartan.

```bash
python scripts/check_server.py
lune run scripts/check_balance.luau
lune run scripts/check_shop.luau
lune run scripts/check_spawn.luau
lune run scripts/check_index_cards.luau
lune run scripts/check_index.luau "$PLACE"
lune run scripts/check_lobby.luau "$PLACE"
lune run scripts/check_training.luau "$PLACE"
lune run scripts/build_showcase.luau "$PLACE" new-showcase.rbxl
```
