#!/usr/bin/env python3
"""
parse_rbxl.py — Extract an instance tree + Luau script sources from a binary
Roblox place file (.rbxl), for migration / security-audit purposes.

Format reference: Roblox/rbx-dom `rbx_binary` (chunk.rs, deserializer/state.rs,
core.rs), `rbx_types` (attributes/reader.rs, tags.rs). Implemented from spec.

This tool is READ-ONLY with respect to the input place file. It never writes
to the .rbxl. Outputs go to an output directory:

  classes.json          class name -> instance count
  prop_inventory.json   per (class, property, type) chunk statistics
  metadata.json         META chunk contents (may be empty)
  scripts_manifest.json every Script/LocalScript/ModuleScript: path, class,
                        file, sha256, length, Disabled flag
  scripts/              extracted sources mirroring DataModel paths
                        (.server.luau / .client.luau / .luau suffixes)
  strings.txt           captured textual string-property values (audit grep)
  attributes.json       decoded AttributesSerialize per instance path
  tags.json             CollectionService tags per instance path
  remotes.json          RemoteEvent / RemoteFunction paths
  tree_summary.txt      service-level (3-deep) tree + counts

Usage:
  pip install zstandard lz4
  python3 scripts/parse_rbxl.py "Spear and Hatch.rbxl" --out analysis

Requires: zstandard (all chunks in modern files), lz4 (legacy chunks).
"""

import argparse
import hashlib
import json
import os
import struct
import sys
from collections import Counter, defaultdict

# --------------------------------------------------------------------------
# Tunables
# --------------------------------------------------------------------------
RETAIN_TEXT_MAX = 8192          # retain textual String props up to this size
SCRIPT_CLASSES = {"Script", "LocalScript", "ModuleScript"}
REMOTE_CLASSES = {"RemoteEvent", "RemoteFunction", "UnreliableRemoteEvent"}

# Property types (rbx_binary Type enum)
T_STRING = 0x01
T_BOOL = 0x02
T_INT32 = 0x03
T_ENUM = 0x12
T_REF = 0x13
T_INT64 = 0x1B
T_SHAREDSTRING = 0x1C
T_CONTENT = 0x22

TYPE_NAMES = {
    0x01: "String", 0x02: "Bool", 0x03: "Int32", 0x04: "Float32",
    0x05: "Float64", 0x06: "UDim", 0x07: "UDim2", 0x08: "Ray",
    0x09: "Faces", 0x0A: "Axes", 0x0B: "BrickColor", 0x0C: "Color3",
    0x0D: "Vector2", 0x0E: "Vector3", 0x10: "CFrame", 0x12: "Enum",
    0x13: "Ref", 0x14: "Vector3int16", 0x15: "NumberSequence",
    0x16: "ColorSequence", 0x17: "NumberRange", 0x18: "Rect",
    0x19: "PhysicalProperties", 0x1A: "Color3uint8", 0x1B: "Int64",
    0x1C: "SharedString", 0x1E: "OptionalCFrame", 0x1F: "UniqueId",
    0x20: "Font", 0x21: "SecurityCapabilities", 0x22: "Content",
    0x23: "AssetContentMap",
}


def unzigzag32(v: int) -> int:
    v &= 0xFFFFFFFF
    r = (v >> 1) ^ (-(v & 1) & 0xFFFFFFFF)
    r &= 0xFFFFFFFF
    return r - 0x100000000 if r >= 0x80000000 else r


def unzigzag64(v: int) -> int:
    v &= 0xFFFFFFFFFFFFFFFF
    r = (v >> 1) ^ (-(v & 1) & 0xFFFFFFFFFFFFFFFF)
    r &= 0xFFFFFFFFFFFFFFFF
    return r - (1 << 64) if r >= (1 << 63) else r


def rotr32(v: int, n: int) -> int:
    return ((v >> n) | (v << (32 - n))) & 0xFFFFFFFF


