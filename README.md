# psx-idk
An untitled, incomplete PSX game. Human written.

## Table of Contents
- [psx-idk](#psx-idk)
  - [Table of Contents](#table-of-contents)
  - [Setup](#setup)
    - [Toolchain Dependencies](#toolchain-dependencies)
      - [Debian-based](#debian-based)
      - [Fedora](#fedora)
    - [Toolchain](#toolchain)
  - [Build](#build)

## Setup
### Toolchain Dependencies
#### Debian-based
```
$ sudo apt -y install \
    build-essential \
    bison \
    flex \
    libgmp3-dev \
    libmpc-dev \
    libmpfr-dev \
    texinfo \
    libisl-dev
```

#### Fedora
```
$ sudo dnf -y install \
    gcc \
    gcc-g++ \
    make \
    bison \
    flex \
    gmp-devel \
    libmpc-devel \
    mpfr-devel \
    texinfo \
    libisl-devel
```

### Toolchain
```
$ ./scripts/xcc.sh
```

## Build
```
$ make
```

Once successfully built, the `.bin` and `.cue` files will be inside of the `build/` directory.
