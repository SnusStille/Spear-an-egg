# Giant Egg Rescue

A 16-second vertical animation for Spear an Egg! at 1080 × 1920 and 30 fps. The game supplies Cinder Kite, Aurora Fawn and the vault. The camera, joint animation, shell, spear, effects, scenery and display plinths were created for this trailer. The film is a promotional animation. The [downloadable MP4](../../releases/TEST-11/Spear-an-Egg-Stilledev-Rescue-TikTok.mp4) includes an original electronic score with synchronized impacts and hatching sounds.

## Rebuild

Use Lune 0.11.2, Python 3 with numpy, scipy and moderngl, OpenGL 3.3 with EGL, Node 24, npm and FFmpeg with libx264. Run from the repository root.

```sh
lune run media/TEST-11/export.luau media/TEST-11/models.json
cd media/TEST-11
npm ci
mkdir -p public out
cp node_modules/@fontsource/lilita-one/files/lilita-one-latin-400-normal.woff2 public/
MSAA=4 python3 film.py film
ffmpeg -v error -y -i public/video.mp4 -t 2 -c copy public/first.mp4
python3 score.py
npm run render
ffmpeg -v error -y -i out/Rescue.mp4 -c copy -movflags +faststart out/TikTok.mp4
```

The two-second hook can be replaced separately. Run `npx remotion studio index.jsx` for the text and shot timeline. Camera moves and joint timing are computed in `world.py`. Change those there and rerender the video plates when needed. The Lilita One typeface is distributed by Fontsource under its included SIL Open Font License. Check Remotion's license for your team before rendering.