class Reader:
    __slots__ = ("buf", "pos")

    def __init__(self, buf: bytes):
        self.buf = buf
        self.pos = 0

    def remaining(self) -> int:
        return len(self.buf) - self.pos

    def read(self, n: int) -> bytes:
        b = self.buf[self.pos:self.pos + n]
        if len(b) < n:
            raise EOFError("unexpected end of chunk data")
        self.pos += n
        return b

    def u8(self) -> int:
        v = self.buf[self.pos]
        self.pos += 1
        return v

    def u32le(self) -> int:
        v = struct.unpack_from("<I", self.buf, self.pos)[0]
        self.pos += 4
        return v

    def binstr(self) -> bytes:
        n = self.u32le()
        b = self.buf[self.pos:self.pos + n]
        self.pos += n
        return b

    def string(self) -> str:
        return self.binstr().decode("utf-8", "replace")

    # ---- interleaved arrays -------------------------------------------
    def _interleaved(self, count: int, size: int):
        raw = self.read(count * size)
        out = []
        for i in range(count):
            out.append(bytes(raw[i + count * j] for j in range(size)))
        return out

    def interleaved_u32(self, count: int):
        return [int.from_bytes(b, "big") for b in self._interleaved(count, 4)]

    def interleaved_i32_zigzag(self, count: int):
        return [unzigzag32(int.from_bytes(b, "big", signed=True))
                for b in self._interleaved(count, 4)]

    def referent_array(self, count: int):
        vals = self.interleaved_i32_zigzag(count)
        out = []
        last = 0
        for v in vals:
            last = v + last
            out.append(last)
        return out


# --------------------------------------------------------------------------
# AttributesSerialize blob decoding (rbx_types attributes/reader.rs)
# --------------------------------------------------------------------------
def _attr_string(r: Reader) -> bytes:
    return r.binstr()


def decode_attributes(blob: bytes):
    """Decode an AttributesSerialize blob. Returns JSON-safe dict."""
    r = Reader(blob)
    attrs = {}
    if r.remaining() == 0:
        return attrs
    try:
        count = r.u32le()
    except Exception:
        return {"__error__": "blob too short", "__len__": len(blob)}
    for _ in range(count):
        try:
            key = r.binstr().decode("utf-8", "replace")
            tid = r.u8()
            val = _decode_attribute_value(r, tid)
            attrs[key] = val
        except Exception as e:  # keep going is impossible; record and stop
            attrs.setdefault("__error__", f"{type(e).__name__}: {e}")
            break
    return attrs


def _f32(r: Reader) -> float:
    return struct.unpack("<f", r.read(4))[0]


def _f64(r: Reader) -> float:
    return struct.unpack("<d", r.read(8))[0]


def _udim(r: Reader):
    return {"scale": _f32(r), "offset": struct.unpack("<i", r.read(4))[0]}


def _vec3(r: Reader):
    return [_f32(r), _f32(r), _f32(r)]


def _color3(r: Reader):
    return [_f32(r), _f32(r), _f32(r)]


