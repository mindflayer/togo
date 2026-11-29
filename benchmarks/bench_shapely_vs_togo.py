"""
Benchmark comparing togo vs Shapely geometry libraries.

This benchmark uses the new Shapely-compatible API for togo, allowing a true
apples-to-apples comparison between the two libraries.

ToGo now offers:
- Shapely-compatible class names (Point, LineString, Polygon)
- Shapely-compatible properties (geom_type, bounds, area, length, coords, etc.)
- Shapely-compatible module functions (from_wkt, from_geojson, to_wkt, etc.)
- A Shapely 2.x vectorized bulk-predicate benchmark against ToGo's scalar loop

Run with: python benchmarks/bench_shapely_vs_togo.py
"""

import argparse
import json
import os
import statistics
import sys
import time

# Ensure repo root and tests are importable
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if ROOT not in sys.path:
    sys.path.insert(0, ROOT)
TESTS_DIR = os.path.join(ROOT, "tests")
if TESTS_DIR not in sys.path:
    sys.path.insert(0, TESTS_DIR)

# Import togo classes - using new Shapely-compatible API
try:
    from togo import (
        Geometry,
        GeometryCollection,
        LineString,
        MultiLineString,
        MultiPoint,
        MultiPolygon,
        Point,
        Polygon,
        Ring,
        difference,
        force_2d,
        from_geojson,
        from_wkt,
        intersection,
        nearest_points,
        shape,
        shortest_line,
        to_geojson,
        transform,
        union,
    )
except ImportError as e:
    print("ERROR: Failed to import togo:", e)
    sys.exit(1)

# Import Shapely with compatibility across 1.x/2.x
try:
    import shapely
    from shapely.ops import transform as shp_transform
    from shapely.ops import unary_union

    try:
        # Shapely 2.x preferred API
        from shapely import (
            from_geojson as shp_from_geojson,
        )
        from shapely import from_wkt as shp_from_wkt
        from shapely import shortest_line as shp_shortest_line
        from shapely import (
            to_geojson as shp_to_geojson,
        )
        from shapely import to_wkt as shp_to_wkt
        from shapely.geometry import (
            GeometryCollection as ShpGeometryCollection,
        )
        from shapely.geometry import (
            LineString as ShpLineString,
        )
        from shapely.geometry import (
            MultiLineString as ShpMultiLineString,
        )
        from shapely.geometry import (
            MultiPoint as ShpMultiPoint,
        )
        from shapely.geometry import (
            MultiPolygon as ShpMultiPolygon,
        )
        from shapely.geometry import (
            Point as ShpPoint,
        )
        from shapely.geometry import (
            Polygon as ShpPolygon,
        )
        from shapely.geometry import (
            shape as shp_shape,
        )

        HAVE_SHAPELY2 = True
    except ImportError:
        # Fallback to Shapely 1.x style
        from shapely import wkt as shp_wkt
        from shapely.geometry import (
            GeometryCollection as ShpGeometryCollection,
        )
        from shapely.geometry import (
            LineString as ShpLineString,
        )
        from shapely.geometry import (
            MultiLineString as ShpMultiLineString,
        )
        from shapely.geometry import (
            MultiPoint as ShpMultiPoint,
        )
        from shapely.geometry import (
            MultiPolygon as ShpMultiPolygon,
        )
        from shapely.geometry import (
            Point as ShpPoint,
        )
        from shapely.geometry import (
            Polygon as ShpPolygon,
        )
        from shapely.geometry import (
            mapping as shp_mapping,
        )
        from shapely.geometry import shape as shp_shape

        HAVE_SHAPELY2 = False

        def shp_from_wkt(wkt: str):
            return shp_wkt.loads(wkt)

        def shp_to_wkt(geom) -> str:
            return geom.wkt

        def shp_from_geojson(geojson: str):
            return shp_shape(json.loads(geojson))

        def shp_to_geojson(geom) -> str:
            return json.dumps(shp_mapping(geom))

        # Shapely 1.x doesn't have shortest_line
        shp_shortest_line = None
except ImportError as e:
    print(
        "ERROR: Shapely is required for this benchmark. Install it with 'pip install shapely'."
    )
    print("Details:", e)
    sys.exit(2)

# Try to import test geometry strings, with fallbacks
TOGO_JSON = None
BENIN_JSON = None
GBA_WKT = None
try:
    import geometries as tg

    TOGO_JSON = tg.TOGO.strip()
    BENIN_JSON = tg.BENIN.strip()
    GBA_WKT = tg.GRAN_BUENOS_AIRES_AREA.strip()
except (ImportError, AttributeError):
    # Minimal fallbacks
    TOGO_JSON = '{"type":"Polygon","coordinates":[[[0,0],[2,0],[2,2],[0,2],[0,0]]]]}'
    BENIN_JSON = '{"type":"Polygon","coordinates":[[[0,0],[4,0],[4,4],[0,4],[0,0]]]]}'
    GBA_WKT = "POLYGON ((0 0, 3 0, 3 2, 0 2, 0 0))"


def time_op(fn, iters=1000, warmup=200):
    # Warmup
    for _ in range(warmup):
        fn()
    t0 = time.perf_counter()
    for _ in range(iters):
        fn()
    t1 = time.perf_counter()
    return t1 - t0


DEFAULT_REPEATS = 5
DEFAULT_WARMUP = 200
BENCH_RESULTS = []


