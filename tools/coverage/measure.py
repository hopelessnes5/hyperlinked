"""Static coverage of literal NFSC call targets by registered jump hooks."""
from __future__ import annotations

import re
from pathlib import PurePosixPath

SLUG = REPO = "hyperlinked"
NAME = "Hyperlinked"
PATHS = ("src/",)
METRICS = [
    ("hooks", "Адреса с переходом", "Считаем уникальные адреса из hook::jump и прямых call_function / call_method с литералом в src. Зелёный означает, что jump записан в методе группы, вызванном из patches::init. При совпадении адрес относится к файлу патча. Сканер пропускает комментарии, не вычисляет константы и условия препроцессора. Подключение в исходниках не гарантирует замену всей функции при запуске."),
    ("modules", "Группы патчей", "Методы *_patches::init в src/hyperlinked/patches, вызванные из src/hyperlinked/patches.cpp, среди всех найденных определений таких методов."),
]
NONCODE = re.compile(rb'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', re.S)
CALL = re.compile(rb"\bcall_(?:function|method)\s*<[^;{}]*?>\s*\(\s*(0[xX][\da-fA-F]{6,8})[uUlL]*\s*\)")
JUMP = re.compile(rb"\bhook::jump\s*\(\s*(0[xX][\da-fA-F]{6,8})[uUlL]*\s*,")
MODULE = re.compile(rb"\bvoid\s+(\w+_patches)::init\s*\(\s*\)\s*\{")
ENABLE = re.compile(rb"\b(\w+_patches)::init\s*\(\s*\)\s*;")


def body(code, match):
    depth, end = 1, match.end()
    while depth and end < len(code):
        depth += (code[end] == 123) - (code[end] == 125)
        end += 1
    return code[match.end():end]


def measure(files, pending=None):
    init = NONCODE.sub(b" ", files.get("src/hyperlinked/patches.cpp", b""))
    start = re.search(rb"\bvoid\s+patches::init\s*\(\s*\)\s*\{", init)
    enabled = set(ENABLE.findall(body(init, start))) if start else set()
    addresses, modules = {}, {}
    for path, data in sorted(files.items()):
        p = PurePosixPath(path)
        if p.suffix not in (".hpp", ".cpp", ".h", ".cc"):
            continue
        code = NONCODE.sub(b" ", data)
        label = p.stem.replace("_", " ")
        for literal in CALL.findall(code):
            addresses.setdefault(int(literal, 16), (label, False))
        if not path.startswith("src/hyperlinked/patches/"):
            continue
        for match in MODULE.finditer(code):
            active = match[1] in enabled
            modules[match[1]] = (p.parent.name, active)
            for literal in JUMP.findall(body(code, match)):
                addr = int(literal, 16)
                if addr not in addresses or not addresses[addr][1]:
                    addresses[addr] = (label, active)
    if pending is not None:
        for address, (name, active) in sorted(addresses.items()):
            if not active:
                pending.setdefault(name, []).append(f"0x{address:08X}")
    result = {}
    for key, mapping in (("hooks", addresses), ("modules", modules)):
        if mapping:
            groups = result[key] = {}
            for name, active in mapping.values():
                done, total = groups.get(name, (0, 0))
                groups[name] = (done + int(active), total + 1)
    return result
