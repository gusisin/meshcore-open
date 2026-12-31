#!/usr/bin/env python3
"""Tiny London PMTiles fixture for local screenshots. Not a street map.

Generated geometry only. Attribution: © OpenStreetMap contributors; this
fixture does not contain OpenStreetMap extracts. Licence note: ODbL applies
to the real drive archive, not to this synthetic drawing.
"""
import gzip
import json
import math
import struct
from pathlib import Path

def encode_varint(value):
    out = bytearray()
    while value > 0x7F:
        out.append((value & 0x7F) | 0x80)
        value >>= 7
    out.append(value & 0x7F)
    return bytes(out)

def zigzag(value):
    return (value << 1) ^ (value >> 31)

def key(field, wire):
    return encode_varint((field << 3) | wire)

def length_field(field, payload):
    return key(field, 2) + encode_varint(len(payload)) + payload

def mvt_tile(lon, lat, z, extent=4096):
    n = 2 ** z
    x = (lon + 180) / 360 * n
    y = (1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n
    tx, ty = int(x), int(y)
    px = int((x - tx) * extent)
    py = int((y - ty) * extent)
    return tx, ty, px, py

def polygon_feature(rings):
    geom = bytearray()
    for ring in rings:
        geom += encode_varint((1 << 3) | 1)  # MoveTo, count 1
        geom += encode_varint(zigzag(ring[0][0]))
        geom += encode_varint(zigzag(ring[0][1]))
        geom += encode_varint(((len(ring) - 1) << 3) | 2)  # LineTo
        for x, y in ring[1:]:
            geom += encode_varint(zigzag(x))
            geom += encode_varint(zigzag(y))
        geom += encode_varint((1 << 3) | 7)  # ClosePath
    feature = length_field(4, bytes(geom))
    feature = key(3, 0) + encode_varint(3) + feature  # POLYGON
    return feature

def line_feature(points):
    geom = bytearray()
    geom += encode_varint((1 << 3) | 1)
    geom += encode_varint(zigzag(points[0][0]))
    geom += encode_varint(zigzag(points[0][1]))
    geom += encode_varint(((len(points) - 1) << 3) | 2)
    for x, y in points[1:]:
        geom += encode_varint(zigzag(x))
        geom += encode_varint(zigzag(y))
    feature = length_field(4, bytes(geom))
    feature = key(3, 0) + encode_varint(2) + feature  # LINESTRING
    return feature

def layer(name, features, keys=(), values=()):
    body = length_field(1, name.encode())
    for feature in features:
        body += length_field(2, feature)
    for item in keys:
        body += length_field(3, item.encode())
    for item in values:
        body += length_field(4, length_field(1, item.encode()))
    body += key(5, 0) + encode_varint(4096)
    body += key(15, 0) + encode_varint(2)
    return length_field(3, body)

def tile_bytes():
    # A square of land, a river band, and two roads around the tile centre.
    earth = polygon_feature([[(200, 200), (3800, 200), (3800, 3800), (200, 3800), (200, 200)]])
    water = polygon_feature([[(200, 1800), (3800, 2100), (3800, 2500), (200, 2200), (200, 1800)]])
    road = line_feature([(400, 800), (2000, 1600), (3600, 900)])
    major = line_feature([(600, 3200), (3400, 2800)])
    # kind tags
    def tagged(feature, key_index, value_index):
        return feature + key(2, 2) + encode_varint(2) + encode_varint(key_index) + encode_varint(value_index)
    return (
        layer("earth", [earth])
        + layer("water", [tagged(water, 0, 0)], keys=["kind"], values=["river"])
        + layer(
            "roads",
            [tagged(road, 0, 0), tagged(major, 0, 1)],
            keys=["kind"],
            values=["minor_road", "major_road"],
        )
    )

def tile_id(z, x, y):
    acc = ((1 << (z * 2)) - 1) // 3
    # Hilbert index used by PMTiles.
    n = 1 << z
    rx = ry = 0
    d = 0
    xx, yy = x, y
    s = n // 2
    while s > 0:
        rx = 1 if xx & s else 0
        ry = 1 if yy & s else 0
        d += s * s * ((3 * rx) ^ ry)
        if ry == 0:
            if rx == 1:
                xx = n - 1 - xx
                yy = n - 1 - yy
            xx, yy = yy, xx
        s //= 2
    return acc + d

def directory(entries):
    out = encode_varint(len(entries))
    last = 0
    for tile, _, _, _ in entries:
        out += encode_varint(tile - last)
        last = tile
    for _, _, _, run in entries:
        out += encode_varint(run)
    for _, _, length, _ in entries:
        out += encode_varint(length)
    for i, (_, offset, _, _) in enumerate(entries):
        if i > 0 and offset == entries[i - 1][1] + entries[i - 1][2]:
            out += encode_varint(0)
        else:
            out += encode_varint(offset + 1)
    return out

def build(path):
    raw = tile_bytes()
    compressed = gzip.compress(raw)
    # Cover London at zooms 10-12 so a city view has tiles.
    tiles = []
    # London for the requested view, and Portland because review-mode
    # markers sit there. Same generated tile bytes, not an OSM extract.
    centers = [(-0.1276, 51.5072), (-122.6765, 45.5231)]
    seen = set()
    for lon, lat in centers:
        for z in range(3, 15):
            n = 2 ** z
            x = int((lon + 180) / 360 * n)
            y = int((1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n)
            tid = tile_id(z, x, y)
            if tid in seen:
                continue
            seen.add(tid)
            tiles.append((tid, x, y, z))
    tiles.sort()
    entries = []
    offset = 0
    blobs = []
    for tid, _, _, _ in tiles:
        entries.append((tid, offset, len(compressed), 1))
        blobs.append(compressed)
        offset += len(compressed)
    root = gzip.compress(directory(entries))
    meta = gzip.compress(json.dumps({
        "name": "London fixture",
        "attribution": "Generated fixture for MeshCore Open screenshots. Not an OpenStreetMap extract.",
        "vector_layers": [
            {"id": "earth"}, {"id": "water"}, {"id": "roads"},
        ],
    }).encode())
    header = bytearray(127)
    header[0:7] = b"PMTiles"
    header[7] = 3
    root_offset = 127
    meta_offset = root_offset + len(root)
    leaf_offset = meta_offset + len(meta)
    data_offset = leaf_offset
    struct.pack_into("<Q", header, 8, root_offset)
    struct.pack_into("<Q", header, 16, len(root))
    struct.pack_into("<Q", header, 24, meta_offset)
    struct.pack_into("<Q", header, 32, len(meta))
    struct.pack_into("<Q", header, 40, leaf_offset)
    struct.pack_into("<Q", header, 48, 0)
    struct.pack_into("<Q", header, 56, data_offset)
    struct.pack_into("<Q", header, 64, offset)
    struct.pack_into("<Q", header, 72, len(tiles))
    struct.pack_into("<Q", header, 80, len(tiles))
    struct.pack_into("<Q", header, 88, len(tiles))
    header[96] = 1  # clustered
    header[97] = 2  # gzip internal
    header[98] = 2  # gzip tiles
    header[99] = 1  # mvt
    header[100] = 3
    header[101] = 14
    # bounds London, 1e7
    struct.pack_into("<i", header, 102, int(-0.25 * 1e7))
    struct.pack_into("<i", header, 106, int(51.40 * 1e7))
    struct.pack_into("<i", header, 110, int(-0.02 * 1e7))
    struct.pack_into("<i", header, 114, int(51.60 * 1e7))
    header[118] = 11
    struct.pack_into("<i", header, 119, int(lon * 1e7))
    struct.pack_into("<i", header, 123, int(lat * 1e7))
    path.write_bytes(bytes(header) + root + meta + b"".join(blobs))
    print(path, path.stat().st_size)

if __name__ == "__main__":
    out = Path(__file__).resolve().parents[1] / "build" / "london-fixture.pmtiles"
    out.parent.mkdir(parents=True, exist_ok=True)
    build(out)