def _calc_stats(times, iters):
    ops = [iters / t if t > 0 else float("inf") for t in times]
    med_time = statistics.median(times)
    med_ops = iters / med_time if med_time > 0 else float("inf")
    min_time = min(times)
    max_time = max(times)
    mean_time = statistics.mean(times)
    stdev_time = statistics.stdev(times) if len(times) > 1 else 0.0
    cv = (stdev_time / mean_time * 100.0) if mean_time > 0 else 0.0
    return {
        "ops": ops,
        "med_time": med_time,
        "med_ops": med_ops,
        "min_time": min_time,
        "max_time": max_time,
        "mean_time": mean_time,
        "stdev_time": stdev_time,
        "cv": cv,
    }


def bench_case(name, togo_fn, shapely_fn, iters=1000, repeats=None, warmup=None):
    if repeats is None:
        repeats = DEFAULT_REPEATS
    if warmup is None:
        warmup = DEFAULT_WARMUP

    togo_times = [time_op(togo_fn, iters=iters, warmup=warmup) for _ in range(repeats)]
    shp_times = [
        time_op(shapely_fn, iters=iters, warmup=warmup) for _ in range(repeats)
    ]
    togo_stats = _calc_stats(togo_times, iters)
    shp_stats = _calc_stats(shp_times, iters)

    ops_togo = togo_stats["med_ops"]
    ops_shp = shp_stats["med_ops"]
    if ops_togo > ops_shp:
        winner = "togo"
        speedup = ops_togo / ops_shp if ops_shp > 0 else float("inf")
    elif ops_shp > ops_togo:
        winner = "shapely"
        speedup = ops_shp / ops_togo if ops_togo > 0 else float("inf")
    else:
        winner = "tie"
        speedup = 1.0

    BENCH_RESULTS.append(
        {
            "name": name,
            "winner": winner,
            "speedup": speedup,
            "togo_ops": ops_togo,
            "shapely_ops": ops_shp,
        }
    )

    print(f"- {name}:")
    print(
        f"  togo:    {ops_togo:12.1f} ops/s   "
        f"(median {togo_stats['med_time'] * 1000:.2f} ms, "
        f"range {togo_stats['min_time'] * 1000:.2f}-{togo_stats['max_time'] * 1000:.2f} ms, "
        f"cv {togo_stats['cv']:.2f}%, n={repeats}, iters={iters})"
    )
    print(
        f"  shapely: {ops_shp:12.1f} ops/s   "
        f"(median {shp_stats['med_time'] * 1000:.2f} ms, "
        f"range {shp_stats['min_time'] * 1000:.2f}-{shp_stats['max_time'] * 1000:.2f} ms, "
        f"cv {shp_stats['cv']:.2f}%, n={repeats}, iters={iters})"
    )
    print(f"  winner:  {winner} ({speedup:.2f}x)")