def _decode_attribute_value(r: Reader, tid: int):
    if tid == 0x02:      # BinaryString / String
        b = _attr_string(r)
        try:
            return b.decode("utf-8")
        except UnicodeDecodeError:
            return {"__binary__": True, "len": len(b),
                    "sha256": hashlib.sha256(b).hexdigest()}
    if tid == 0x03:      # Bool
        return r.u8() != 0
    if tid == 0x04:      # Int32
        return struct.unpack("<i", r.read(4))[0]
    if tid == 0x05:      # Float32
        return _f32(r)
    if tid == 0x06:      # Float64
        return _f64(r)
    if tid == 0x09:      # UDim
        return _udim(r)
    if tid == 0x0A:      # UDim2
        return {"x": _udim(r), "y": _udim(r)}
    if tid == 0x0E:      # BrickColor
        return {"brickColorNumber": r.u32le()}
    if tid == 0x0F:      # Color3
        return {"color3": _color3(r)}
    if tid == 0x10:      # Vector2
        return {"vector2": [_f32(r), _f32(r)]}
    if tid == 0x11:      # Vector3
        return _vec3(r)
    if tid == 0x14:      # CFrame
        pos = _vec3(r)
        rot_id = r.u8()
        if rot_id == 0:
            rows = [_vec3(r), _vec3(r), _vec3(r)]
            return {"cframe": True, "position": pos, "rotationRows": rows}
        return {"cframe": True, "position": pos, "rotationId": rot_id}
    if tid == 0x15:      # EnumItem
        etype = r.binstr().decode("utf-8", "replace")
        return {"enum": etype, "value": r.u32le()}
    if tid == 0x17:      # NumberSequence (envelope, time, value) per reader.rs
        n = r.u32le()
        kps = []
        for _ in range(n):
            env, t, v = _f32(r), _f32(r), _f32(r)
            kps.append({"time": t, "value": v, "envelope": env})
        return {"numberSequence": kps}
    if tid == 0x19:      # ColorSequence (envelope, time, color) per reader.rs
        n = r.u32le()
        kps = []
        for _ in range(n):
            env, t = _f32(r), _f32(r)
            kps.append({"time": t, "value": _color3(r), "envelope": env})
        return {"colorSequence": kps}
    if tid == 0x1B:      # NumberRange
        return {"numberRange": [_f32(r), _f32(r)]}
    if tid == 0x1C:      # Rect
        return {"rect": {"min": [_f32(r), _f32(r)], "max": [_f32(r), _f32(r)]}}
    if tid == 0x21:      # Font: weight u16, style u8, family, cachedFaceId
        weight = struct.unpack("<H", r.read(2))[0]
        style = r.u8()
        family = r.binstr().decode("utf-8", "replace")
        face = r.binstr().decode("utf-8", "replace")
        return {"font": {"family": family, "weight": weight, "style": style,
                         "cachedFaceId": face or None}}
    raise ValueError(f"unknown attribute type id 0x{tid:02x}")


def is_textual(b: bytes) -> bool:
    if b"\x00" in b:
        return False
    try:
        s = b.decode("utf-8")
    except UnicodeDecodeError:
        return False
    if not s:
        return True
    bad = sum(1 for ch in s if ord(ch) < 0x20 and ch not in "\n\r\t")
    return bad == 0


# --------------------------------------------------------------------------
# Chunk iteration
# --------------------------------------------------------------------------
def parse_header(data: bytes):
    if data[:8] != b"<roblox!":
        raise ValueError("bad magic header")
    if data[8:14] != b"\x89\xff\r\n\x1a\n":
        raise ValueError("bad file signature")
    version, num_types, num_instances = struct.unpack_from("<HII", data, 14)
    return version, num_types, num_instances


def iter_chunks(data: bytes, start=32):
    import zstandard
    pos = start
    n = len(data)
    dctx = zstandard.ZstdDecompressor()
    while pos + 16 <= n:
        name = data[pos:pos + 4]
        clen, ln, _res = struct.unpack_from("<III", data, pos + 4)
        pos += 16
        if name == b"END\x00":
            break
        if clen == 0:
            chunk = data[pos:pos + ln]
            pos += ln
        else:
            comp = data[pos:pos + clen]
            pos += clen
            if comp[:4] == b"\x28\xb5\x2f\xfd":
                chunk = dctx.decompress(comp, max_output_size=ln)
            else:
                import lz4.block
                chunk = lz4.block.decompress(comp, uncompressed_size=ln)
        yield name.decode("ascii", "replace"), chunk


