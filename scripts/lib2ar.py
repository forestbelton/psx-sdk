#!/usr/bin/env python

import argparse
import tempfile
import pathlib
import subprocess
from typing import Any

from scripts import psylib

AR = "xcc/bin/mipsel-none-elf-ar"
PSYQ_OBJ_PARSER = "psyq-obj-parser"


class ConversionError(Exception):
    def __init__(self, *args: Any, **kwargs: Any) -> None:
        super().__init__(*args, **kwargs)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output-dir", default=".")
    parser.add_argument("libfiles", nargs="+")
    args = parser.parse_args()
    libfiles: list[str] = args.libfiles
    first_libfile = pathlib.Path(args.libfiles[0])
    if len(args.libfiles) == 1 and first_libfile.is_dir():
        libfiles = list(
            str(file)
            for file in first_libfile.iterdir()
            if file.name.endswith(".LIB") or file.name.endswith(".lib")
        )
    for libfile in libfiles:
        try:
            convert_library(libfile, args.output_dir)
        except Exception as exc:
            raise ConversionError(f"could not convert '{libfile}'") from exc


def convert_library(libfile: str, output_dir: str) -> None:
    libpath = pathlib.Path(libfile)
    if not libpath.exists():
        raise ConversionError(f"'{libfile}' does not exist")
    if not libpath.is_file():
        raise ConversionError(f"'{libfile}' is not a file")
    if not libpath.name.lower().endswith(".lib"):
        raise ConversionError(f"'{libfile}' must be .LIB or .lib")
    arfile = pathlib.Path(output_dir) / libpath.name.lower().replace(".lib", ".a")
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
