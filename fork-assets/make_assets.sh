#!/bin/bash
# Erzeugt Logo-Dateien aus den SVGs und schreibt sie in die Android-Ressourcen.
set -e
cd "$(dirname "$0")"
R=../app/src/main/res
inner=$(sed -e 's/^<svg[^>]*>//' -e 's/<\/svg>$//' fg.svg)
declare -A FG=( [mdpi]=108 [hdpi]=162 [xhdpi]=216 [xxhdpi]=324 [xxxhdpi]=432 )
declare -A IC=( [mdpi]=48 [hdpi]=72 [xhdpi]=96 [xxhdpi]=144 [xxxhdpi]=192 )
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  f=${FG[$d]}; i=${IC[$d]}
  rsvg-convert -w $f -h $f fg.svg -o t_fg.png
  rsvg-convert -w $f -h $f bg.svg -o t_bg.png
  convert t_fg.png -define webp:lossless=true $R/mipmap-$d/ic_launcher_foreground.webp
  convert t_bg.png -define webp:lossless=true $R/mipmap-$d/ic_launcher_background.webp
  convert t_bg.png t_fg.png -composite -gravity center -crop 72%x72%+0+0 +repage -resize ${i}x${i} t_sq.png
  convert t_sq.png -define webp:lossless=true $R/mipmap-$d/ic_launcher.webp
  convert t_sq.png \( -size ${i}x${i} xc:none -fill white -draw "circle $((i/2)),$((i/2)) $((i/2)),0" \) -compose DstIn -composite -define webp:lossless=true $R/mipmap-$d/ic_launcher_round.webp
done
cat > banner.svg <<EOT
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="180" viewBox="0 0 320 180"><defs><radialGradient id="bgx" cx="0.3" cy="0.4" r="0.9"><stop offset="0" stop-color="#3a2a6e"/><stop offset="1" stop-color="#0d0a24"/></radialGradient></defs><rect width="320" height="180" fill="url(#bgx)"/><svg x="22" y="22" width="136" height="136" viewBox="0 0 108 108">$inner</svg><text x="164" y="100" font-family="DejaVu Sans, Arial, sans-serif" font-weight="bold" font-size="38" fill="#ffffff" letter-spacing="1">DUNE</text></svg>
EOT
rsvg-convert banner.svg -o $R/drawable/app_banner.png
cat > logo.svg <<EOT
<svg xmlns="http://www.w3.org/2000/svg" width="1350" height="900" viewBox="0 0 1350 900"><svg x="75" y="150" width="600" height="600" viewBox="0 0 108 108">$inner</svg><text x="690" y="505" font-family="DejaVu Sans, Arial, sans-serif" font-weight="bold" font-size="160" fill="#ffffff" letter-spacing="4">DUNE</text></svg>
EOT
rsvg-convert logo.svg -o $R/drawable/app_logo.png
sed -i '/android:tint="#FFFFFF"/d' $R/drawable/tv_banner_fire_tv.xml
