#!/bin/sh
# Packs ./vicinae, ./share and wgpu-native into one AppImage. Needs patchelf and appimagetool
# (set APPIMAGETOOL to its path). Everything else comes from the desktop it runs on.
set -eu
cd "$(dirname "$0")/.."
wgpu=${WGPU_LIB:-/usr/local/lib/libwgpu_native.so}
tool=${APPIMAGETOOL:-appimagetool}
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT

mkdir -p "$dir/usr/bin" "$dir/usr/lib" "$dir/usr/share"
install -m755 vicinae "$dir/usr/bin/vicinae"
install -m644 "$wgpu" "$dir/usr/lib/libwgpu_native.so"
cp -r share "$dir/usr/share/vicinae-blood"
# A run path rather than LD_LIBRARY_PATH, which the apps it launches would inherit.
patchelf --set-rpath '$ORIGIN/../lib' "$dir/usr/bin/vicinae"

cp ../extra/vicinae.png "$dir/vicinae-blood.png"
cat > "$dir/vicinae-blood.desktop" <<'D'
[Desktop Entry]
Type=Application
Name=Vicinae (Blood)
Comment=Launcher for KDE Plasma on Wayland
Exec=vicinae server
Icon=vicinae-blood
Categories=Utility;
D
cat > "$dir/AppRun" <<'A'
#!/bin/sh
here=$(dirname "$(readlink -f "$0")")
# Launched apps inherit the environment, and some misread these.
unset ARGV0 APPDIR APPIMAGE OWD
exec "$here/usr/bin/vicinae" "$@"
A
chmod 755 "$dir/AppRun"
# mktemp makes the folder private, and the image keeps its modes.
chmod -R a+rX "$dir"
ARCH=x86_64 "$tool" --no-appstream ${RUNTIME:+--runtime-file "$RUNTIME"} "$dir" vicinae-blood-x86_64.AppImage
