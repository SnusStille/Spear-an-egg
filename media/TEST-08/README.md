# Spear an Egg! · Pet trailer

The vertical 12-second animation depicts four original interpretations of the game's pets. It uses procedural 3D geometry, a ModernGL render with soft shadows and bloom, original synthesized audio and Remotion timing for the titles. The animated artwork is separate from the Studio models.

Run these commands in this directory with Node, npm, FFmpeg with libx264, Python 3, NumPy, SciPy, ModernGL and an EGL driver supporting OpenGL 3.3.

```bash
npm ci
mkdir -p public
MSAA=4 python film.py film
python score.py
bash finish.sh
```

The output is `tiktok.mp4` (1080 × 1920, 30 fps), `review.jpg` and the separate `audio.wav` track. For a short lighting test, run `WIDTH=540 python film.py 1 4 7 9`. The titles use Lilita One from Fontsource under its included SIL Open Font License. Check the installed Remotion license for your operation.

For a separate Studio shoot with the original models, use [the recording guide](../../docs/TEST-08.md). The camera script stays outside the production Rojo tree.
