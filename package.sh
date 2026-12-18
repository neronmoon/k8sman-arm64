#!/usr/bin/env bash
# Упаковывает бандл `flutter build linux --release` (k8sman + k8sman-server рядом) для arm64:
#   <out>/k8sman-<version>-linux-arm64.tar.gz   распаковать куда угодно, запускать ./k8sman
#                                               (./install.sh добавит ярлык в меню, без root)
#   <out>/k8sman_<version>_arm64.deb            /opt/k8sman + /usr/bin/k8sman
# Ярлык, иконка и install.sh берутся из upstream/packaging/linux.
# Usage: package.sh <version> <bundle dir> <out dir>
set -euo pipefail
version=$1 bundle=$2 out=$3
src=$(cd "$(dirname "$0")/upstream/packaging/linux" && pwd)
mkdir -p "$out"; out=$(cd "$out" && pwd)
test -x "$bundle/k8sman" && test -x "$bundle/k8sman-server"
file "$bundle/k8sman" "$bundle/k8sman-server" | tee /dev/stderr | grep -q aarch64
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT

mkdir "$work/k8sman"
cp -a "$bundle/." "$work/k8sman/"
cp "$src/k8sman.png" "$src/install.sh" "$work/k8sman/"
cp "$src/k8sman.desktop" "$work/k8sman/k8sman.desktop.in"
tar -C "$work" -czf "$out/k8sman-$version-linux-arm64.tar.gz" k8sman

deb_version=${version/-/\~}
root="$work/deb"
mkdir -p "$root/DEBIAN" "$root/opt/k8sman" "$root/usr/bin" \
  "$root/usr/share/applications" "$root/usr/share/icons/hicolor/256x256/apps"
cp -a "$bundle/." "$root/opt/k8sman/"
ln -s /opt/k8sman/k8sman "$root/usr/bin/k8sman"
cp "$src/k8sman.png" "$root/usr/share/icons/hicolor/256x256/apps/k8sman.png"
sed -e 's|@EXEC@|/opt/k8sman/k8sman|' -e 's|@ICON@|k8sman|' "$src/k8sman.desktop" > "$root/usr/share/applications/k8sman.desktop"
size=$(du -sk "$root" | cut -f1)
cat > "$root/DEBIAN/control" <<CONTROL
Package: k8sman
Version: $deb_version
Section: devel
Priority: optional
Architecture: arm64
Depends: libgtk-3-0 | libgtk-3-0t64, libglib2.0-0 | libglib2.0-0t64, libstdc++6
Installed-Size: $size
Maintainer: The k8sman authors <https://github.com/matty234/k8sman>
Homepage: https://github.com/matty234/k8sman
Description: Native Kubernetes IDE (unofficial arm64 build)
 Browse and edit cluster resources with live tables, logs, terminals,
 port-forwards, metrics, Helm, Argo and RBAC tools. Uses your kubeconfig.
CONTROL
dpkg-deb --root-owner-group --build "$root" "$out/k8sman_${deb_version}_arm64.deb"
ls -la "$out"
