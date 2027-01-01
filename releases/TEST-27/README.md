# Spear an Egg · TEST 27

**Testa en kopia i Roblox Studio före publicering.** Den här versionen sparar spelarprofiler med schema 11. När du publicerat på rätt startplats behöver du starta om äldre servrar. TEST 26 kan inte läsa profiler som redan sparats med schema 11.

## Så testar du Farm

1. Träna spjutet vid **Base**. Vid 0 Power fungerar äpplen. Vid 12 öppnas bananer och vid 48 jordgubbar. Öppna **Farm → Map** för att se nästa krav. Tidigare frukt och skördar räknas fortfarande, men du kan behöva mer Power för att återvända till en odling.
2. Välj spjutet i ruta 1. Sikta på frukten och klicka, tryck på skärmen eller använd R2. Guldmarkeringen flyttar varje minut och ger upp till två frukter. Trädet får ny frukt efter 28 sekunder. Väskan rymmer 200 frukter.
3. Öppna **Inventory → Fruit** eller välj **Feed** på ett djur. Prova portionerna 1, 5 och 10. Jämför två djur av samma sort med hjälp av koden intill namnet. Kontrollera att bara det valda djuret växer och att frukt som inte behövs stannar i väskan.
4. Kontrollera ljud, löv, rörelser och pekstyrning i Studio. Kontrollera att upplevelsen har rätt att använda filens modeller, texturer och ljudeffekter innan du publicerar.

## Tio saker att upptäcka

1. **Träffserie.** Håll mindre än fyra sekunder mellan träffarna. Var fjärde träff ger garanterat dubbel skada.
2. **Starkare kast.** Varannan extra upplåst odling ger en extra skadepoäng mot träden i tidigare områden.
3. **Giant Fruit.** Under de första 45 sekunderna i varje treminutersperiod får ett träd i varje odling en jättefrukt. Den används först vid matning och ger dubbel XP.
4. **Favoritmat.** Varje djurart föredrar en av frukterna. Favoriten ger 25 % mer tillväxt-XP.
5. **Mastery.** Genomför 3–10 skördar i en odling för att permanent få 25 % extra XP från dess frukt. Favorit och Mastery ger tillsammans 50 % extra innan eventuell fördubbling.
6. **Fem tillväxtsteg.** Baby vid 0 XP, Junior vid 400, Champion vid 1 500, Guardian vid 4 000 och Legend vid 8 000. På tomten växer djuret gradvis upp till 1,9 gånger kläckningsstorleken. Djuret visas mindre i handen.
7. **Sunbloom.** Varje slutförd guldskörd har 2 % chans, även vid dubbelskörd. Senast vid den 50:e guldskörden sedan förra träddroppen får du en. Välj **Inventory → Items → Sunbloom**, välj djur och bekräfta. Djuret får permanent 35 % mer inkomst och låses mot oavsiktlig försäljning. En Sunbloom per djur. Starheart, storlek och färg behålls.
8. **Dagens fruktkorg.** Skörda fem olika sorter under samma UTC-dygn för en extra Sunbloom. Belöningen påverkar inte garantin på guldträden.
9. **Sunkeeper.** Nå Mastery i alla 29 odlingar för en titel i klassen Divine.
10. **Ny skördekänsla.** Frukterna studsar, flyger mot dig och växer tillbaka. Rörelserna, löven och träffljudet bygger på den bifogade Chop a Tree-filen.

## Santa Shop

Äldre oöppnade Santa-ägg med gamla art-ID:n ger julvarianten på samma vinstplats utan ny lottning. Storlek och färg följer med. Om djurmodellerna inte är klara stannar ägget i kön. De fem första juldjuren har fått högre grundinkomst. Befintliga djur med jul-ID behåller minst den inkomst de hade. Vanliga biomdjur som redan finns i väskan saknar säkra uppgifter om vilket ägg de kom från och byts därför inte ut.

| Djur | Klass | Chans | Grundinkomst per sekund |
| --- | --- | ---: | ---: |
| Lobo | Epic | 39 % | 160B |
| Christmas Golem | Legendary | 24 % | 320B |
| Christmas Tree | Legendary | 18 % | 480B |
| Cervoclop | Mythic | 12 % | 720B |
| Krampus | Mythic | 6,5 % | 1,6T |
| Crystal Dragon | Divine | 0,5 % | 90Qa |

Paketens ID:n och ordinarie priser är oförändrade. 1, 3, 10 och 50 ägg kostar 80, 200, 640 respektive 2 800 Robux före eventuell regional prissättning. Testerna simulerar kvitton och utdelning. Ingen riktig betalning har gjorts. Kontrollera försäljningsstatus i Creator Dashboard före lansering.

## Alla träningskrav

Tabellen använder spelets talformat. XP avser en vanlig frukt utan bonus. Sista kolumnen anger hur många skördar som ger Mastery. Dubbel frukt räknas som en skörd.

| Nr | Odling | Frukt | Power | XP | Skördar |
| ---: | --- | --- | ---: | ---: | ---: |
| 1 | Apple Orchard | Apple | 0 | 12 | 3 |
| 2 | Banana Beach | Banana | 12 | 15 | 3 |
| 3 | Strawberry Garden | Strawberry | 48 | 18 | 3 |
| 4 | Grape Vineyard | Grapes | 90 | 20 | 4 |
| 5 | Bramble Woods | Blackberry | 160 | 22 | 4 |
| 6 | Zen Garden | Pear | 320 | 25 | 4 |
| 7 | Mango Jungle | Mango | 630 | 27 | 4 |
| 8 | Pepper Canyon | Pepper | 2.4K | 29 | 5 |
| 9 | Pineapple Island | Pineapple | 9K | 32 | 5 |
| 10 | Watermelon Farm | Watermelon | 180K | 35 | 5 |
| 11 | Dragon Volcano | Dragonfruit | 4M | 37 | 5 |
| 12 | Golden Temple | Golden Apple | 200M | 39 | 6 |
| 13 | Sky Kingdom | Golden Pepper | 9.5B | 43 | 6 |
| 14 | Starfall Orchard | Starfruit | 100B | 47 | 6 |
| 15 | Celestial Palace | Durian | 1.1T | 52 | 6 |
| 16 | Crystal Roots | Crystal Pomegranate | 4.5T | 56 | 7 |
| 17 | Spirit Forest | Spirit Plum | 18T | 60 | 7 |
| 18 | Thunder Peaks | Storm Cherry | 200T | 64 | 7 |
| 19 | Abyssal Reef | Coral Kiwi | 2.4Qa | 69 | 7 |
| 20 | Ember Wastes | Ember Fig | 35Qa | 74 | 8 |
| 21 | Frozen Throne | Frost Peach | 500Qa | 80 | 8 |
| 22 | Cosmic Gate | Star Coconut | 8.2Qi | 86 | 8 |
| 23 | Steam Factory | Brass Acorn | 500Qi | 92 | 8 |
| 24 | Neon City | Neon Avocado | 40Sx | 98 | 9 |
| 25 | Mecha Fortress | Iron Pinecone | 800Sx | 106 | 9 |
| 26 | Cyber Lab | Plasma Lemon | 16Sp | 113 | 9 |
| 27 | Orbital Station | Zero-G Melon | 6.7Oc | 121 | 9 |
| 28 | Quantum Core | Quantum Berry | 200Oc | 130 | 10 |
| 29 | Galaxy Graveyard | Gravity Papaya | 6.7No | 139 | 10 |
