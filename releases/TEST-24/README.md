# Spear an Egg! · TEST 24

[Öppna hela platsfilen](Spear-an-Egg-Stilledev-TEST-24.rbxl) i en separat testkopia i Roblox Studio. Spela med Play. Kolla att testkopian saknar åtkomst till produktionsdata innan du testar fusion. Ägaren publicerar själv efter test.

## Drakens sista fas

Varje hel- och halvtimme får laget fem minuter på sig. När draken når 12 procent liv slutar spjutkasten göra skada. Låt den landa i 1,65 sekunder. Välj spjutet i ruta 1, gå fram till hjärtat och klicka, tryck på skärmen eller använd R2. Slagen använder samma stridssystem som Giant Egg. Servern skickar nytt liv direkt med träffen. Nätverkets svarstid finns fortfarande kvar.

* **Second Wind** ger deltagare i arenan upp till 20 HP när landningen börjar.
* **Star Crush** ger 480 i skada på vart femte slag. Ett vanligt slag gör 180.
* **Link** ger 60 extra i skada när två spelare turas om inom 1,25 sekunder.
* **Heartbreaker** ger en Starheart och en journalsida första gången du vinner med ett närstridsslag registrerat.
* **MVP** visar vem som gjorde mest skada på draken vid seger.

## Testa i Studio

1. Öppna Santa Shop och Index direkt efter anslutning. Kontrollera att Crystal Dragon syns med Divine som sällsynthet. Rotera och zooma i 3D med mus och touch. Oupptäckta djur visas i gråskala. Upptäckta djur visas i färg. Prova även Void Shop, bossbelöningar och Inventory.
2. Besök Stille i Realm II. Testa E och mobilknappen vid den nya paviljongen. Kontrollera att taket är fritt och att namnskylten och försäljaren syns.
3. Prova en strid med två spelare. Kontrollera livet vid snabba träffar, Nightwings sköld, landningen och varje spelares femte slag. Försök slå under landningen och på avstånd. Servern ska neka båda. Vinn två gånger med närstrid och kontrollera att engångsbonusen bara delas ut första gången.
4. Leta upp **Primal Altar** vid topplistorna i Realm I. Tryck E, förhandsgranska en trippel och avbryt först. När du bekräftar förbrukas tre vanliga djur av samma sort permanent. Du får ett låst Big Rainbow-djur. Det tjänar mer per plats än ett vanligt djur, men mindre än alla tre tillsammans. Begränsade, låsta, burna, placerade eller förstärkta djur kan inte användas.
5. Testa Santa-paketen med simulerade köp. Priser, odds och produkt-ID har behållits. Kontrollera köprutan och att bara ett utfall levereras per ägg.

## Kontroller

Två Rojo-byggen har jämförts. Den fullständiga platsfilen har lästs tillbaka och kontrollerats mot källkoden och 20 köpkopplingar. Luau-kompilering och simulerade tester täcker bland annat 3D-kameran, fusion, bossfaser, sena livsuppdateringar och kvitton. Bild, ljud, känsla med verklig nätverksfördröjning och externa resursbehörigheter behöver kontrolleras i Studio. Inget riktigt Robux-köp har gjorts. Sparformat 9 är oförändrat.

```bash
lune run scripts/check_forge.luau
lune run scripts/check_creature_viewer.luau
lune run scripts/check_void.luau
lune run scripts/check_void_ui.luau
lune run scripts/check_shop_place.luau releases/TEST-24/*.rbxl
lune run scripts/check_portal_place.luau releases/TEST-24/*.rbxl
python3 -B scripts/check_server.py --shop-live
(cd releases/TEST-24 && sha256sum -c SHA256SUMS)
```