# --------------------------------------------------------------------------
# Main parse
# --------------------------------------------------------------------------
class Place:
    def __init__(self):
        self.metadata = {}
        self.shared_strings = []
        self.type_ranges = {}      # type_id -> (class_name, start, end)
        self.classes = {}          # class_name -> count
        self.inst_class = []       # index -> class name (interned str)
        self.inst_name = []        # index -> name str
        self.inst_parent = []      # index -> parent index (-1 = root)
        self.props = {}            # index -> {prop_name: value} (sparse)
        self.prop_inventory = Counter()   # (class, prop, type_byte) -> chunks
        self.prop_bytes = Counter()       # (class, prop, type_byte) -> bytes
        self._path_cache = {}

    # -- property capture -------------------------------------------------
    def _set_prop(self, idx, name, value):
        d = self.props.get(idx)
        if d is None:
            self.props[idx] = {name: value}
        else:
            d[name] = value

    def _capture_strings(self, prop_name, class_name, start, values):
        """values: list[bytes] aligned with instance indices start.."""
        if prop_name == "Name":
            for off, v in enumerate(values):
                self.inst_name[start + off] = v.decode("utf-8", "replace")
            return
        is_script = class_name in SCRIPT_CLASSES
        for off, v in enumerate(values):
            idx = start + off
            if prop_name == "Source" and is_script:
                self._set_prop(idx, "Source", v)
            elif prop_name == "AttributesSerialize":
                if v:
                    self._set_prop(idx, "__attributes__", decode_attributes(v))
            elif prop_name == "Tags":
                tags = [t.decode("utf-8", "replace")
                        for t in v.split(b"\x00") if t]
                if tags:
                    self._set_prop(idx, "Tags", tags)
            elif len(v) <= RETAIN_TEXT_MAX and is_textual(v):
                s = v.decode("utf-8")
                if s:
                    self._set_prop(idx, prop_name, s)
            elif prop_name == "Source":
                # Source on a non-script class: unusual, retain for audit
                self._set_prop(idx, "Source", v)

    # -- chunk handlers ---------------------------------------------------
    def on_meta(self, chunk: bytes):
        r = Reader(chunk)
        count = r.u32le()
        for _ in range(count):
            k = r.string()
            v = r.string()
            self.metadata[k] = v

    def on_sstr(self, chunk: bytes):
        r = Reader(chunk)
        version = r.u32le()
        if version != 0:
            raise ValueError(f"unknown SSTR version {version}")
        count = r.u32le()
        for _ in range(count):
            r.read(16)  # hash, unused
            self.shared_strings.append(r.binstr())

    def on_inst(self, chunk: bytes):
        r = Reader(chunk)
        type_id = r.u32le()
        class_name = r.string()
        _fmt = r.u8()
        count = r.u32le()
        referents = r.referent_array(count)
        start = len(self.inst_class)
        end = start + count
        self.type_ranges[type_id] = (class_name, start, end)
        self.classes[class_name] = self.classes.get(class_name, 0) + count
        self.inst_class.extend([class_name] * count)
        self.inst_name.extend([""] * count)
        self.inst_parent.extend([-1] * count)
        for off, ref in enumerate(referents):
            self._ref_to_idx[ref] = start + off

    def on_prop(self, chunk: bytes):
        r = Reader(chunk)
        type_id = r.u32le()
        prop_name = r.string()
        info = self.type_ranges.get(type_id)
        if info is None:
            return
        class_name, start, end = info
        count = end - start
        if r.remaining() == 0:
            return  # PROP with no type byte: ignored by Roblox too
        type_byte = r.u8()
        self.prop_inventory[(class_name, prop_name, type_byte)] += 1
        self.prop_bytes[(class_name, prop_name, type_byte)] += len(chunk)

        is_script = class_name in SCRIPT_CLASSES
        try:
            if type_byte == T_STRING:
                values = [r.binstr() for _ in range(count)]
                self._capture_strings(prop_name, class_name, start, values)
            elif type_byte == T_SHAREDSTRING:
                idxs = r.interleaved_u32(count)
                values = [self.shared_strings[i] if 0 <= i < len(self.shared_strings)
                          else b"" for i in idxs]
                self._capture_strings(prop_name, class_name, start, values)
            elif type_byte == T_BOOL:
                if is_script:
                    raw = r.read(count)
                    for off in range(count):
                        self._set_prop(start + off, prop_name, raw[off] != 0)
            elif type_byte == T_REF:
                if is_script:
                    refs = r.referent_array(count)
                    for off, ref in enumerate(refs):
                        self._set_prop(start + off, prop_name, {"__ref__": ref})
            elif type_byte == T_CONTENT:
                codes = r.interleaved_i32_zigzag(count)
                uri_count = r.u32le()
                uris = [r.string() for _ in range(uri_count)]
                uri_pos = 0
                for off, code in enumerate(codes):
                    if code == 1 and uri_pos < len(uris):
                        self._set_prop(start + off, prop_name,
                                       {"__contentUri__": uris[uri_pos]})
                        uri_pos += 1
            # all other types: values intentionally not decoded (geometry etc.)
        except Exception as e:
            print(f"  ! prop decode issue {class_name}.{prop_name} "
                  f"(type 0x{type_byte:02x}): {e}", file=sys.stderr)

    def on_prnt(self, chunk: bytes):
        r = Reader(chunk)
        version = r.u8()
        if version != 0:
            raise ValueError(f"unknown PRNT version {version}")
        count = r.u32le()
        subjects = r.referent_array(count)
        parents = r.referent_array(count)
        ref2idx = self._ref_to_idx
        for subj, par in zip(subjects, parents):
            si = ref2idx.get(subj)
            if si is None:
                continue
            self.inst_parent[si] = -1 if par == -1 else ref2idx.get(par, -1)

    # -- paths --------------------------------------------------------------
    def path_of(self, idx: int) -> str:
        cache = self._path_cache
        if idx in cache:
            return cache[idx]
        # walk up
        chain = []
        cur = idx
        while cur != -1 and cur not in cache:
            chain.append(cur)
            cur = self.inst_parent[cur]
        base = cache[cur] if cur != -1 else ""
        for node in reversed(chain):
            name = self.inst_name[node] or self.inst_class[node]
            p = f"{base}/{name}" if base else f"/{name}"
            cache[node] = p
            base = p
        return cache[idx]

    def children_map(self):
        children = defaultdict(list)
        for i, p in enumerate(self.inst_parent):
            children[p].append(i)
        return children