def main():
    global DEFAULT_REPEATS, DEFAULT_WARMUP

    parser = argparse.ArgumentParser(description="Benchmark togo vs shapely")
    parser.add_argument(
        "--repeats",
        type=int,
        default=DEFAULT_REPEATS,
        help="Number of repeated timed runs per benchmark case",
    )
    parser.add_argument(
        "--warmup",
        type=int,
        default=DEFAULT_WARMUP,
        help="Warmup iterations before each timed run",
    )
    args = parser.parse_args()

    DEFAULT_REPEATS = max(1, args.repeats)
    DEFAULT_WARMUP = max(0, args.warmup)

    print("Benchmark: togo vs Shapely")
    print(f"Python: {sys.version.split()[0]}")
    print(
        f"Shapely: {getattr(shapely, '__version__', 'unknown')} (2.x={HAVE_SHAPELY2})"
    )
    print(f"Runs per case: {DEFAULT_REPEATS}, warmup iters per run: {DEFAULT_WARMUP}")

    # Pre-parse big polygons for predicate tests
    g_togo_a = from_geojson(TOGO_JSON)
    g_togo_b = from_geojson(BENIN_JSON)

    g_shp_a = shp_from_geojson(TOGO_JSON)
    g_shp_b = shp_from_geojson(BENIN_JSON)
    # Ensure 2D in Shapely if polygon has Z
    if hasattr(g_shp_b, "has_z") and g_shp_b.has_z:  # type: ignore[attr-defined]
        # Drop Z by constructing a 2D Polygon
        g_shp_b = ShpPolygon(
            [(x, y) for x, y, *_ in g_shp_b.exterior.coords],
            [[(x, y) for x, y, *_ in r.coords] for r in g_shp_b.interiors],
        )

    # Small primitives
    wkt_point = "POINT (1 2)"
    geojson_point = '{"type":"Point","coordinates":[1,2]}'
    wkt_line = "LINESTRING (0 0, 1 1, 2 2, 3 3, 4 4)"
    ring_pts = [(0, 0), (10, 0), (10, 10), (0, 10), (0, 0)]
    point_mapping = {"type": "Point", "coordinates": [1, 2]}
    polygon_mapping = {
        "type": "Polygon",
        "coordinates": [[(0, 0), (4, 0), (4, 4), (0, 4), (0, 0)]],
    }
    multipolygon_mapping = {
        "type": "MultiPolygon",
        "coordinates": [
            [[(0, 0), (1, 0), (1, 1), (0, 1), (0, 0)]],
            [[(3, 0), (4, 0), (4, 1), (3, 1), (3, 0)]],
        ],
    }

    # Parsing WKT
    bench_case(
        "parse WKT point",
        lambda: from_wkt(wkt_point),
        lambda: shp_from_wkt(wkt_point),
        iters=2000,
    )
    bench_case(
        "parse WKT linestring",
        lambda: from_wkt(wkt_line),
        lambda: shp_from_wkt(wkt_line),
        iters=1000,
    )
    bench_case(
        "parse GeoJSON polygon (country-scale)",
        lambda: from_geojson(TOGO_JSON),
        lambda: shp_from_geojson(TOGO_JSON),
        iters=200,
    )
    bench_case(
        "shape mapping (point)",
        lambda: shape(point_mapping),
        lambda: shp_shape(point_mapping),
        iters=2000,
    )
    bench_case(
        "shape mapping (polygon)",
        lambda: shape(polygon_mapping),
        lambda: shp_shape(polygon_mapping),
        iters=1500,
    )
    bench_case(
        "shape mapping (multipolygon)",
        lambda: shape(multipolygon_mapping),
        lambda: shp_shape(multipolygon_mapping),
        iters=1000,
    )

    # Serialization
    bench_case(
        "to WKT (point)",
        lambda: from_wkt(wkt_point).wkt,
        lambda: shp_to_wkt(shp_from_wkt(wkt_point)),
        iters=2000,
    )
    bench_case(
        "to GeoJSON (point)",
        lambda: to_geojson(from_geojson(geojson_point)),
        lambda: shp_to_geojson(shp_from_geojson(geojson_point)),
        iters=2000,
    )

    # Bounds/rect
    bench_case(
        "bounds/rect (big polygon)",
        lambda: g_togo_a.bounds,
        lambda: g_shp_a.bounds,
        iters=2000,
    )

    # Predicates
    bench_case(
        "intersects (big polygons)",
        lambda: g_togo_a.intersects(g_togo_b),
        lambda: g_shp_a.intersects(g_shp_b),
        iters=400,
    )
    bench_case(
        "contains (polygon contains point)",
        lambda: g_togo_a.contains(from_wkt("POINT (1 8)")),
        lambda: g_shp_a.contains(ShpPoint(1, 8)),
        iters=1000,
    )
    bench_case(
        "covers (polygon covers point)",
        lambda: g_togo_a.covers(from_wkt("POINT (1 8)")),
        lambda: g_shp_a.covers(ShpPoint(1, 8)),
        iters=1000,
    )

    if HAVE_SHAPELY2:
        import numpy as np

        batch_size = 1000
        togo_batch = [g_togo_a] * batch_size
        shp_batch = np.repeat(np.array([g_shp_a], dtype=object), batch_size)

        def togo_intersects_batch():
            return np.fromiter(
                (geom.intersects(geom) for geom in togo_batch),
                dtype=np.bool_,
                count=batch_size,
            )

        expected = shapely.intersects(shp_batch, shp_batch)
        if not np.array_equal(togo_intersects_batch(), expected):
            raise AssertionError("ToGo and Shapely bulk intersects results differ")

        bench_case(
            "bulk intersects (self, batch n=1000; Shapely vectorized)",
            togo_intersects_batch,
            lambda: shapely.intersects(shp_batch, shp_batch),
            iters=100,
            warmup=20,
        )
    else:
        print("- bulk intersects skipped (requires Shapely 2.x vectorized API)")

    # Line length
    line_points = [(i, (i * i) % 10) for i in range(200)]
    togo_line = LineString(line_points)
    shp_line = ShpLineString(line_points)
    bench_case(
        "line length (200 vertices)",
        lambda: togo_line.length,
        lambda: shp_line.length,
        iters=2000,
    )
    project_point = Point(117.5, 6.25)
    shp_project_point = ShpPoint(117.5, 6.25)
    bench_case(
        "project (200-vertex linestring)",
        lambda: togo_line.project(project_point),
        lambda: shp_line.project(shp_project_point),
        iters=1000,
    )

    # Ring area/perimeter via exterior
    ring = Ring(ring_pts)
    poly = Polygon(ring)
    shp_poly = ShpPolygon(ring_pts)
    bench_case(
        "polygon area (square)",
        lambda: poly.area,
        lambda: shp_poly.area,
        iters=5000,
    )
    bench_case(
        "polygon perimeter (square)",
        lambda: poly.exterior.length,
        lambda: shp_poly.exterior.length,
        iters=5000,
    )

    # Geometry equals
    bench_case(
        "equals (point)",
        lambda: from_wkt(wkt_point).equals(from_geojson(geojson_point)),
        lambda: shp_from_wkt(wkt_point).equals(shp_from_geojson(geojson_point)),
        iters=3000,
    )

    # Unary union (polygon merge)
    bench_case(
        "unary_union (merge two polygons)",
        lambda: Geometry.unary_union(
            [from_geojson(TOGO_JSON), from_geojson(BENIN_JSON)]
        ),
        lambda: unary_union(
            [shp_from_geojson(TOGO_JSON), shp_from_geojson(BENIN_JSON)]
        ),
        iters=2000,
    )

    # Buffer operations
    buffer_point = from_wkt("POINT (0 0)")
    shp_buffer_point = shp_from_wkt("POINT (0 0)")

    buffer_line = from_wkt("LINESTRING (0 0, 10 10, 20 0)")
    shp_buffer_line = shp_from_wkt("LINESTRING (0 0, 10 10, 20 0)")

    buffer_poly = from_geojson(TOGO_JSON)
    shp_buffer_poly = shp_from_geojson(TOGO_JSON)

    bench_case(
        "buffer point (distance=1.0, quad_segs=8)",
        lambda: buffer_point.buffer(1.0, quad_segs=8),
        lambda: shp_buffer_point.buffer(1.0, quad_segs=8),
        iters=500,
    )

    bench_case(
        "buffer linestring (distance=2.0, quad_segs=8)",
        lambda: buffer_line.buffer(2.0, quad_segs=8),
        lambda: shp_buffer_line.buffer(2.0, quad_segs=8),
        iters=500,
    )

    bench_case(
        "buffer polygon (distance=1.0, quad_segs=8)",
        lambda: buffer_poly.buffer(1.0, quad_segs=8),
        lambda: shp_buffer_poly.buffer(1.0, quad_segs=8),
        iters=200,
    )

    bench_case(
        "buffer polygon (distance=1.0, quad_segs=16, custom join)",
        lambda: buffer_poly.buffer(1.0, quad_segs=16, join_style=2),
        lambda: shp_buffer_poly.buffer(1.0, quad_segs=16, join_style=2),
        iters=200,
    )

    # Simplify operations
    simplify_line = from_wkt(
        "LINESTRING (0 0, 0.1 0.1, 0.2 0.2, 0.3 0.3, 1 1, 1.1 1.1, 1.2 1.2, 2 2, 2.1 2.1, 2.2 2.2, 3 3)"
    )
    shp_simplify_line = shp_from_wkt(
        "LINESTRING (0 0, 0.1 0.1, 0.2 0.2, 0.3 0.3, 1 1, 1.1 1.1, 1.2 1.2, 2 2, 2.1 2.1, 2.2 2.2, 3 3)"
    )

    simplify_poly = from_geojson(TOGO_JSON)
    shp_simplify_poly = shp_from_geojson(TOGO_JSON)

    bench_case(
        "simplify linestring (tolerance=0.5, preserve_topology=True)",
        lambda: simplify_line.simplify(0.5, preserve_topology=True),
        lambda: shp_simplify_line.simplify(0.5, preserve_topology=True),
        iters=1000,
    )

    bench_case(
        "simplify linestring (tolerance=0.5, preserve_topology=False)",
        lambda: simplify_line.simplify(0.5, preserve_topology=False),
        lambda: shp_simplify_line.simplify(0.5, preserve_topology=False),
        iters=1000,
    )

    bench_case(
        "simplify polygon (tolerance=0.05, preserve_topology=True)",
        lambda: simplify_poly.simplify(0.05, preserve_topology=True),
        lambda: shp_simplify_poly.simplify(0.05, preserve_topology=True),
        iters=500,
    )

    bench_case(
        "simplify polygon (tolerance=0.05, preserve_topology=False)",
        lambda: simplify_poly.simplify(0.05, preserve_topology=False),
        lambda: shp_simplify_poly.simplify(0.05, preserve_topology=False),
        iters=500,
    )

    bench_case(
        "simplify polygon (tolerance=0.1, preserve_topology=True)",
        lambda: simplify_poly.simplify(0.1, preserve_topology=True),
        lambda: shp_simplify_poly.simplify(0.1, preserve_topology=True),
        iters=500,
    )

    bench_case(
        "simplify polygon (tolerance=0.1, preserve_topology=False)",
        lambda: simplify_poly.simplify(0.1, preserve_topology=False),
        lambda: shp_simplify_poly.simplify(0.1, preserve_topology=False),
        iters=500,
    )

    # Centroid operations
    centroid_point = from_wkt("POINT (1 2)")
    shp_centroid_point = shp_from_wkt("POINT (1 2)")

    centroid_line = from_wkt("LINESTRING (0 0, 10 0, 10 10)")
    shp_centroid_line = shp_from_wkt("LINESTRING (0 0, 10 0, 10 10)")

    centroid_poly = from_wkt("POLYGON ((0 0, 10 0, 10 10, 0 10, 0 0))")
    shp_centroid_poly = shp_from_wkt("POLYGON ((0 0, 10 0, 10 10, 0 10, 0 0))")

    centroid_big_poly = from_geojson(TOGO_JSON)
    shp_centroid_big_poly = shp_from_geojson(TOGO_JSON)

    bench_case(
        "centroid (point)",
        lambda: centroid_point.centroid,
        lambda: shp_centroid_point.centroid,
        iters=2000,
    )

    bench_case(
        "centroid (linestring)",
        lambda: centroid_line.centroid,
        lambda: shp_centroid_line.centroid,
        iters=1500,
    )

    bench_case(
        "centroid (polygon - square)",
        lambda: centroid_poly.centroid,
        lambda: shp_centroid_poly.centroid,
        iters=1000,
    )

    bench_case(
        "centroid (polygon - country-scale)",
        lambda: centroid_big_poly.centroid,
        lambda: shp_centroid_big_poly.centroid,
        iters=500,
    )
    centroid_multipoint = MultiPoint([(i, (i * 17) % 31) for i in range(100)])
    shp_centroid_multipoint = ShpMultiPoint([(i, (i * 17) % 31) for i in range(100)])
    centroid_multiline = MultiLineString(
        [[(i, i % 7), (i + 2, (i + 2) % 7)] for i in range(50)]
    )
    shp_centroid_multiline = ShpMultiLineString(
        [[(i, i % 7), (i + 2, (i + 2) % 7)] for i in range(50)]
    )
    centroid_multipolygon = MultiPolygon(
        [
            Polygon([(i * 3, 0), (i * 3 + 2, 0), (i * 3 + 2, 2), (i * 3, 2)])
            for i in range(25)
        ]
    )
    shp_centroid_multipolygon = ShpMultiPolygon(
        [
            ShpPolygon([(i * 3, 0), (i * 3 + 2, 0), (i * 3 + 2, 2), (i * 3, 2)])
            for i in range(25)
        ]
    )
    bench_case(
        "centroid (MultiPoint, n=100)",
        lambda: centroid_multipoint.centroid,
        lambda: shp_centroid_multipoint.centroid,
        iters=1000,
    )
    bench_case(
        "centroid (MultiLineString, n=50)",
        lambda: centroid_multiline.centroid,
        lambda: shp_centroid_multiline.centroid,
        iters=500,
    )
    bench_case(
        "centroid (MultiPolygon, n=25)",
        lambda: centroid_multipolygon.centroid,
        lambda: shp_centroid_multipolygon.centroid,
        iters=500,
    )
    bench_case(
        "centroid x/y access (polygon - square)",
        lambda: (centroid_poly.centroid.x, centroid_poly.centroid.y),
        lambda: (shp_centroid_poly.centroid.x, shp_centroid_poly.centroid.y),
        iters=1000,
    )

    # Boundary / concrete access operations
    boundary_line = LineString([(1, 2), (5, 2), (8, 9)])
    shp_boundary_line = ShpLineString([(1, 2), (5, 2), (8, 9)])
    bench_case(
        "line boundary.geoms endpoint access",
        lambda: tuple((p.x, p.y) for p in boundary_line.boundary.geoms),
        lambda: tuple((p.x, p.y) for p in shp_boundary_line.boundary.geoms),
        iters=1000,
    )

    # Convex hull operations
    convex_point = from_wkt("POINT (1 2)")
    shp_convex_point = shp_from_wkt("POINT (1 2)")

    convex_line = from_wkt("LINESTRING (0 0, 1 2, 2 0, 3 1, 4 0)")
    shp_convex_line = shp_from_wkt("LINESTRING (0 0, 1 2, 2 0, 3 1, 4 0)")

    convex_concave_poly = from_wkt("POLYGON ((0 0, 2 0, 2 2, 1 1, 0 2, 0 0))")
    shp_convex_concave_poly = shp_from_wkt("POLYGON ((0 0, 2 0, 2 2, 1 1, 0 2, 0 0))")

    convex_big_poly = from_geojson(TOGO_JSON)
    shp_convex_big_poly = shp_from_geojson(TOGO_JSON)
    convex_multipoint_points = [(float(i), float((i * 17) % 31)) for i in range(100)]
    convex_multipoint = MultiPoint(convex_multipoint_points)
    shp_convex_multipoint = ShpMultiPoint(convex_multipoint_points)
    convex_collinear_points = [(float(i), float(2 * i + 1)) for i in range(100)]
    convex_collinear_multipoint = MultiPoint(convex_collinear_points)
    shp_convex_collinear_multipoint = ShpMultiPoint(convex_collinear_points)

    bench_case(
        "convex_hull (point)",
        lambda: convex_point.convex_hull,
        lambda: shp_convex_point.convex_hull,
        iters=2000,
    )

    bench_case(
        "convex_hull (linestring)",
        lambda: convex_line.convex_hull,
        lambda: shp_convex_line.convex_hull,
        iters=1000,
    )

    bench_case(
        "convex_hull (concave polygon)",
        lambda: convex_concave_poly.convex_hull,
        lambda: shp_convex_concave_poly.convex_hull,
        iters=1000,
    )

    bench_case(
        "convex_hull (polygon - country-scale)",
        lambda: convex_big_poly.convex_hull,
        lambda: shp_convex_big_poly.convex_hull,
        iters=500,
    )
    bench_case(
        "convex_hull (MultiPoint, n=100)",
        lambda: convex_multipoint.convex_hull,
        lambda: shp_convex_multipoint.convex_hull,
        iters=1000,
    )
    bench_case(
        "convex_hull (collinear MultiPoint, n=100)",
        lambda: convex_collinear_multipoint.convex_hull,
        lambda: shp_convex_collinear_multipoint.convex_hull,
        iters=1000,
    )

    # Intersection operations
    # Overlapping polygons (typical use case)
    int_poly1 = from_wkt("POLYGON ((0 0, 2 0, 2 2, 0 2, 0 0))")
    shp_int_poly1 = shp_from_wkt("POLYGON ((0 0, 2 0, 2 2, 0 2, 0 0))")
    int_poly2 = from_wkt("POLYGON ((1 1, 3 1, 3 3, 1 3, 1 1))")
    shp_int_poly2 = shp_from_wkt("POLYGON ((1 1, 3 1, 3 3, 1 3, 1 1))")

    bench_case(
        "intersection (overlapping polygons)",
        lambda: intersection(int_poly1, int_poly2),
        lambda: shp_int_poly1.intersection(shp_int_poly2),
        iters=1000,
    )

    # Line crossing polygon
    int_line = from_wkt("LINESTRING (0 1, 3 1)")
    shp_int_line = shp_from_wkt("LINESTRING (0 1, 3 1)")
    int_poly = from_wkt("POLYGON ((1 0, 2 0, 2 2, 1 2, 1 0))")
    shp_int_poly = shp_from_wkt("POLYGON ((1 0, 2 0, 2 2, 1 2, 1 0))")

    bench_case(
        "intersection (line crossing polygon)",
        lambda: intersection(int_line, int_poly),
        lambda: shp_int_line.intersection(shp_int_poly),
        iters=1000,
    )

    # Point in polygon
    int_point = from_wkt("POINT (1.5 1.5)")
    shp_int_point = shp_from_wkt("POINT (1.5 1.5)")
    int_square = from_wkt("POLYGON ((0 0, 3 0, 3 3, 0 3, 0 0))")
    shp_int_square = shp_from_wkt("POLYGON ((0 0, 3 0, 3 3, 0 3, 0 0))")

    bench_case(
        "intersection (point in polygon)",
        lambda: intersection(int_point, int_square),
        lambda: shp_int_point.intersection(shp_int_square),
        iters=2000,
    )

    # Complex polygons (country-scale)
    int_big_poly1 = from_geojson(TOGO_JSON)
    shp_int_big_poly1 = shp_from_geojson(TOGO_JSON)
    # Create a box that overlaps with Togo
    int_big_box = from_wkt("POLYGON ((0 6, 2 6, 2 11, 0 11, 0 6))")
    shp_int_big_box = shp_from_wkt("POLYGON ((0 6, 2 6, 2 11, 0 11, 0 6))")

    bench_case(
        "intersection (complex polygon - country-scale)",
        lambda: intersection(int_big_poly1, int_big_box),
        lambda: shp_int_big_poly1.intersection(shp_int_big_box),
        iters=200,
    )

    # Crossing lines
    int_line1 = from_wkt("LINESTRING (0 0, 2 2)")
    shp_int_line1 = shp_from_wkt("LINESTRING (0 0, 2 2)")
    int_line2 = from_wkt("LINESTRING (0 2, 2 0)")
    shp_int_line2 = shp_from_wkt("LINESTRING (0 2, 2 0)")

    bench_case(
        "intersection (crossing lines)",
        lambda: intersection(int_line1, int_line2),
        lambda: shp_int_line1.intersection(shp_int_line2),
        iters=2000,
    )

    # Binary overlay operations
    union_poly1 = Polygon([(0, 0), (2, 0), (2, 2), (0, 2), (0, 0)])
    shp_union_poly1 = ShpPolygon([(0, 0), (2, 0), (2, 2), (0, 2), (0, 0)])
    union_poly2 = Polygon([(1, 1), (3, 1), (3, 3), (1, 3), (1, 1)])
    shp_union_poly2 = ShpPolygon([(1, 1), (3, 1), (3, 3), (1, 3), (1, 1)])
    disjoint_poly = Polygon([(5, 0), (6, 0), (6, 1), (5, 1), (5, 0)])
    shp_disjoint_poly = ShpPolygon([(5, 0), (6, 0), (6, 1), (5, 1), (5, 0)])

    bench_case(
        "union (overlapping polygons)",
        lambda: union(union_poly1, union_poly2),
        lambda: shp_union_poly1.union(shp_union_poly2),
        iters=1000,
    )
    bench_case(
        "union (disjoint polygons)",
        lambda: union(union_poly1, disjoint_poly),
        lambda: shp_union_poly1.union(shp_disjoint_poly),
        iters=1000,
    )
    bench_case(
        "difference (polygon minus polygon)",
        lambda: difference(union_poly1, union_poly2),
        lambda: shp_union_poly1.difference(shp_union_poly2),
        iters=1000,
    )

    # Nearest points operations
    from shapely.ops import nearest_points as shp_nearest_points

    # Point to point
    np_point1 = from_wkt("POINT (0 0)")
    shp_np_point1 = shp_from_wkt("POINT (0 0)")
    np_point2 = from_wkt("POINT (10 10)")
    shp_np_point2 = shp_from_wkt("POINT (10 10)")

    bench_case(
        "nearest_points (point to point)",
        lambda: nearest_points(np_point1, np_point2),
        lambda: (
            shp_nearest_points(shp_np_point1, shp_np_point2)
            if shp_nearest_points
            else None
        ),
        iters=1000,
    )

    # Point to linestring
    np_point = from_wkt("POINT (0 0)")
    shp_np_point = shp_from_wkt("POINT (0 0)")
    np_line = from_wkt("LINESTRING (1 1, 5 5, 10 1)")
    shp_np_line = shp_from_wkt("LINESTRING (1 1, 5 5, 10 1)")

    bench_case(
        "nearest_points (point to linestring)",
        lambda: nearest_points(np_point, np_line),
        lambda: (
            shp_nearest_points(shp_np_point, shp_np_line)
            if shp_nearest_points
            else None
        ),
        iters=500,
    )

    # Point to polygon
    np_point_poly = from_wkt("POINT (0 0)")
    shp_np_point_poly = shp_from_wkt("POINT (0 0)")
    np_poly = from_wkt("POLYGON ((1 1, 5 1, 5 5, 1 5, 1 1))")
    shp_np_poly = shp_from_wkt("POLYGON ((1 1, 5 1, 5 5, 1 5, 1 1))")

    bench_case(
        "nearest_points (point to polygon)",
        lambda: nearest_points(np_point_poly, np_poly),
        lambda: (
            shp_nearest_points(shp_np_point_poly, shp_np_poly)
            if shp_nearest_points
            else None
        ),
        iters=500,
    )

    # Polygon to polygon
    np_poly1 = from_wkt("POLYGON ((0 0, 2 0, 2 2, 0 2, 0 0))")
    shp_np_poly1 = shp_from_wkt("POLYGON ((0 0, 2 0, 2 2, 0 2, 0 0))")
    np_poly2 = from_wkt("POLYGON ((5 5, 8 5, 8 8, 5 8, 5 5))")
    shp_np_poly2 = shp_from_wkt("POLYGON ((5 5, 8 5, 8 8, 5 8, 5 5))")

    bench_case(
        "nearest_points (polygon to polygon)",
        lambda: nearest_points(np_poly1, np_poly2),
        lambda: (
            shp_nearest_points(shp_np_poly1, shp_np_poly2)
            if shp_nearest_points
            else None
        ),
        iters=500,
    )

    # Point to linestring
    sl_point = from_wkt("POINT (0 0)")
    shp_sl_point = shp_from_wkt("POINT (0 0)")
    sl_line = from_wkt("LINESTRING (1 1, 5 5, 10 1)")
    shp_sl_line = shp_from_wkt("LINESTRING (1 1, 5 5, 10 1)")

    bench_case(
        "shortest_line (point to linestring)",
        lambda: shortest_line(sl_point, sl_line),
        lambda: (
            shp_shortest_line(shp_sl_point, shp_sl_line) if shp_shortest_line else None
        ),
        iters=500,
    )

    # Point to polygon
    sl_point_poly = from_wkt("POINT (0 0)")
    shp_sl_point_poly = shp_from_wkt("POINT (0 0)")
    sl_poly = from_wkt("POLYGON ((1 1, 5 1, 5 5, 1 5, 1 1))")
    shp_sl_poly = shp_from_wkt("POLYGON ((1 1, 5 1, 5 5, 1 5, 1 1))")

    bench_case(
        "shortest_line (point to polygon)",
        lambda: shortest_line(sl_point_poly, sl_poly),
        lambda: (
            shp_shortest_line(shp_sl_point_poly, shp_sl_poly)
            if shp_shortest_line
            else None
        ),
        iters=500,
    )

    # Polygon to polygon
    sl_poly1 = from_wkt("POLYGON ((0 0, 2 0, 2 2, 0 2, 0 0))")
    shp_sl_poly1 = shp_from_wkt("POLYGON ((0 0, 2 0, 2 2, 0 2, 0 0))")
    sl_poly2 = from_wkt("POLYGON ((5 5, 8 5, 8 8, 5 8, 5 5))")
    shp_sl_poly2 = shp_from_wkt("POLYGON ((5 5, 8 5, 8 8, 5 8, 5 5))")

    bench_case(
        "shortest_line (polygon to polygon)",
        lambda: shortest_line(sl_poly1, sl_poly2),
        lambda: (
            shp_shortest_line(shp_sl_poly1, shp_sl_poly2) if shp_shortest_line else None
        ),
        iters=500,
    )

    # Transform operations
    import math

    # Simple translation function
    def translate(x, y):
        return x + 1.5, y + 2.5

    # Scaling function
    def scale(x, y):
        return x * 2.0, y * 3.0

    # Rotation function
    def rotate_45(x, y):
        angle = math.pi / 4
        cos_a, sin_a = math.cos(angle), math.sin(angle)
        return (x * cos_a - y * sin_a), (x * sin_a + y * cos_a)

    transform_point = from_wkt("POINT (0 0)")
    shp_transform_point = shp_from_wkt("POINT (0 0)")

    transform_line = from_wkt(
        "LINESTRING (0 0, 1 1, 2 2, 3 3, 4 4, 5 5, 6 6, 7 7, 8 8, 9 9)"
    )
    shp_transform_line = shp_from_wkt(
        "LINESTRING (0 0, 1 1, 2 2, 3 3, 4 4, 5 5, 6 6, 7 7, 8 8, 9 9)"
    )

    transform_poly = from_geojson(TOGO_JSON)
    shp_transform_poly = shp_from_geojson(TOGO_JSON)

    bench_case(
        "transform point (translate)",
        lambda: transform(translate, transform_point),
        lambda: shp_transform(translate, shp_transform_point),
        iters=1000,
    )

    bench_case(
        "transform linestring (scale)",
        lambda: transform(scale, transform_line),
        lambda: shp_transform(scale, shp_transform_line),
        iters=500,
    )

    bench_case(
        "transform polygon (rotate 45°)",
        lambda: transform(rotate_45, transform_poly),
        lambda: shp_transform(rotate_45, shp_transform_poly),
        iters=200,
    )

    # Force 2D operations
    # Point with Z
    force_2d_point = from_wkt("POINT (1 2 3)")
    shp_force_2d_point = (
        shp_from_wkt("POINT Z (1 2 3)")
        if HAVE_SHAPELY2
        else shp_from_wkt("POINT (1 2)")
    )

    def drop_z_point():
        return (
            ShpPoint(next((x, y) for x, y, *_ in [shp_force_2d_point.coords[0]]))
            if hasattr(shp_force_2d_point, "has_z")
            else shp_force_2d_point
        )

    bench_case(
        "force_2d (point with Z)",
        lambda: force_2d(force_2d_point),
        drop_z_point,
        iters=2000,
    )

    # LineString with Z
    force_2d_line = from_wkt("LINESTRING (0 0 0, 1 1 1, 2 2 2, 3 3 3, 4 4 4)")
    shp_force_2d_line = (
        shp_from_wkt("LINESTRING Z (0 0 0, 1 1 1, 2 2 2, 3 3 3, 4 4 4)")
        if HAVE_SHAPELY2
        else shp_from_wkt("LINESTRING (0 0, 1 1, 2 2, 3 3, 4 4)")
    )

    def drop_z_line():
        if hasattr(shp_force_2d_line, "has_z") and shp_force_2d_line.has_z:
            return ShpLineString([(x, y) for x, y, *_ in shp_force_2d_line.coords])
        return shp_force_2d_line

    bench_case(
        "force_2d (linestring with Z)",
        lambda: force_2d(force_2d_line),
        drop_z_line,
        iters=1000,
    )

    # Polygon with Z
    force_2d_poly = from_geojson(TOGO_JSON)
    shp_force_2d_poly = shp_from_geojson(TOGO_JSON)

    def drop_z_poly():
        if hasattr(shp_force_2d_poly, "has_z") and shp_force_2d_poly.has_z:
            exterior = [(x, y) for x, y, *_ in shp_force_2d_poly.exterior.coords]
            interiors = [
                [(x, y) for x, y, *_ in r.coords] for r in shp_force_2d_poly.interiors
            ]
            return ShpPolygon(exterior, interiors)
        return shp_force_2d_poly

    bench_case(
        "force_2d (polygon with Z)",
        lambda: force_2d(force_2d_poly),
        drop_z_poly,
        iters=500,
    )

    # 1. MultiPoint creation (Testing fast paths for Point objects and tuples)
    num_pts = 100
    list_of_tuples = [(float(i), float(i)) for i in range(num_pts)]
    list_of_togo_points = [Point(x, y) for x, y in list_of_tuples]
    list_of_shp_points = [ShpPoint(x, y) for x, y in list_of_tuples]

    bench_case(
        "MultiPoint from list of tuples (n=100)",
        lambda: MultiPoint(list_of_tuples),
        lambda: ShpMultiPoint(list_of_tuples),
        iters=1000,
    )
    bench_case(
        "MultiPoint from list of Point objects (n=100)",
        lambda: MultiPoint(list_of_togo_points),
        lambda: ShpMultiPoint(list_of_shp_points),
        iters=1000,
    )

    # 2. __geo_interface__ caching (Testing the speed of repeated access)
    geo_togo = from_geojson(TOGO_JSON)
    # Ensure it's cached once first (warmup handles this, but let's be explicit about what we bench)
    _ = geo_togo.__geo_interface__

    geo_shp = shp_from_geojson(TOGO_JSON)

    bench_case(
        "__geo_interface__ access (cached/repeated)",
        lambda: geo_togo.__geo_interface__,
        lambda: (
            geo_shp.__geo_interface__
            if hasattr(geo_shp, "__geo_interface__")
            else shp_mapping(geo_shp)
        ),
        iters=5000,
    )

    # 3. GeometryCollection creation (Testing factory method optimizations)
    num_geoms = 50
    gc_togo_elements = []
    gc_shp_elements = []
    for i in range(num_geoms):
        if i % 3 == 0:
            gc_togo_elements.append(Point(i, i))
            gc_shp_elements.append(ShpPoint(i, i))
        elif i % 3 == 1:
            gc_togo_elements.append(LineString([(i, i), (i + 1, i + 1)]))
            gc_shp_elements.append(ShpLineString([(i, i), (i + 1, i + 1)]))
        else:
            gc_togo_elements.append(
                Polygon([(i, i), (i + 1, i), (i + 1, i + 1), (i, i + 1), (i, i)])
            )
            gc_shp_elements.append(
                ShpPolygon([(i, i), (i + 1, i), (i + 1, i + 1), (i, i + 1), (i, i)])
            )

    bench_case(
        "GeometryCollection from mixed elements (n=50)",
        lambda: GeometryCollection(gc_togo_elements),
        lambda: ShpGeometryCollection(gc_shp_elements),
        iters=500,
    )

    togo_wins = sum(1 for r in BENCH_RESULTS if r["winner"] == "togo")
    shp_wins = sum(1 for r in BENCH_RESULTS if r["winner"] == "shapely")
    ties = sum(1 for r in BENCH_RESULTS if r["winner"] == "tie")
    print("\nSummary:")
    print(f"  togo wins: {togo_wins}")
    print(f"  shapely wins: {shp_wins}")
    print(f"  ties: {ties}")

    if shp_wins > 0:
        print("\nCases where Shapely was faster:")
        for r in BENCH_RESULTS:
            if r["winner"] == "shapely":
                print(f"  - {r['name']} ({r['speedup']:.2f}x)")

    print("\nNote: Results are rough microbenchmarks. Real-world performance can vary.")


if __name__ == "__main__":
    main()
