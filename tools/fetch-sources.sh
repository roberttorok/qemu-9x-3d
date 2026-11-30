#!/usr/bin/env bash
# fetch-sources.sh: README.md step 1.2 (QEMU, SharedGL, OpenGLide with our patches, and the
# Windows 98 drivers), for CI and for a fresh checkout. Skips what is already there.
set -euo pipefail
cd "$(dirname "$0")/.."

QEMU_VER=11.0.1
if [ ! -d qemu-$QEMU_VER ]; then
  [ -f qemu-$QEMU_VER.tar.xz ] || curl -fL -o qemu-$QEMU_VER.tar.xz https://download.qemu.org/qemu-$QEMU_VER.tar.xz
  # On Windows tar reports "Cannot create symlink" for a few files: harmless (README.md 1.2).
  tar xf qemu-$QEMU_VER.tar.xz || [ -f qemu-$QEMU_VER/configure ]
  (cd qemu-$QEMU_VER && patch -p1 < ../patches/qemu/qemu-all.patch)
fi
[ -d sharedgl ] || git clone -b windows-support https://github.com/roberttorok/sharedgl.git
if [ ! -d openglide ]; then
  git clone https://github.com/voyageur/openglide.git
  (cd openglide && git checkout ad9a3dd && git apply ../patches/openglide/openglide-win98.patch)
fi

[ -f vmdisp9x-1.2025.0.119b-driver-2d.zip ] ||
  curl -fL -O https://github.com/JHRobotics/vmdisp9x/releases/download/v1.2025.0.119/vmdisp9x-1.2025.0.119b-driver-2d.zip
[ -f qemouse.zip ] || curl -fL -O https://github.com/qemus/qemouse/releases/download/v1.03/qemouse.zip
# The patcher9x boot floppy (README.md step 3.1): it goes into the prebuilt ZIPs as it is.
[ -f patcher9x-0.9.91-boot.ima ] ||
  curl -fL -O https://github.com/JHRobotics/patcher9x/releases/download/v0.9.91/patcher9x-0.9.91-boot.ima
sha256sum -c guest/drivers.sha256
unzip -oq vmdisp9x-1.2025.0.119b-driver-2d.zip -d guest/vmdisp9x
unzip -oq qemouse.zip -d guest/qemouse
