#!/bin/sh
# Builds every release file in ~/.cache/releases/pendule-chaos/dist and writes the checksums into packaging/.
# ZIG=path/to/zig; APPIMAGE=dir holding mksquashfs and runtime-x86_64 adds the AppImage.
# The source archive is made from HEAD: commit the code first.
set -eu
cd "$(dirname "$0")/.."
v=$(sed -n 's/^#define VERSION "\(.*\)"/\1/p' pendule.c)
name=pendule-chaos
ZIG=${ZIG:-$(command -v zig)}
libc=$(dirname "$ZIG")/lib/libc
out=${XDG_CACHE_HOME:-$HOME/.cache}/releases/$name/dist
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
rm -rf "$out"
mkdir -p "$out"

git archive --format=tar --mtime=@315532800 --prefix="$name-$v/" 'HEAD^{tree}' | gzip -9n > "$out/$name-$v.tar.gz"
mkdir "$t/src"
tar xf "$out/$name-$v.tar.gz" -C "$t/src"
src=$t/src/$name-$v

flags="-O3 -std=c11 -s"
fixed="--sort=name --mtime=@315532800 --owner=0 --group=0 --numeric-owner"
for arch in x86_64 aarch64; do
    d=$t/$arch/$name-$v
    mkdir -p "$d"
    cpu=
    [ $arch = x86_64 ] && cpu=-mcpu=x86_64
    (cd "$src" && "$ZIG" cc -target $arch-linux-musl $cpu $flags -o "$d/pendule" pendule.c -lm -lpthread)
    cp "$src/LICENSE" "$src/README.md" "$src/README.fr.md" "$d/"
    { printf 'This program contains the musl C library.\n\n'; cat "$libc/musl/COPYRIGHT"; } > "$d/LICENSES-THIRD-PARTY.txt"
    tar $fixed -C "$t/$arch" -cf - "$name-$v" | gzip -9n > "$out/$name-$v-linux-$arch.tar.gz"
done

w=$t/windows
mkdir "$w"
(cd "$src" && "$ZIG" cc -target x86_64-windows-gnu -mcpu=x86_64 $flags -o "$w/pendule.exe" pendule.c -lpthread)
cp "$src/LICENSE" "$src/README.md" "$src/README.fr.md" "$w/"
{ printf 'This program contains the mingw-w64 runtime and winpthreads.\n\n'; cat "$libc/mingw/COPYING"
  if [ -f "$libc/mingw/winpthreads/COPYING" ]; then cat "$libc/mingw/winpthreads/COPYING"; fi; } > "$w/LICENSES-THIRD-PARTY.txt"
(cd "$w" && python3 -I -c 'import sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w") as z:
    for name in sys.argv[2:]:
        z.writestr(zipfile.ZipInfo(name), open(name, "rb").read(), zipfile.ZIP_DEFLATED)
' "$out/$name-$v-windows-x86_64.zip" LICENSE LICENSES-THIRD-PARTY.txt README.md README.fr.md pendule.exe)

if [ -n "${APPIMAGE:-}" ]; then
    a=$t/app
    mkdir -p "$a/usr/bin" "$a/usr/share/licenses/$name"
    cp "$t/x86_64/$name-$v/pendule" "$a/usr/bin/"
    cp "$t/x86_64/$name-$v/LICENSE" "$t/x86_64/$name-$v/LICENSES-THIRD-PARTY.txt" "$a/usr/share/licenses/$name/"
    cp packaging/appimage/pendule-chaos.desktop packaging/appimage/pendule-chaos.png "$a/"
    ln -s usr/bin/pendule "$a/AppRun"
    "$APPIMAGE/mksquashfs" "$a" "$t/app.squashfs" -root-owned -noappend -all-time 0 -mkfs-time 0 -comp zstd -no-progress > /dev/null
    cat "$APPIMAGE/runtime-x86_64" "$t/app.squashfs" > "$out/$name-$v-x86_64.AppImage"
    chmod +x "$out/$name-$v-x86_64.AppImage"
fi
(cd "$out" && sha256sum -- * > SHA256SUMS)

sum() { sha256sum "$out/$1" | cut -d' ' -f1; }
s=$(sum "$name-$v.tar.gz")
s512=$(sha512sum "$out/$name-$v.tar.gz" | cut -d' ' -f1)
win=$(sum "$name-$v-windows-x86_64.zip")
WIN=$(echo "$win" | tr a-f A-F)
cd packaging
sed -i "s/^sha256sums=.*/sha256sums=('$s')/" aur/PKGBUILD
sed -i "s/sha256 = \".*\";/sha256 = \"$s\";/" nix/default.nix
sed -i "s/^  sha256 \".*\"/  sha256 \"$s\"/" homebrew/pendule-chaos.rb
sed -i "s/^checksum=.*/checksum=$s/" void/template
sed -i "s|source-checksum: .*|source-checksum: sha256/$s|" snap/snapcraft.yaml
sed -i "s/^[0-9a-f]\{128\}  /$s512  /" alpine/APKBUILD
sed -i "s/\"hash\": \".*\"/\"hash\": \"$win\"/" scoop/pendule-chaos.json
sed -i "s/InstallerSha256: .*/InstallerSha256: $WIN/" winget/glime32.pendule-chaos.installer.yaml
sed -i "s/Checksum64     '.*'/Checksum64     '$win'/" chocolatey/tools/chocolateyinstall.ps1
(cd aur && makepkg --printsrcinfo > .SRCINFO)
ls -l "$out"
