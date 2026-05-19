#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SCENIC_DIR="$ROOT_DIR/Resources/Scenic"
USER_AGENT="HomelandWidgetAssetDownloader/1.0 (https://commons.wikimedia.org)"

mkdir -p "$SCENIC_DIR"

SCENES=(
  taishan_sunrise
  huangshan_clouds
  guilin_river
  yangtze_gorge
  snow_mountain_lake
  zhangjiajie_forest
  mount_emei
  mount_hua
  wuyi_mist
  west_lake
  tiananmen
  temple_of_heaven
  forbidden_city_roof
  great_wall
  summer_palace_bridge
  potala_palace
  leshan_buddha
  mogao_caves
  terracotta_army
  chengde_resort
)

commons_title_for_scene() {
  case "$1" in
    taishan_sunrise) printf '%s\n' 'File:泰山日出 - Sunrise at Mount Taishan - 2012.07 - panoramio.jpg' ;;
    huangshan_clouds) printf '%s\n' 'File:Huangshan, China (YELLOW MOUNTAIN-LANDSCAPE) XI (1071940502).jpg' ;;
    guilin_river) printf '%s\n' 'File:Li River cruise from Guilin to Yangshuo.JPG' ;;
    yangtze_gorge) printf '%s\n' 'File:Qutang Gorge on Changjiang.jpg' ;;
    snow_mountain_lake) printf '%s\n' 'File:Gutman Karakul lake.jpg' ;;
    zhangjiajie_forest) printf '%s\n' 'File:Zhangjiajie National Forest Park.jpg' ;;
    mount_emei) printf '%s\n' 'File:Golden Summit, Mount Emei, China, August 2016.jpg' ;;
    mount_hua) printf '%s\n' 'File:Hua Shan.jpg' ;;
    wuyi_mist) printf '%s\n' 'File:雾中武夷 - Mt. Wuyi in Mist - 2015.11 - panoramio.jpg' ;;
    west_lake) printf '%s\n' 'File:West Lake, Hangzhou (Nine-turn bridge).jpg' ;;
    tiananmen) printf '%s\n' 'File:Tiananmen Square.pic.jpg' ;;
    temple_of_heaven) printf '%s\n' 'File:Beijing Temple Of Heaven (5836552).jpeg' ;;
    forbidden_city_roof) printf '%s\n' 'File:Manchu Forbidden City Roof Figures.jpg' ;;
    great_wall) printf '%s\n' 'File:Great Wall of China July 2006.JPG' ;;
    summer_palace_bridge) printf '%s\n' 'File:2014.08.27.131641 Kunming Hu 17-Arch Bridge Foxiang Ge Summer Palace Beijing.jpg' ;;
    potala_palace) printf '%s\n' 'File:Potala.jpg' ;;
    leshan_buddha) printf '%s\n' 'File:China - Leshan 20 - Giant Buddha (135959098).jpg' ;;
    mogao_caves) printf '%s\n' 'File:Mogao Caves Dunhuang Gansu China 敦煌 莫高窟 - panoramio.jpg' ;;
    terracotta_army) printf '%s\n' 'File:Xian, Terracotta Army (6170329474).jpg' ;;
    chengde_resort) printf '%s\n' 'File:Chengde Mountain Resort 21.jpg' ;;
    *) return 1 ;;
  esac
}

curl_with_fallback_proxy() {
  if curl -sS --retry 3 --connect-timeout 12 --max-time 60 -A "$USER_AGENT" "$@"; then
    return 0
  fi

  if [ -z "${https_proxy:-}" ] && [ -z "${HTTPS_PROXY:-}" ]; then
    HTTPS_PROXY=http://127.0.0.1:7897 \
    HTTP_PROXY=http://127.0.0.1:7897 \
    ALL_PROXY=socks5://127.0.0.1:7897 \
      curl -sS --retry 2 --connect-timeout 6 --max-time 60 -A "$USER_AGENT" "$@"
    return $?
  fi

  return 1
}

resolve_image_url() {
  local title="$1"

  curl_with_fallback_proxy -fsSLG 'https://commons.wikimedia.org/w/api.php' \
    --data-urlencode 'action=query' \
    --data-urlencode 'format=json' \
    --data-urlencode 'prop=imageinfo' \
    --data-urlencode 'iiprop=url' \
    --data-urlencode 'iiurlwidth=1800' \
    --data-urlencode "titles=$title" \
    | python3 -c 'import json, sys
data = json.load(sys.stdin)
pages = data.get("query", {}).get("pages", {})
for page in pages.values():
    infos = page.get("imageinfo") or []
    if infos:
        print(infos[0].get("thumburl") or infos[0].get("url") or "")
        break'
}

download_scene() {
  local scene="$1"
  local title
  local output="$SCENIC_DIR/$scene.jpg"
  local tmp="$output.download"
  local image_url

  title="$(commons_title_for_scene "$scene")"
  image_url="$(resolve_image_url "$title")"
  if [ -z "$image_url" ]; then
    echo "Skipping $scene: no image URL resolved for $title" >&2
    return 1
  fi

  if curl_with_fallback_proxy -fL -o "$tmp" "$image_url"; then
    mv "$tmp" "$output"
    echo "Downloaded $scene -> $output"
    return 0
  fi

  rm -f "$tmp"
  echo "Skipping $scene: download failed for $image_url" >&2
  return 1
}

failures=0
for scene in "${SCENES[@]}"; do
  if ! download_scene "$scene"; then
    failures=$((failures + 1))
  fi
done

if [ "$failures" -gt 0 ]; then
  echo "Completed with $failures scenic download failure(s). Existing generated fallback backgrounds remain usable." >&2
fi
