# Spear an Egg! · TEST 11

[Öppna hela spelet i Studio](Spear-an-Egg-Stilledev-TEST-11.rbxl) · [TikTok-video](Spear-an-Egg-Stilledev-Rescue-TikTok.mp4) · [Publiceringstext](TikTok.txt) · [Alla 16 butikskopplingar](Shop.csv)

Versionen bygger på TEST 10 SHOP i `aa7809d` på Stilledevs gren. Filen i projektroten är den äldre säkerhetskopian. TEST 11 har samma karta, spelarprofiler, ekonomi, belöningsnivåer, priser och produkt-ID:n. Inga ändringar har publicerats på Roblox.

## För spelaren

- **Index** visar nu båda räddningsdjuren med 3D-porträtt och framsteg. Cinder Kite låses upp vid tre vunna räddningar, Aurora Fawn vid åtta. De räknas separat från de 96 djuren i världarna. En försäljning raderar inte upptäckten. Visningen frigörs när raden rullas bort eller menyn stängs.
- **Räddningar** kunde tidigare ge ett djur utan en modell att visa. Servern skapar båda modellerna innan den läser in spelarnas samlingar. Befintliga djur kan då också visas.
- **Shop** har en direktknapp till Boost. Ett väntande pris visas med tre punkter, ett tillfälligt prisfel med RETRY och avstängd försäljning med OFF. Ett tillfälligt uppslagsfel ger ett automatiskt nytt försök efter 16 sekunder om det finns en lyssnare kvar. Vyn för exklusiva djur visar ingen Robux-symbol när pris saknas. Köp kräver bekräftat pris och serverkontroll.
- **Träning** visar nu rätt grundvärde per träff i shoppen även när spjutet ger en procentbonus. Vid 1 Power och 50 % spjutbonus är grundvärdet 1 och värdet med dubbel styrka 3. Den gamla vyn kunde visa 2 respektive 4. Själva utbetalningen är oförändrad.
- **Shop → Codes** skiljer ogiltig kod från anslutningsfel. Om hela tidsbonusen inte får plats inom 24 timmar behåller spelaren koden. Belöningsrutan anpassas vid skärmrotation. `SPEAR` är en befintlig engångskod som ger ett extra snurr och tio minuter med dubbel tur.

## Roblox och teststatus

| Status | Kontroll | Resultat |
|---|---|---|
| 🟢 | Roblox Open Cloud | Rätt användare Stille6912, upplevelse 10796398333, startplats 93554999187246. De två katalogerna och varje enskild vara matchade avseende namn, ID, typ, grundpris och säljstatus. |
| 🟢 | Spelfil | Två Rojo-versioner gav samma 484 skript. Åtta skript uppdaterades i en kopia av TEST 10 SHOP. Totalt 494 skript inklusive tio bevarade utanför synken. Lune kontrollerade kopplingarna, köpfunktionerna, Rift-modellerna och Index i exporten. |
| 🟢 | Lokala tester | 224 serverkontroller, 93 kontroller med butikens ID:n och 13 katalogtester. De här sviterna överlappar. Simulerade kvitton prövades även efter sparfel och återanslutning. Se [köptester](Shop-tests.txt). |
| 🟢 | Modeller och beräkningar | 16 världar med 96 ordinarie djur, två separata modeller som byggdes två gånger utan dubbletter, sex olika antal vinster vid tre bredder, 144 beräkningar av träningsbonus samt 90 återställningar av träningsmaskinen. |
| 🟡 | Plattformstest | Verkliga köp, sparning mellan riktiga servrar, FPS, skärmvisning, tryckytor och ljud i Studio, mobil och PC återstår. Studiotest av en produkt visar en simulering även om försäljningen är avstängd. |

**Till salu vid kontrollen** var x2Cash, x2Power, Cash1–4 och Power1–3. **Kopplade med försäljning avstängd** var Auto Train, Quick Hatch, Training Potion, Hexbound Executioner, Eclipse Leviathan, Abyssal Sovereign och The Unwritten. De 52 äldre katalogposterna för exempelvis gåvor och betalad slump är fortsatt avstängda. Grundpriserna i CSV-filen kan skilja sig från regionala priser.

## Testa och släpp

1. Öppna TEST 11 med **File → Open from File** och kör Play utan en äldre Rojo-synk. Prova Index, Shop → Boost, Shop → Codes och exklusiva djur i 3D. Lös in SPEAR två gånger i samma test. Bara första försöket ska ge något.
2. Prova en räddning med två spelare. Vid tre respektive åtta vinster ska rätt djur synas i Index, inventariet och vid placering. Prova pekläge och liggande mobilskärm. Studio använder tillfälliga profiler.
3. Säkerhetskopiera befintlig startplats innan du publicerar. När du har godkänt bygget, välj **File → Publish to Roblox As…** och skriv över startplats **93554999187246** i Spear an egg. Behåll begränsad publik medan du testar. Kontrollera att gamla servrar har ersatts.
4. Kontrollera i Roblox-klienten att ett godkänt testköp ger belöningen exakt en gång, även efter serverbyte. Det kan kosta riktiga Robux. Aktivera därefter önskade avstängda artiklar under [Creator Hub](https://create.roblox.com/dashboard/creations/experiences/10796398333/overview) → Monetization → Passes eller Developer Products. Skapa inga dubbletter. Begränsa eller avveckla tillfälliga API-nycklar.
5. Kontrollera att målgruppen faktiskt kan ansluta innan du publicerar videon. Den är en animerad förhandsvisning med spelmodellernas geometri och en separat trailerscen. [Källfiler och renderingsguide](../../media/TEST-11/README.md).

## Tre förslag för nästa uppdatering

1. **Första kläckningen.** Mät hur många nya spelare som kastar, kläcker, placerar första djuret och tränar. Lägg en kort ledtråd vid det steg där flest lämnar. Följ andelen som lyckas placera ett djur inom två minuter.
2. **Spela med en vän.** Låt spelaren bjuda in en vän från nedräkningen till nästa jätteägg. Visa hur många som deltar. Mät hur många rundor som startar med minst två spelare.
3. **Efter åttonde vinsten.** Prova en veckoutmaning med en kosmetisk titel för tre olika äggvärldar. Följ om de som redan fått båda djuren återkommer utan att den vanliga ekonomin behöver ändras.

Förslagen är inte aktiverade i TEST 11.