def parse_place(path: str) -> Place:
    with open(path, "rb") as f:
        data = f.read()
    version, num_types, num_instances = parse_header(data)
    print(f"header: version={version} types={num_types} instances={num_instances}")
    place = Place()
    place._ref_to_idx = {}
    handlers = {
        "META": place.on_meta,
        "SSTR": place.on_sstr,
        "INST": place.on_inst,
        "PROP": place.on_prop,
        "PRNT": place.on_prnt,
    }
    seen = Counter()
    for name, chunk in iter_chunks(data):
        h = handlers.get(name)
        if h:
            h(chunk)
            seen[name] += 1
        else:
            print(f"  ! unknown chunk {name!r}", file=sys.stderr)
    print(f"chunks processed: {dict(seen)}")
    # default names where Name prop was absent
    for i, n in enumerate(place.inst_name):
        if not n:
            place.inst_name[i] = place.inst_class[i]
    return place


# --------------------------------------------------------------------------
# Output writers
# --------------------------------------------------------------------------
def sanitize_fs(name: str) -> str:
    bad = '\\/:*?"<>|'
    out = "".join("_" if (c in bad or ord(c) < 0x20) else c for c in name)
    return out.strip() or "_"


def script_suffix(cls: str) -> str:
    return { "Script": ".server.luau",
             "LocalScript": ".client.luau",
             "ModuleScript": ".luau" }.get(cls, ".luau")


