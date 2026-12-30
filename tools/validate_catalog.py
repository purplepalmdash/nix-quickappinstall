#!/usr/bin/python3
"""校验 app/catalog_src.json 与 app/catalog.json 的基本正确性。"""
import json
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
SRC = BASE / "app" / "catalog_src.json"
OUT = BASE / "app" / "catalog.json"

ITEM_REQUIRED = ("id", "attr", "name", "cat", "icon", "summary", "desc", "features")
GROUP_REQUIRED = ("id", "name", "items", "summary")


def check(data, label, require_version):
    errors = []
    cats = {c["id"] for c in data.get("categories", [])}
    if not cats:
        errors.append(f"{label}: categories 为空")
    items = data.get("items", [])
    attrs, ids = set(), set()
    for it in items:
        for k in ITEM_REQUIRED:
            if not it.get(k):
                errors.append(f"{label}: item {it.get('attr') or it.get('id')} 缺少字段 {k}")
        if require_version and not it.get("version"):
            errors.append(f"{label}: item {it.get('attr')} 缺少 version")
        if it.get("attr") in attrs:
            errors.append(f"{label}: 重复 attr {it.get('attr')}")
        if it.get("id") in ids:
            errors.append(f"{label}: 重复 id {it.get('id')}")
        attrs.add(it.get("attr"))
        ids.add(it.get("id"))
        if it.get("cat") not in cats:
            errors.append(f"{label}: item {it.get('attr')} 的分类 {it.get('cat')} 不存在")
    group_ids = set()
    for g in data.get("groups", []):
        for k in GROUP_REQUIRED:
            if not g.get(k):
                errors.append(f"{label}: group {g.get('id')} 缺少字段 {k}")
        if g.get("id") in group_ids:
            errors.append(f"{label}: 重复 group id {g.get('id')}")
        group_ids.add(g.get("id"))
        for a in g.get("items", []):
            if a not in ids:
                errors.append(f"{label}: group {g.get('id')} 引用了不存在的条目 {a}")
    return errors, {"items": len(items), "groups": len(data.get("groups", [])), "categories": len(cats)}


def main():
    errs = []
    try:
        src = json.loads(SRC.read_text(encoding="utf-8"))
        errs_s, stat_s = check(src, "catalog_src", require_version=False)
        errs += errs_s
    except Exception as e:  # noqa: BLE001
        print(f"catalog_src.json 无法解析: {e}")
        return 1
    try:
        out = json.loads(OUT.read_text(encoding="utf-8"))
        errs_o, stat_o = check(out, "catalog", require_version=True)
        errs += errs_o
    except Exception as e:  # noqa: BLE001
        errs.append(f"catalog.json 无法解析: {e}")
        stat_o = None
    if errs:
        print("\n".join(errs))
        print(f"校验失败：{len(errs)} 个问题")
        return 1
    print(f"catalog_src: {stat_s}  |  catalog: {stat_o}  —— OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
