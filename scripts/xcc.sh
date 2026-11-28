#!/bin/bash
set -euo pipefail

BINUTILS_VERSION=2.47
GCC_VERSION=13.5.0

BINUTILS_URL="https://ftp.gnu.org/gnu/binutils/binutils-$BINUTILS_VERSION.tar.gz"
GCC_URL="https://ftp.gnu.org/gnu/gcc/gcc-$GCC_VERSION/gcc-$GCC_VERSION.tar.gz"

BINUTILS_GZ="${BINUTILS_URL##*/}"
GCC_GZ="${GCC_URL##*/}"

NPROC=$(nproc)

SCRIPT_DIR=$(cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd)
SCRATCH_DIR=$(realpath "$SCRIPT_DIR/../scratch")
XCC_DIR=$(realpath "$SCRIPT_DIR/../xcc")

mkdir -p "$SCRATCH_DIR"

rm -rf "$XCC_DIR"
mkdir -p "$XCC_DIR"

if [ ! -d "$SCRATCH_DIR/binutils-$BINUTILS_VERSION" ]; then
    if [ ! -f "$SCRATCH_DIR/$BINUTILS_GZ" ]; then
        curl -s -o "$SCRATCH_DIR/$BINUTILS_GZ" "$BINUTILS_URL"
    fi
    tar xzf "$SCRATCH_DIR/$BINUTILS_GZ" -C "$SCRATCH_DIR"
fi

if [ ! -d "$SCRATCH_DIR/gcc-$GCC_VERSION" ]; then
    if [ ! -f "$SCRATCH_DIR/$GCC_GZ" ]; then
        curl -s -o "$SCRATCH_DIR/$GCC_GZ" "$GCC_URL"
    fi
    tar xzf "$SCRATCH_DIR/$GCC_GZ" -C "$SCRATCH_DIR"
fi

rm -rf "$SCRATCH_DIR/binutils-build"
mkdir -p "$SCRATCH_DIR/binutils-build"
cd "$SCRATCH_DIR/binutils-build"

"../binutils-$BINUTILS_VERSION/configure" \
    "--prefix=$XCC_DIR" \
    --target=mipsel-none-elf \
    --with-arch=r3000 \
    --with-tune=r3000 \
    --with-float=soft \
    --disable-nls \
    --disable-werror \
    --disable-libssp \
    --disable-multilib
make "-j$NPROC"
make install

# gcc
rm -rf "$SCRATCH_DIR/gcc-build"
mkdir -p "$SCRATCH_DIR/gcc-build"
cd "$SCRATCH_DIR/gcc-build"

"../gcc-$GCC_VERSION/configure" \
    "--prefix=$XCC_DIR" \
    --target=mipsel-none-elf \
    --with-arch=r3000 \
    --with-tune=r3000 \
    --with-float=soft \
    --disable-nls \
    --disable-werror \
    --disable-libssp \
    --disable-multilib \
    --disable-threads \
    --disable-shared \
    --enable-languages=c \
    --without-headers
make "-j$NPROC" all-gcc
make "-j$NPROC" all-target-libgcc
make install-gcc install-target-libgcc