def write_outputs(place: Place, outdir: str):
    os.makedirs(outdir, exist_ok=True)
    scripts_dir = os.path.join(outdir, "scripts")
    os.makedirs(scripts_dir, exist_ok=True)

    with open(os.path.join(outdir, "metadata.json"), "w") as f:
        json.dump(place.metadata, f, indent=2, ensure_ascii=False)

    with open(os.path.join(outdir, "classes.json"), "w") as f:
        json.dump(dict(sorted(place.classes.items(),
                              key=lambda kv: -kv[1])), f, indent=2)

    inv = []
    for (cls, prop, tb), c in sorted(place.prop_inventory.items()):
        inv.append({"class": cls, "property": prop,
                    "type": TYPE_NAMES.get(tb, f"0x{tb:02x}"),
                    "typeByte": tb, "chunks": c,
                    "bytes": place.prop_bytes[(cls, prop, tb)]})
    with open(os.path.join(outdir, "prop_inventory.json"), "w") as f:
        json.dump(inv, f, indent=2)

    # ---- scripts ----------------------------------------------------------
    manifest = []
    used_paths = Counter()
    for idx in range(len(place.inst_class)):
        cls = place.inst_class[idx]
        if cls not in SCRIPT_CLASSES:
            continue
        props = place.props.get(idx, {})
        src = props.get("Source")
        if src is None:
            src = b""
            src_missing = True
        else:
            src_missing = False
        path = place.path_of(idx)
        rel = "/".join(sanitize_fs(seg) for seg in path.strip("/").split("/"))
        fname = rel + script_suffix(cls)
        used_paths[fname] += 1
        if used_paths[fname] > 1:
            fname = fname[:-len(script_suffix(cls))] + \
                f"__{used_paths[fname]}" + script_suffix(cls)
        full = os.path.join(scripts_dir, fname)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "wb") as f:
            f.write(src)
        manifest.append({
            "index": idx,
            "path": path,
            "class": cls,
            "file": os.path.join("scripts", fname).replace(os.sep, "/"),
            "bytes": len(src),
            "sha256": hashlib.sha256(src).hexdigest(),
            "sourceMissing": src_missing,
            "disabled": props.get("Disabled"),
        })
    with open(os.path.join(outdir, "scripts_manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2)

    # ---- strings / attributes / tags / remotes -----------------------------
    strings_lines = []
    attributes = {}
    tags_map = {}
    remotes = []
    for idx in range(len(place.inst_class)):
        cls = place.inst_class[idx]
        props = place.props.get(idx)
        if cls in REMOTE_CLASSES:
            remotes.append({"path": place.path_of(idx), "class": cls})
        if not props:
            continue
        path = None
        for k, v in props.items():
            if k in ("Source", "__attributes__", "Tags"):
                if path is None:
                    path = place.path_of(idx)
                if k == "__attributes__":
                    attributes[path] = v
                elif k == "Tags":
                    tags_map[path] = v
                continue
            if path is None:
                path = place.path_of(idx)
            if isinstance(v, str):
                preview = v.replace("\n", "\\n")
                if len(preview) > 500:
                    preview = preview[:500] + "…[truncated]"
                strings_lines.append(f"{path} | {cls}.{k} | {preview}")
            elif isinstance(v, dict) and "__contentUri__" in v:
                strings_lines.append(f"{path} | {cls}.{k} | {v['__contentUri__']}")
    with open(os.path.join(outdir, "strings.txt"), "w") as f:
        f.write("\n".join(strings_lines) + "\n")
    with open(os.path.join(outdir, "attributes.json"), "w") as f:
        json.dump(attributes, f, indent=2, ensure_ascii=False)
    with open(os.path.join(outdir, "tags.json"), "w") as f:
        json.dump(tags_map, f, indent=2, ensure_ascii=False)
    with open(os.path.join(outdir, "remotes.json"), "w") as f:
        json.dump(remotes, f, indent=2)

    # ---- tree summary (3 levels) --------------------------------------------
    children = place.children_map()
    lines = []
    def walk(idx, depth, prefix):
        name = place.inst_name[idx]
        cls = place.inst_class[idx]
        cnt = len(children.get(idx, []))
        lines.append(f"{prefix}{name} <{cls}> ({cnt} children)")
        if depth < 3:
            for c in children.get(idx, []):
                walk(c, depth + 1, prefix + "  ")
    for root in children.get(-1, []):
        walk(root, 1, "")
    with open(os.path.join(outdir, "tree_summary.txt"), "w") as f:
        f.write("\n".join(lines) + "\n")

    print(f"wrote outputs to {outdir}: "
          f"{len(manifest)} scripts, {len(strings_lines)} strings, "
          f"{len(attributes)} attributed, {len(tags_map)} tagged, "
          f"{len(remotes)} remotes")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("place", help="path to .rbxl file")
    ap.add_argument("--out", default="analysis", help="output directory")
    args = ap.parse_args()
    place = parse_place(args.place)
    write_outputs(place, args.out)


if __name__ == "__main__":
    main()
