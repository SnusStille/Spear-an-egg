"""Offline video tests with deterministic fixtures. No account or real screen access."""
import functools
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from threading import Thread
from playwright.sync_api import sync_playwright

HERE=Path(__file__).parent.resolve()
def test(page, directory, url, method):
    page.goto(url)
    if method=="file":
        page.set_input_files("#file",str(directory/"window.mov"))
    else:
        # Exercise the actual MediaRecorder and automatic stop using generated frames.
        page.evaluate("""() => {
          const canvas = document.createElement('canvas'), c = canvas.getContext('2d');
          canvas.width = 900; canvas.height = 600;
          const source = canvas.captureStream(30);
          const track = source.getVideoTracks()[0], info = track.getSettings();
          Object.defineProperty(track,'getSettings',{value:()=>({...info, displaySurface:'window'})});
          navigator.mediaDevices.getDisplayMedia = async () => source;
          let start = performance.now();
          function paint(){
            const t = (performance.now()-start)/1000;
            c.fillStyle='#090c18'; c.fillRect(0,0,900,600);
            if(t>.4){
              c.fillStyle=t<2.1?'#00ffcc':'hsl('+Math.floor(t*40)+',66%,40%)';
              c.fillRect(315,60,270,480);
            }
            if(t<22)requestAnimationFrame(paint);
          }
          paint();
        }""")
        page.locator('#share').click()
    page.wait_for_function("""() => !document.getElementById('save').hidden ||
                    document.getElementById('status').dataset.error==='true'""", timeout=240000)
    assert page.locator('#save').is_visible(), page.locator('#status').inner_text()
    with page.expect_download() as save:
        page.locator('#save').click()
    out = directory/(method+".mp4")
    save.value.save_as(out)
    info = json.loads(subprocess.check_output(
        ['ffprobe','-v','error','-show_streams','-of','json',str(out)]))
    video,audio=info['streams']
    assert video['codec_name']=='h264' and audio['codec_name']=='aac'
    assert (video['width'],video['height'],video['nb_frames'])==(1080,1920,'450')
    assert all(abs(float(item['duration'])-15)<.03 for item in (video,audio))
    print("PASS",method,"H.264 + AAC, 450 frames, 1080x1920, 15 s",flush=True)

def main():
    with tempfile.TemporaryDirectory() as td, sync_playwright() as s:
        directory=Path(td)
        subprocess.run([sys.executable,str(HERE/'bundle.py'),str(directory/'index.html')],check=True)
        subprocess.run(['ffmpeg','-loglevel','error','-f','lavfi','-i','testsrc2=s=1280x800:r=30:d=18.6',
             '-vf', "drawbox=x=0:y=0:w=1280:h=800:color=0x090c18:t=fill:enable='lt(t,2.1)',"
                    "drawbox=x=450:y=105:w=360:h=640:color=0x00ffcc:t=fill:enable='between(t,0.47,2.09)'",
             '-pix_fmt','yuv420p','-g','60','-c:v','libx264','-preset','ultrafast','-an',str(directory/'window.mov')],check=True)
        handler=functools.partial(SimpleHTTPRequestHandler,directory=td)
        with ThreadingHTTPServer(('127.0.0.1',0),handler) as server:
            Thread(target=server.serve_forever,daemon=True).start()
            browser=s.chromium.launch(executable_path=shutil.which("chromium"))
            try:
                for method in ('file','stream'):
                    page=browser.new_page(accept_downloads=True)
                    test(page,directory,f'http://127.0.0.1:{server.server_port}/',method)
                    page.close()
            finally:
                browser.close()
                server.shutdown()
if __name__=='__main__':
    main()
