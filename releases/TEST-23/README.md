# Spear an Egg! · TEST 23

[Öppna hela projektet i Roblox Studio](Spear-an-Egg-Stilledev-TEST-23.rbxl) i en separat testkopia. Kartan och de 20 köpkopplingarna finns i filen. Studio använder simulerade köp. Ägaren publicerar själv efter test.

## Testa i Studio

1. Öppna Index direkt vid anslutning och växla mellan Permanent och Limited. Kontrollera silhuetter, upplåsta färgbilder och att korten fylls även på långsam uppkoppling. Åtta importerade djur har porträtt med 3D som reserv. Premiumshoppen har också en 3D-reserv.
2. Öppna Santa Shop. Kontrollera julägget, de sex djurkorten, View Odds och paketen. Simulera tre ägg. Snabba på rullen med ett tryck. Open Next ska bara öppna ett redan köpt ägg. Kontrollera att sista bilden, namnet och djuret i väskan stämmer. Äldre förseglade ägg med gamla utfall behåller sin belöning och får en separat bekräftelse.
3. Prova portalen åt båda håll med ljudeffekter på. Kontrollera att avbruten resa inte spelar upp ankomstljud. Testa både telefon och dator.
4. Besök Stille i Realm II. Jämför hacka och ägg i huvudrutan. Tryck på de fem djuren för 3D-visning och återgå till shoppen. När du har 20 kristaller eller ett sparat ägg visar pilen vägen tillbaka. Öppna ett ägg och kontrollera att rätt kostnad dras en gång. Starheart har kvar sin direkta förhandsvisning.
5. Draken kommer varje hel- och halvtimme. När den har högst 70 procent liv och fortfarande är på marken kallar den på Nightwing en gång. Spjuten träffar nu skölden automatiskt. Bryt skölden inom nio sekunder för fyra sekunders dubbel skada. Annars återfår draken lika mycket liv som skölden har kvar. Testa båda utfallen och en spelare som ansluter mitt i fasen.
6. Vinn efter minst tio direkta träffar på draken och två undvikna meteorer utan att träffas. Kontrollera att ett extra Void Egg sparas en gång. Läs den nya sidan i den färdiga forskningsjournalen. Kontrollera också storleken på dina tidigare drakar i handen och på tomten.

## Tekniskt

Servern väljer och beviljar djuret innan rullen startar. Klienten visar utfallet. Inga ändrade priser, chanser, produkt-ID eller grundinkomster. Större grundmodeller påverkar också befintliga djur. Sparformat 9 är oförändrat.

Void-händelsen Spear får ett extra argument för sköldträffar. GuardHP och ExposedUntil replikeras på samma fjärrhändelse. Result innehåller flawless. Santa- och Void-svar inkluderar inkomst och om djuret är nyupptäckt. Inga nya kommandon från klienten.

Automatiska tester omfattar Luau, två Rojo-byggen, de elva äggutfallen i två hastigheter, porträtt som laddas sent eller misslyckas, serverlogik, köp med simulerade kvitton och återläsning av hela platsfilen. Bild- och ljudbehörigheter, utseende i Roblox och verklig Robux-betalning behöver kontrolleras separat. Vid återställning används TEST 22 som också stöder sparformat 9.
