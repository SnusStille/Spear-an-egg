# Spear an Egg! · TEST 15

[Öppna spelet i Roblox Studio](Spear-an-Egg-Stilledev-TEST-15.rbxl) · [Santa-paketen](Santa-Shop.csv) · [Kontrollsumma](SHA256SUMS)

## Den sista stjärnan

När stjärnan sprack försvann expeditionen. Väktaren Mira stannade kvar vid portalen. Hon kan smida ägg av kristaller från skogen. Draken som vaktar stjärnans hjärta bär på pärlor som ändrar djurens utseende.

1. Öppna TEST 15 med **File → Open from File** och tryck på blå Play. Som ägare når du skogen via **Admin → Realm II → ENTER VOID • OWNER**. Den vanliga portalen kräver alla 16 världar och slutförd introduktion.
2. Följ den gyllene pilen till Mira och tryck **E**. Välj **Take Pickaxe**. Hackan är gratis och sparas. På mobil håller du in interaktionsknappen.
3. Leta upp sex olika kristaller bland tolv möjliga fyndplatser. Håll in **E** för att bryta en kristall. Märken på kartan avslöjar inte fyndplatserna. Återvänd till Mira för att kläcka ett ägg. Sex dagboksblad ger tre extra ägg en gång per spelare. Sparade ägg används före kristallerna.
4. Draken dyker upp på den stjärnformade sprickan vid hel och halv timme. Kampen pågår i högst tio minuter. En server där skogen öppnas under tiden får den återstående stridstiden. Det går inte att kalla fram bossen igen efter seger under samma period.
5. Utrusta spjutet i ruta 1. Klicka med vänster musknapp eller tryck på spelplanen på mobilen inom 95 studs. Hoppa vid pulsen eller kliv ut ur ringen. När ringen blir gul finns ett kort tillfälle att göra dubbel skada.
6. Träffa draken och stanna inom 120 studs vid segern för att få **5 Void Pearls**. Belöningen kan bara fås en gång per halvtimme, även efter serverbyte.
7. Välj mutation i Miras butik före kläckning. Golden kostar 5 pärlor, Void 10 och Universe 25, utöver ett sparat ägg eller sex kristaller. Storleken slumpas. Duskmaw har 65 %, Prism Nautilus 30 % och The Crowned Rift 5 % chans. En vanlig kläckning kostar inga pärlor.
8. Gå genom returportalen vid Mira. Den använder samma modell och korta övergång som återbesök från Realm I. Läget för reducerad rörelse stöds.

## Shop och publicering

Alla 20 artiklar kontrollerades som till salu i Roblox efter publiceringen av TEST 14. De fyra Santa-paketen har grundpriserna 80, 200, 640 och 2 800 Robux. Roblox kan begränsa betalda slumpföremål för enskilda spelare. Köp i Studio är simulerade. Ingen riktig debitering eller utbetalning har testats.

TEST 15 ligger i GitHub och är inte publicerad av utvecklingsverktyget. Provspela först på egen hand och med två spelare. Kontrollera även att externa drakmodeller och effekter laddas i spelets Output, att ett djur försvinner ur handen när spjutet väljs och att återresan fungerar på mobil.

I **File → Publish to Roblox As…** väljer du den befintliga startplatsen `93554999187246` i upplevelse `10796398333`. Behåll versionshistoriken. Starta sedan om eventuella gamla servrar i **Observability → Server Management**. Profiler som sparas av TEST 15 använder schema 6. Vid återställning behöver serverkoden kunna läsa schema 6.

## Kontroll och ursprung

Bygget jämfördes med källkoden efter export. 69 portalkontroller, 35 Void-kontroller, 231 serverkontroller och 130 butikskontroller passerade lokalt. Separata kontroller täckte fem skärmstorlekar, mus och mobiltryck, byte från djur till spjut och 83 animationsspår. Tjänster, användarinmatning och multiplayer simulerades.

Originalkartan har kvar en osynlig ankomstpunkt. Övriga gröna och röda spawnmarkörer har tagits bort. Den blockerade meshen 12229789511 ersattes med en cylinder. Void Dragon och dess lokala Idle-animation kommer från den bifogade modellen. Åtta partikeleffekter hämtades från VFX Pack och AURA RNG. Inga importerade skript körs. Galactic Aura ingår inte på grund av upphovspersonens användningsvillkor. Bekräfta publiceringsrättigheterna för de uppladdade modellerna och effekterna innan offentlig användning.
