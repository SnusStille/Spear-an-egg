# Spear an Egg! · TEST 06

Öppna **Spear-an-Egg-Stilledev-TEST-06.rbxl** från chatten i Roblox Studio och tryck **Play**. Filen bygger vidare på TEST 05. GitHubs **Spear and Hatch.rbxl** är fortfarande den ursprungliga säkerhetskopian. Du behöver varken Rojo eller Supabase för det här testet.

Spara en kopia av din aktuella plats innan du senare för över ändringarna. Ändringar som du har gjort enbart i Studio eller Roblox efter TEST 05 kan saknas i testfilen. Låt Rojo vara frånkopplat om din lokala kod är äldre.

## Testa i den här ordningen

| Test | Vad ska hända? |
| --- | --- |
| Settings | Dra ner Music, sätt SFX till noll och stäng av View Other Players’ Animals. Öppna menyn igen och kontrollera reglagen. |
| Kast | Lås upp minst två världar. Välj en tidigare värld i kuggmenyn vid Throw Power, kasta och byt tillbaka till Max. |
| Hunter Guild | Gör 15 kast med första Easy-uppdraget aktivt. Tryck Claim två gånger. Du ska bara få 10 tokens en gång och raden ska visa CLAIMED. Byt ett ofärdigt uppdrag med Replace. Kontrollera att texten ändras och att antalet byten minskar med ett. |
| Titles | Kläck 10 djur. Välj Collector och tryck Equip. Kontrollera titeln ovanför figuren. Prova att ta av den och sätta på den igen. |
| Daily och Quests | Jämför belöningens belopp med tilldelningen. Kontrollera att samma belöning inte går att hämta igen. |
| Feedback och Admin → Inbox | Skicka en kort buggrapport och öppna den i samma server. Prova läst, klar och filtrerad. Roblox textfilter måste svara. Fungerar det inte lokalt, prova i en privat testupplevelse. |
| Träning och Index | Gå tillbaka till träningsmaskinen efter respawn och öppna Index efter en kläckning. Kontrollera synlighet på dator och telefon. |

## Inför skarpt bruk

- Kontrollera sparning i en **separat privat testupplevelse**. Studio kör utan bestående spelarprofiler. Gå ur, gå in igen och kontrollera inställningar, titel, tokens och uppdrag även efter serverbyte.
- Inkorgen visar de 200 senaste filtrerade meddelandena på den aktuella servern. De raderas när servern stängs. Alla meddelanden är privata för behöriga administratörer i den servern. Studio ger redigerare adminåtkomst.
- Tidigare perfekta kast saknar egen räknare och kan inte räknas i efterhand. Void-kast räknas inte för perfekta kast. Titlar med verifierbara sparade mål hämtas från profilen.
- Riktiga Robux-köp är fortsatt avstängda. Se [guiden till butiken och communityn](TEST-05.md) för de ID:n som måste skapas under rätt konto.
- Publicera först efter genomgång i Studio och privat test. Den här versionen har bara körts med lokala tester.

## Lokala kontroller

Kör från projektroten med Luau, Rojo och Lune installerade.

```sh
python3 scripts/check_server.py
lune run scripts/check_shop.luau
lune run scripts/check_spawn.luau
lune run scripts/check_index.luau /path/to/Spear-an-Egg-Stilledev-TEST-06.rbxl
lune run scripts/check_training.luau /path/to/Spear-an-Egg-Stilledev-TEST-06.rbxl
```
