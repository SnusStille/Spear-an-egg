"""Bundle the editor into one offline file. npm ci --ignore-scripts first."""
from base64 import b64encode
from pathlib import Path
import sys
here=Path(__file__).parent
mux=here/'node_modules/mp4-muxer'
font=here/'node_modules/@fontsource/lilita-one'
def encoded(path):
    return b64encode(path.read_bytes()).decode('ascii')
page=(here/'studio.html').read_text()
page=page.replace('@MUSIC@',encoded(here/'throw.aac'))
page=page.replace('@FONT@',encoded(font/'files/lilita-one-latin-400-normal.woff2'))
page=page.replace('@MUXER@',(mux/'build/mp4-muxer.js').read_text())
page=page.replace('@EDITOR@',(here/'editor.js').read_text())
page=page.replace('@LICENSES@','\n'.join((d/'LICENSE').read_text() for d in (font,mux)))
Path(sys.argv[1] if len(sys.argv)>1 else 'Stilledev-Film.html').write_text(page)
