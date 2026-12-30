# Spear an Egg! · TEST 14

[Hämta hela spelet för Roblox Studio](Spear-an-Egg-Stilledev-TEST-14.rbxl) · [Produkt-ID och priser](Santa-Shop.csv) · [Kontrollsumma](SHA256SUMS)

Bygget utgår från TEST 13 och innehåller originalkartan Voided Forest. Öppna filen med **TEST-14** i namnet. Filen `Spear and Hatch.rbxl` i projektroten är en äldre säkerhetskopia.

## Testa i Roblox Studio på Mac

1. Välj **File → Open from File**, öppna TEST 14 och tryck på den blå Play-knappen. Använd ditt eget konto i ett solotest för att få rätt UserId.
2. Gå fram till den vanliga portalen. Utan färdig introduktion och alla 16 världar ska du nekas. Välj sedan **Admin → Realm II → ENTER VOID • OWNER**. Ägarresan ska fungera utan att dina världar låses upp. Pausad portal eller pågående träning stoppar även den resan.
3. Följ markeringen till tre olika kristaller och håll in interaktionsknappen. När du har alla tre får du ett gratis Void Egg. **HATCH** öppnar ett ägg. Kontrollera djuret i Pets.
4. Gå tillbaka mot ankomstplattan. Använd **SUMMON KING** och **THROW SPEAR** eller tangenten **F**. Kasta när ringen blir gul för dubbel skada. Hoppa vid noll eller gå ut ur ringen för att undvika två sekunders bedövning.
5. Testa även med två spelare som har tillträde till skogen. Ni har 90 sekunder på er. Varje spelare som träffat bossen och är kvar i närheten vid seger får ett extra Void Egg. Om tiden går ut kan ni försöka igen efter 12 sekunder med uppladdningen kvar.
6. Välj **NOTES** för att spåra kartans sex dagboksblad. Läs alla och kontrollera att du får tre extra ägg bara första gången. Välj **← LOBBY** för att gå hem. Kontrollera att skogens gränssnitt försvinner och att den vanliga himlen återställs.
7. Öppna **Shop → Featured → Santa Shop**. I Studio simuleras köp. Avbryt ett köp och prova sedan tre ägg. Öppna ett och kontrollera att två är kvar. Testa även mobilvy med Device Emulator.

## Djur och sannolikheter

Void-äggen ger Duskmaw (65 %), Prism Nautilus (30 %) eller The Crowned Rift (5 %). De har egna samlings-ID:n och färgsatta varianter av tre befintliga Shattered Reality-modeller. De ändrar inte kraven i biome-indexet. En Void-mutation använder spelets befintliga sannolikhet och får en lila effekt när ägget öppnas i skogen.

Santa Shop har ett nytt 3D-ägg, sex djurporträtt och samma knappar som övriga butiken. Varje Santa-ägg får tre separata utfall. Arten, storleken och utseendet sparas tillsammans med kvittot. Gamla förseglade ägg från TEST 13 behåller sitt ursprungliga utfall.

| Djur i Santa Shop | Chans per ägg |
| --- | ---: |
| Frostfang Wolf | 39 % |
| Glacier Behemoth | 24 % |
| Cryofang Sabertooth | 18 % |
| Frozen Colossus | 12 % |
| Avalanche Wyvern | 6,5 % |
| Ocean Sovereign (Divine) | 0,5 % |

Båda äggtyperna använder spelets sex storlekar från Normal till Titan och grundchansen för utseende. Normal har 96 %, Golden 2,8 %, Chrome 0,8 %, Void 0,28 %, Rainbow 0,1 % och Universe 0,02 %. Santa Shop visar oddsen före köp. Personliga turbonusar ändrar inte dessa odds. Dubbletter kan förekomma och inget paket garanterar en Divine.

## Publicering och köp

Vid leveransen var 16 befintliga artiklar till salu. Santa-paketen är kopplade men avstängda. Grundpriserna är 80, 200, 640 respektive 2 800 Robux för 1, 3, 10 respektive 50 ägg. Servern kontrollerar att Roblox tillåter betalda slumpföremål för spelaren.

1. Testa först lokalt. Behåll kopian av TEST 13 och kontrollera versionshistoriken för den befintliga startplatsen.
2. Stoppa Play och välj **File → Publish to Roblox As…**. Välj befintliga **Spear an egg** i upplevelse `10796398333` och ersätt startplatsen `93554999187246`. Kontrollera ID:t innan du bekräftar.
3. Kontrollera den nya versionen i [Creator Dashboard](https://create.roblox.com/dashboard/creations/experiences/10796398333/overview). Starta om eventuella servrar med äldre versioner via **Observability → Server Management**. TEST 14 sparar profilschema 5. TEST 13 avvisar profiler som redan uppgraderats. En eventuell återställning av spelkoden behöver behålla stödet för schema 5.
4. Bekräfta att ägarresan och nya Santa Shop visas i en ny server. Ge sedan klartecken att aktivera de fyra befintliga produkterna. Skapa inga dubbletter. Ett riktigt köp, leverans efter återanslutning och intäktsredovisning behöver verifieras separat efter aktivering.

## Kontroller före leverans

Rojo-byggena matchade för 486 källskript. Den färdiga filen lästes tillbaka och jämfördes med källkoden och originalkartans 3 215 delar. Alla 20 produktkopplingar och sex Santa-modeller hittades. Katalogstatus kontrollerades hos Roblox utan ändringar.

Lokala tester med simulerade tjänster klarade 68 portalkontroller, 23 Void-kontroller, 229 serverkontroller och 130 butikskontroller. De omfattar bland annat ägarbehörighet, två deltagare i samma bossfight, profilövergång från TEST 13, återanslutning, avbrutet köp och upprepade kvitton. Vyerna i Studio, riktiga nätverkssessioner och debitering av Robux återstår att prova.
