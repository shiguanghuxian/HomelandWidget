#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OFFICIAL_DIR="$ROOT_DIR/Resources/Official"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$OFFICIAL_DIR"

download() {
  local url="$1"
  local output="$2"
  curl -fL --retry 3 -A 'Mozilla/5.0' -o "$output" "$url"
}

download 'https://www.gov.cn/guoqing/20201231/guoqi.zip' "$TMP_DIR/guoqi.zip"
download 'https://www.gov.cn/guoqing/guohui/guohui.zip' "$TMP_DIR/guohui.zip"

python3 - "$TMP_DIR/guoqi.zip" "$OFFICIAL_DIR/national_flag.png" <<'PY'
import sys, zipfile
archive, output = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(archive) as zf:
    pngs = [item for item in zf.infolist() if item.filename.lower().endswith(".png")]
    largest = max(pngs, key=lambda item: item.file_size)
    with zf.open(largest) as source, open(output, "wb") as target:
        target.write(source.read())
PY

python3 - "$TMP_DIR/guohui.zip" "$OFFICIAL_DIR/national_emblem.png" <<'PY'
import sys, zipfile
archive, output = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(archive) as zf:
    pngs = [item for item in zf.infolist() if item.filename.lower().endswith(".png")]
    largest = max(pngs, key=lambda item: item.file_size)
    with zf.open(largest) as source, open(output, "wb") as target:
        target.write(source.read())
PY

download 'https://p1.img.cctvpic.com/photoworkspace/contentimg/2021/07/09/2021070916115966065.png' "$OFFICIAL_DIR/party_flag.png"
download 'https://p3.img.cctvpic.com/photoworkspace/contentimg/2021/07/09/2021070916203367656.png' "$OFFICIAL_DIR/party_emblem.png"
download 'https://cdn.k618img.cn/61gqt/zqhg/201703/P020250313617581628982.png' "$OFFICIAL_DIR/young_pioneers_flag.png"
download 'https://cdn.k618img.cn/61gqt/zqhg/201703/P020250409360649750179.png' "$OFFICIAL_DIR/young_pioneers_emblem.png"
download 'https://cdn.k618img.cn/61gqt/bzbs/202209/W020220922419719968723.jpg' "$OFFICIAL_DIR/red_scarf.jpg"
