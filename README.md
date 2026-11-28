# psx-idk
An untitled, incomplete PSX game. Human written.

## Table of Contents
- [psx-idk](#psx-idk)
  - [Table of Contents](#table-of-contents)
  - [Setup](#setup)
    - [Compiler Dependencies](#compiler-dependencies)
      - [Debian-based](#debian-based)
      - [Fedora](#fedora)
    - [Compiler](#compiler)
    - [PSY-Q](#psy-q)
  - [Build](#build)

## Setup
### Compiler Dependencies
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

### Compiler
```
$ ./scripts/xcc.sh
```

### PSY-Q
Place a copy of a PSY-Q SDK (should have `LIB` and `INCLUDE` subdirectories) at `scratch/psyq`. Not included with project.

## Build
```
$ make
```

Once successfully built, the `.bin` and `.cue` files will be inside of the `build/` directory.
