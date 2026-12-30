# Spear an Egg! · FILM 02

**Bara för inspelning i Roblox Studio. Publicera aldrig FILM 02.** [TEST 12](../../releases/TEST-12/Spear-an-Egg-Stilledev-TEST-12.rbxl) är den oförändrade spelfilen för startplatsen.

## Mac

1. Hämta [filmkopian](Spear-an-Egg-FILM-02.rbxl) och [redigeraren](Stilledev-Film-Mac.zip). Packa upp den lilla zip-filen och öppna **Stilledev-Film.html** i Chrome.
2. Öppna **Spear-an-Egg-FILM-02.rbxl** från disk i Roblox Studio utan Rojo. Maximera fönstret för bättre bildkvalitet. Tryck på blå **▶** bredvid Test. Vänta tills du ser **FILM 02** och instruktionen om R.
3. Klicka på **Välj Studio-fönster** i Chrome och välj spelfönstret under **Fönster**. Tillåt skärminspelning för Chrome i macOS om du vill dela fönstret. Ljudet kommer från redigeraren. Ingen mikrofon används.
4. Gå tillbaka till Studio. Tryck **R** eller klicka på starttexten. Ändra inte fönstrets storlek. Den turkosa rutan markerar ytan som ska klippas ut. Låt hela tagningen gå klart.
5. Vid **KLAR** är kameran färdig. Gå tillbaka till Chrome. Om inspelningen pågår, klicka på **Avsluta och klipp**. Vänta tills du kan spela upp resultatet och välj **Spara MP4**. Spela upp med ljud innan du lägger upp filmen. Den färdiga filen heter **Spear-an-Egg-TikTok.mp4**.
6. Stoppa Play med den röda fyrkanten i Studio. Stäng filmkopian utan att spara. För en ny tagning, ladda om redigeraren och starta Play på nytt.

Har du redan spelat in med **⌘⇧5** kan du använda **Öppna inspelning** i Chrome och välja MOV-filen. Vid manuell inspelning ska hela spelytan synas från före R till KLAR. Avsluta med **⌃⌘Esc**. Saknas en film efter KLAR startade sannolikt bara kameran. Starta skärminspelning innan du trycker R nästa gång.

## Så är filmen gjord

Kameran körs i Studio på kartan från TEST 12. Spjutsekvensen är iscensatt lokalt med spelets SpearAnimations, SpearFlight och ThrowMath. Om spjutet saknas filmar kameran banan. Eternal Winter, Ocean Sovereign och The Astral Emperor visas som separata närbilder med spelets modeller och animationer. De är inte ett utlovat utfall av ett kast. I FILM 02 krävs ingen bekräftelse från kastservern. Kameran anropar inga köp och delar inte ut några djur.

Redigeraren körs på datorn. Den hittar startsignalen, beskär till stående bild och sätter engelsk text samt originalspåret **One More Throw** i takt med kameran. Spåret har elektroniska trummor, syntbas och korta syntetiska röstfraser i 128 BPM. Originalinspelningens ljud utelämnas. Endast lokala filer skapas. Vänta med att stänga sidan tills du har sparat resultatet.

## Verifiering och återbygge

Från repots rot, med Lune, Python 3, zstandard och lz4 i en virtuell miljö samt Node och npm installerade.

```sh
PYTHONPATH=. .venv/bin/python media/StudioCapture/build.py
lune run media/StudioCapture/verify.luau
cd media/StudioCapture
npm ci --ignore-scripts
python3 bundle.py
python3 test_editor.py
```

Bygget kontrollerar hash för TEST 12 och bevarar alla block utom två skriptkällor. I filmkopian ersätts Studio-märket av kameran. ServerMain döljer introduktionen i den tillfälliga Studio-profilen. Spelets köp, kartgeometri och kastmoduler är oförändrade. Ändringarna är inte del av Rojo-projektet.

Redigerartestet använder Python Playwright, Chromium och FFmpeg med ffprobe. Det kontrollerar ett testklipp och en simulerad fönsterström, 450 bildrutor H.264 med AAC-ljud i 1080 × 1920. Kameran behöver granskas i Roblox Studio på Mac. För att återskapa ljudet kan man köra `python3 track.py` med numpy, scipy och FFmpeg med flite. Typsnittet Lilita One har SIL Open Font License och mp4-muxer har MIT-licens. Båda licenstexterna är inkluderade i den paketerade HTML-filen.
