"""Render the curated Hyperlinked function register as a standalone SVG."""

import json
from collections import Counter, defaultdict
from html import escape
from math import ceil
from pathlib import Path

DOCS = Path(__file__).resolve().parents[1] / "docs"
STATUS = {
    "cplusplus": "Реализация C++",
    "native": "Вызов EXE",
    "mixed": "Частичная реализация",
    "unverified": "Требует проверки",
}
GREEN, GREY = "#2ea043", "#6e7681"


def read_groups():
    register = json.loads((DOCS / "progress/functions.json").read_text(encoding="utf-8"))
    groups = defaultdict(list)
    seen = set()
    for entry in register["functions"]:
        address = int(entry["address"], 16)
        if address in seen or entry["status"] not in STATUS:
            raise ValueError(f"Duplicate address or unknown status at {address:#x}")
        seen.add(address)
        groups[entry["subsystem"]].append(entry)
    if not seen:
        raise ValueError("Empty function register")
    return sorted(groups.items(), key=lambda pair: -len(pair[1]))


def caption(x, y, label, size=16, align="start"):
    return (f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{align}">'
            f'{escape(label)}</text>')


def score(entries):
    count = sum(item["status"] == "cplusplus" for item in entries)
    return f"{100 * count / len(entries):.1f}%  ({count}/{len(entries)})".replace(".", ",")


def module_name(entry):
    # A patch and its hyperlib counterpart often have the same file stem.
    source = Path(entry["source"].split("#")[0])
    return source.stem if source.suffix in (".cpp", ".hpp") else "Заметки"


def partition(modules, x, y, width, height):
    """Bisect along the longer side, keeping each file family together."""
    if len(modules) == 1:
        yield (*modules[0], x, y, width, height)
        return
    total = sum(len(items) for _, items in modules)
    prefix = 0
    best = total
    for index, (_, items) in enumerate(modules[:-1], 1):
        prefix += len(items)
        imbalance = abs(total - 2 * prefix)
        if imbalance < best:
            split, weight, best = index, prefix, imbalance
    if width >= height:
        cut = round(width * weight / total)
        yield from partition(modules[:split], x, y, cut, height)
        yield from partition(modules[split:], x + cut, y, width - cut, height)
    else:
        cut = round(height * weight / total)
        yield from partition(modules[:split], x, y, width, cut)
        yield from partition(modules[split:], x, y + cut, width, height - cut)


def module_block(name, entries, x, y, width, grid_height):
    yield f'<g><title>{escape(name)} — {score(entries)}</title>'
    ordered = sorted(entries, key=lambda e: (e["status"] != "cplusplus", int(e["address"], 16)))
    # Give every address one cell. Spread the remainder across rows to avoid blank cells.
    rows = min(len(entries), round((len(entries) * grid_height / width) ** 0.5) or 1)
    for row in range(rows):
        top = y + row * grid_height // rows
        bottom = y + (row + 1) * grid_height // rows
        line = ordered[row * len(entries) // rows:(row + 1) * len(entries) // rows]
        for col, entry in enumerate(line):
            left = x + col * width // len(line)
            right = x + (col + 1) * width // len(line)
            colour = GREEN if entry["status"] == "cplusplus" else GREY
            tip = (f'{entry["address"]}  {entry["name"]} — {STATUS[entry["status"]]}'
                   f' · {entry["source"]}')
            yield (f'<rect x="{left}" y="{top}" '
                   f'width="{right - left}" height="{bottom - top}" fill="{colour}">'
                   f'<title>{escape(tip)}</title></rect>')
    yield (f'<path d="M{x} {y}h{width}v{grid_height}h-{width}Z" fill="none" '
           'stroke="#0d1117" stroke-width="3"/>')
    label = name.removesuffix("_renderer").replace("_", " ")
    size = 14 if width > 85 and grid_height >= 24 else 11
    capacity = max(1, int((width - 7) / (size * 0.6)))
    if len(label) > capacity:
        short = {
            "visual treatment": "visual", "directx": "DX", "anim scene": "anim",
            "face pixelation": "FP", "targets": "RT", "particle": "FX",
            "skid": "SK", "model": "MD", "frame pool": "frame", "slot pool": "slot",
            "vehicle render conn": "cars", "camera": "cam", "renderer": "rnd",
            "streak": "str", "world anims": "anims", "world anim": "WA", "props": "obj",
        }
        label = short.get(label, label[:capacity].rstrip())
    label_baseline = min(size + 3, grid_height - 3)
    yield (f'<text x="{x + 4}" y="{y + label_baseline}" font-size="{size}" '
           f'pointer-events="none" style="stroke-width:3">{escape(label)}</text>')
    yield '</g>'


def panel(name, entries, x, y, width, grid_height, large):
    size = 19 if large else 15
    yield caption(x, y + 21, name, size)
    yield caption(x + width, y + 21, score(entries), size, "end")
    by_module = defaultdict(list)
    for entry in entries:
        by_module[module_name(entry)].append(entry)
    modules = sorted(by_module.items(), key=lambda item: -len(item[1]))
    for block in partition(modules, x, y + 30, width, grid_height):
        yield from module_block(*block)


def render(groups):
    entries = [item for _, group in groups for item in group]
    title = "Реализации C++ в реестре"
    body = [
        caption(16, 32, title, 21),
        '<rect x="410" y="7" width="222" height="36" rx="5" fill="#1b4529"/>',
        caption(521, 32, score(entries), 22, "middle"),
        f'<rect x="665" y="17" width="16" height="16" fill="{GREEN}"/>',
        caption(689, 31, "C++"),
        f'<rect x="758" y="17" width="16" height="16" fill="{GREY}"/>',
        caption(782, 31, "Остальные адреса"),
    ]
    y = 55
    offset = 0
    while offset < len(groups):
        large = offset == 0
        band = groups[offset:offset + (2 if large else 3)]
        # Reserve room for captions, then share the remaining width by address count.
        available = 984 - 16 * len(band)
        minimum = 365 if large else 272
        extra = available - minimum * len(band)
        total = sum(len(items) for _, items in band)
        grid_height = max(42, ceil(total * (30 if large else 27) ** 2 / available))
        x = 16
        cumulative = 0
        for index, (name, items) in enumerate(band, 1):
            cumulative += len(items)
            end = index * (minimum + 16) + extra * cumulative // total
            body.extend(panel(name, items, x, y, end - x, grid_height, large))
            x = end + 16
        offset += len(band)
        y += 43 + grid_height

    counts = Counter(item["status"] for item in entries)
    breakdown = "   ·   ".join(f"{label} — {counts[key]}" for key, label in STATUS.items())
    body.append(caption(16, y + 18, breakdown, 15))
    y += 26
    body.append(caption(16, y + 18, "Одна ячейка — один адрес реестра. Карта не оценивает работоспособность в игре.", 15))
    return "\n".join([
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 {y + 34}" '
        f'width="1000" height="{y + 34}" role="img">',
        f'<title>{title} — {score(entries)}</title>',
        '<style>text{font-family:Arial,sans-serif;font-weight:600;fill:white;'
        'stroke:#0d1117;stroke-width:2;paint-order:stroke}rect{stroke:#0d1117;stroke-width:1.5}</style>',
        '<rect width="100%" height="100%" fill="#0d1117"/>',
        *body,
        '</svg>',
        '',
    ])


if __name__ == "__main__":
    (DOCS / "progress.svg").write_bytes(render(read_groups()).encode("utf-8"))
