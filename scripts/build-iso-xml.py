#!/usr/bin/env python
import argparse
import os
import pathlib

NAME_ORDERS = {
    "system.cnf": 0,
    "main.exe": 1,
}


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--name", "-n", required=True)
    parser.add_argument("--iso-dir", "-i", required=True)
    parser.add_argument("--output", "-o", required=True)
    args = parser.parse_args()
    xml = generate_xml(args.name, pathlib.Path(args.iso_dir))
    with open(args.output, "w") as f:
        f.write(xml)
    pass


def generate_xml(name: str, iso_dir: pathlib.Path) -> str:
    tree = generate_tree(iso_dir)
    return f"""
<?xml version="1.0" encoding="UTF-8"?>
<iso_project>
    <track type="data" xa_edc="true" new_type="false">
        <identifiers system="PLAYSTATION" application="PLAYSTATION" volume="{name.upper()}" />
        <directory_tree>
{"\n".join(tree)}
        </directory_tree>
    </track>
</iso_project>
"""


def generate_tree(root: pathlib.Path, indent: int = 0, subdir: str = ".") -> list[str]:
    entries: list[str] = []
    for entry in os.scandir(root / subdir):
        outname = entry.name.upper()
        if subdir == ".":
            name = entry.name
        else:
            name = f"{subdir}/{entry.name}"
        order = ""
        if name in NAME_ORDERS:
            order = f' order="{NAME_ORDERS[name]}"'
        space = " " * ((indent + 3) * 4)
        if entry.is_file():
            entries.append(
                f'{space}<file name="{outname}" source="{root}/{name}"{order} />'
            )
        elif entry.is_dir():
            entries.append(f'{space}<dir name="{outname}">')
            entries.extend(generate_tree(root, indent + 1, name))
            entries.append(f"{space}</dir>")
    return entries


if __name__ == "__main__":
    main()
