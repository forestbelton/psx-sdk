#!/usr/bin/env python

import argparse
import tempfile
import pathlib
import subprocess

from scripts import psylib

AR = "xcc/bin/mipsel-none-elf-ar"
PSYQ_OBJ_PARSER = "psyq-obj-parser"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output-dir", default=".")
    parser.add_argument("libfiles", nargs="+")
    args = parser.parse_args()
    for libfile in args.libfiles:
        convert_library(libfile, args.output_dir)


def convert_library(libfile: str, output_dir: str) -> None:
    assert libfile.lower().endswith(".lib")
    arfile = pathlib.Path(output_dir) / (
        pathlib.Path(libfile).name.replace(".LIB", ".a").replace(".lib", ".a")
    )
    with tempfile.TemporaryDirectory() as tmpdir:
        with open(libfile, "rb") as libf:
            library = psylib.PsyQLibrary.decode(libf)
        obj_names: list[str] = []
        for module in library.modules:
            obj_name = convert_module(module, tmpdir)
            obj_names.append(obj_name)
        subprocess.run([AR, "rcs", arfile, *obj_names], capture_output=True, check=True)


# TODO: Drop dependency on psyq-obj-parser which has a nontrivial build process
#       and requires a large checkout. This should be replaced by a native
#       Python solution similar to how the `psylib` module recreates PSYLIB.EXE
#       behavior.
def convert_module(module: psylib.PsyQModule, tmpdir: str) -> str:
    psyq_obj_name = f"{tmpdir}/{module.name}.OBJ"
    obj_name = f"{tmpdir}/{module.name}.o"
    with open(psyq_obj_name, "wb") as f:
        f.write(module.data)
    subprocess.run(
        [PSYQ_OBJ_PARSER, psyq_obj_name, "-o", obj_name],
        capture_output=True,
        check=True,
    )
    return obj_name


if __name__ == "__main__":
    main()
