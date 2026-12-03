#!/usr/bin/env bash
# Collects the three plug-ins, the apps and the manual into dist/Tantri-<os>/<product>/
# usage: ci/package.sh <macOS|Windows|Linux> <build dir>
set -euo pipefail
OS="$1"; B="$2"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist/Tantri-$OS"
rm -rf "$OUT"; mkdir -p "$OUT"

art() {
    for d in "$B/${1}_artefacts/Release" "$B/${1}_artefacts"; do
        [ -d "$d/VST3" ] && { echo "$d"; return; }
    done
    echo "missing artefacts for $1" >&2; exit 1
}

product() {   # target "file name" folder
    local tgt="$1" file="$2" P="$OUT/$3" A
    A="$(art "$tgt")"
    mkdir -p "$P"
    cp -R "$A/VST3/$file.vst3" "$P/"
    # CLAP: the spatial plug-ins only
    [ -e "$A/CLAP/$file.clap" ] && cp -R "$A/CLAP/$file.clap" "$P/"
    case "$OS" in
        macOS)
            cp -R "$A/AU/$file.component" "$P/"
            [ -d "$A/Standalone/$file.app" ] && cp -R "$A/Standalone/$file.app" "$P/"
            for f in "$P"/*; do codesign --force --deep -s - "$f"; done ;;
        Windows)
            [ -f "$A/Standalone/$file.exe" ] && cp "$A/Standalone/$file.exe" "$P/" ;;
        Linux)
            [ -f "$A/Standalone/$file" ] && cp "$A/Standalone/$file" "$P/" ;;
    esac
    return 0
}

product Tantri "Tantri" "Tantri"
product TantriAkasha "Tantri Akasha" "Tantri Akasha"
product TantriAkashaFX "Tantri Akasha FX" "Tantri Akasha"
cp "$ROOT/docs/manual/Tantri Manual.pdf" "$ROOT/README.md" "$OUT/"
cat > "$OUT/INSTALL.txt" <<TXT
Tantri, Tantri Akasha, Tantri Akasha FX

macOS
  VST3 (.vst3)        -> ~/Library/Audio/Plug-Ins/VST3
  Audio Unit (.component) -> ~/Library/Audio/Plug-Ins/Components
  CLAP (.clap)        -> ~/Library/Audio/Plug-Ins/CLAP     (Tantri Akasha, Tantri Akasha FX)
  Apps (.app)         -> /Applications
  The builds are not notarised: if macOS refuses to open them, run
  xattr -dr com.apple.quarantine <the file>

Windows
  VST3 (.vst3)        -> C:\Program Files\Common Files\VST3
  CLAP (.clap)        -> C:\Program Files\Common Files\CLAP
  Apps (.exe)         -> anywhere

Linux
  VST3 (.vst3)        -> ~/.vst3
  CLAP (.clap)        -> ~/.clap
  Apps                -> anywhere (needs ALSA or JACK, X11, FreeType)

Tantri Akasha sends 7th-order Ambisonics (64 channels, ACN/SN3D) where the track has room
(VST3, CLAP); an Audio Unit opens at 3rd order (16), as far as Logic's Ambisonics go. The ORDER
knob starts at 7th and always uses the highest order that fits the channels it is given.
TXT

cd "$ROOT/dist"
case "$OS" in
    macOS)   ditto -c -k --keepParent "Tantri-$OS" "Tantri-$OS.zip" ;;
    Windows) 7z a -tzip -r "Tantri-$OS.zip" "Tantri-$OS" > /dev/null ;;
    Linux)   tar -czf "Tantri-$OS.tar.gz" "Tantri-$OS" ;;
esac
ls -la "$ROOT/dist"
