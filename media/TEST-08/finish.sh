set -eu
node overlays.cjs | ffmpeg -y -v error -i public/video.mp4 -f rawvideo -pix_fmt rgba -s 1080x1920 -r 30 -i pipe:0 -i audio.wav -filter_complex '[0:v][1:v]overlay=shortest=1:format=auto,format=yuv420p[out]' -map '[out]' -map 2:a -c:v libx264 -preset fast -crf 17 -threads 4 -movflags faststart -c:a aac -b:a 224k -metadata title="Spear an Egg! | Pet showcase" -metadata artist="Stilledev" tiktok.mp4
ffmpeg -v error -xerror -i tiktok.mp4 -filter:v 'select=eq(n\,27)+eq(n\,99)+eq(n\,173)+eq(n\,243)+eq(n\,320),scale=270:480,tile=5x1' -frames:v 1 -y review.jpg
