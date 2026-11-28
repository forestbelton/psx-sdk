#!/bin/bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd)

cp -r scratch/psyq/INCLUDE xcc
rm -rf xcc/include
mv xcc/INCLUDE xcc/include

rm -rf xcc/lib/*.a
PYTHONPATH=. "$SCRIPT_DIR/lib2ar.py" \
    --output-dir xcc/lib \
    scratch/psyq/LIB
