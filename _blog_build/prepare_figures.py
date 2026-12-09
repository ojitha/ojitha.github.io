"""Prepare figure filenames and captions in a temporary notebook for nbconvert."""

import json
import re
import sys
from pathlib import Path


def prepare(notebook):
    previous = None
    labels = set()
    for cell in notebook["cells"]:
        if cell["cell_type"] == "markdown":
            source = "".join(cell["source"])
            first, _, rest = source.partition("\n")
            figure = re.fullmatch(r'\{:\s+#(fig-[\w-]+)(?:\s+caption="([^"]*)")?\s*\}', first.strip())
            if figure and previous and previous["cell_type"] == "code":
                images = [
                    output for output in previous["outputs"]
                    if {"image/png", "image/jpeg", "image/svg+xml"} & output.get("data", {}).keys()
                ]
                label = figure[1]
                if images and (len(images) != 1 or label in labels):
                    raise ValueError(f"{label} needs a unique ID and exactly one image output in the preceding cell")
                if images:
                    labels.add(label)
                    metadata = images[0]["metadata"]
                    metadata.update(filename=label, figure_attributes=first.strip())
                    if figure[2]:
                        metadata["figure_alt"] = re.sub(r'([\\\[\]])', r'\\\1', figure[2])
                    cell["source"] = rest
        previous = cell


def attach_block_attributes(markdown):
    lines = []
    fence = ""
    previous_kind = ""
    previous_end = 0
    for line in markdown.splitlines(keepends=True):
        content = line.rstrip("\r\n")
        if not content.strip():
            lines.append(line)
            continue

        kind = ""
        if fence:
            if re.fullmatch(r" {0,3}" + fence[0] + "{%d,}[ \t]*" % len(fence), content):
                fence = ""
                kind = "closing"
        elif match := re.fullmatch(r" {0,3}(`{3,}|~{3,})(.*)", content):
            fence = match[1]
            kind = "opening"
        elif re.fullmatch(r" {0,3}\{:\s+#(?:fig|lst)-[\w-]+(?:\s+[^}]*)?\}[ \t]*", content):
            kind = "attributes"
        elif re.fullmatch(r" {0,3}\{:\s+#tbl-[\w-]+(?:\s+[^}]*)?\}[ \t]*", content):
            kind = "table_attributes"
        elif "|" in content:
            kind = "table_row"

        if (previous_kind, kind) in {("closing", "attributes"), ("attributes", "opening"), ("table_row", "table_attributes")}:
            del lines[previous_end:]
        lines.append(line)
        previous_kind = kind
        previous_end = len(lines)
    return "".join(lines)


if __name__ == "__main__":
    if sys.argv[1] == "--markdown":
        sys.stdout.write(attach_block_attributes(Path(sys.argv[2]).read_text()))
    else:
        notebook = json.loads(Path(sys.argv[1]).read_text())
        prepare(notebook)
        Path(sys.argv[2]).write_text(json.dumps(notebook))
