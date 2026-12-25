# cython: language_level=3
cdef extern from "tg.h":
    cdef struct tg_geom:
        pass
    cdef struct tg_point:
        double x
        double y
    cdef struct tg_rect:
        tg_point min
        tg_point max
    cdef struct tg_ring:
        pass
    cdef struct tg_poly:
        pass
    cdef struct tg_segment:
        tg_point a
        tg_point b
    cdef struct tg_line:
        pass
    ctypedef int bool

    # Enum for tg_index
    cdef enum tg_index:
        TG_DEFAULT
        TG_NONE
        TG_NATURAL
        TG_YSTRIPES

    # Constructors
    tg_geom *tg_geom_clone(const tg_geom *geom)
    tg_geom *tg_geom_copy(const tg_geom *geom)
    tg_geom *tg_parse_wkt(const char *wkt)
    tg_geom *tg_parse_geojson(const char *geojson)
    tg_geom *tg_parse_wkb(const unsigned char *wkb, size_t len)
    tg_geom *tg_parse_hex(const char *hex)
    void tg_geom_free(tg_geom *geom)
    const char *tg_geom_error(const tg_geom *geom)

    # Accessors
    int tg_geom_typeof(const tg_geom *geom)
    const char *tg_geom_type_string(int type)
    tg_rect tg_geom_rect(const tg_geom *geom)
    int tg_geom_is_feature(const tg_geom *geom)
    int tg_geom_is_featurecollection(const tg_geom *geom)
    int tg_geom_is_empty(const tg_geom *geom)
    int tg_geom_dims(const tg_geom *geom)
    int tg_geom_has_z(const tg_geom *geom)
    int tg_geom_has_m(const tg_geom *geom)
    double tg_geom_z(const tg_geom *geom)
    double tg_geom_m(const tg_geom *geom)
    size_t tg_geom_memsize(const tg_geom *geom)
    int tg_geom_num_points(const tg_geom *geom)
    int tg_geom_num_lines(const tg_geom *geom)
    int tg_geom_num_polys(const tg_geom *geom)
    int tg_geom_num_geometries(const tg_geom *geom)

    # Predicates
    int tg_geom_equals(const tg_geom *a, const tg_geom *b)
    int tg_geom_disjoint(const tg_geom *a, const tg_geom *b)
    int tg_geom_contains(const tg_geom *a, const tg_geom *b)
    int tg_geom_within(const tg_geom *a, const tg_geom *b)
    int tg_geom_covers(const tg_geom *a, const tg_geom *b)
    int tg_geom_coveredby(const tg_geom *a, const tg_geom *b)
    int tg_geom_touches(const tg_geom *a, const tg_geom *b)
    int tg_geom_intersects(const tg_geom *a, const tg_geom *b)

    # Writing
    size_t tg_geom_wkt(const tg_geom *geom, char *dst, size_t n)
    size_t tg_geom_geojson(const tg_geom *geom, char *dst, size_t n)
    size_t tg_geom_wkb(const tg_geom *geom, unsigned char *dst, size_t n)
    size_t tg_geom_hex(const tg_geom *geom, char *dst, size_t n)
    size_t tg_geom_geobin(const tg_geom *geom, unsigned char *dst, size_t n)

    # --- Point functions ---
    tg_rect tg_point_rect(tg_point point)
    bint tg_point_intersects_rect(tg_point a, tg_rect b)

    # --- Segment functions ---
    tg_rect tg_segment_rect(tg_segment s)
    bint tg_segment_intersects_segment(tg_segment a, tg_segment b)

    # --- Rect functions ---
    tg_rect tg_rect_expand(tg_rect rect, tg_rect other)
    tg_rect tg_rect_expand_point(tg_rect rect, tg_point point)
    tg_point tg_rect_center(tg_rect rect)
    bint tg_rect_intersects_rect(tg_rect a, tg_rect b)
    bint tg_rect_intersects_point(tg_rect a, tg_point b)

    # --- Ring functions ---
    tg_ring *tg_ring_new(const tg_point *points, int npoints)
    tg_ring *tg_ring_new_ix(const tg_point *points, int npoints, tg_index ix)
    void tg_ring_free(tg_ring *ring)
    tg_ring *tg_ring_clone(const tg_ring *ring)
    tg_ring *tg_ring_copy(const tg_ring *ring)
    size_t tg_ring_memsize(const tg_ring *ring)
    tg_rect tg_ring_rect(const tg_ring *ring)
    int tg_ring_num_points(const tg_ring *ring)
    tg_point tg_ring_point_at(const tg_ring *ring, int index)
    const tg_point *tg_ring_points(const tg_ring *ring)
    int tg_ring_num_segments(const tg_ring *ring)
    tg_segment tg_ring_segment_at(const tg_ring *ring, int index)
    bint tg_ring_convex(const tg_ring *ring)
    bint tg_ring_clockwise(const tg_ring *ring)
    int tg_ring_index_spread(const tg_ring *ring)
    int tg_ring_index_num_levels(const tg_ring *ring)
    int tg_ring_index_level_num_rects(const tg_ring *ring, int levelidx)
    tg_rect tg_ring_index_level_rect(const tg_ring *ring, int levelidx, int rectidx)
    bint tg_ring_nearest_segment(
        const tg_ring *ring,
        double (*rect_dist)(tg_rect rect, int *more, void *udata),
        double (*seg_dist)(tg_segment seg, int *more, void *udata),
        bint (*iter)(tg_segment seg, double dist, int index, void *udata),
        void *udata
    )
    void tg_ring_line_search(
        const tg_ring *a, const tg_line *b,
        bint (*iter)(tg_segment aseg, int aidx, tg_segment bseg, int bidx, void *udata),
        void *udata
    )
    void tg_ring_ring_search(
        const tg_ring *a, const tg_ring *b,
        bint (*iter)(tg_segment aseg, int aidx, tg_segment bseg, int bidx, void *udata),
        void *udata
    )
    double tg_ring_area(const tg_ring *ring)
    double tg_ring_perimeter(const tg_ring *ring)

    # --- Line functions ---
    tg_line *tg_line_new(const tg_point *points, int npoints)
    tg_line *tg_line_new_ix(const tg_point *points, int npoints, tg_index ix)
    void tg_line_free(tg_line *line)
    tg_line *tg_line_clone(const tg_line *line)
    tg_line *tg_line_copy(const tg_line *line)
    size_t tg_line_memsize(const tg_line *line)
    tg_rect tg_line_rect(const tg_line *line)
    int tg_line_num_points(const tg_line *line)
    const tg_point *tg_line_points(const tg_line *line)
    tg_point tg_line_point_at(const tg_line *line, int index)
    int tg_line_num_segments(const tg_line *line)
    tg_segment tg_line_segment_at(const tg_line *line, int index)
    bint tg_line_clockwise(const tg_line *line)
    int tg_line_index_spread(const tg_line *line)
    int tg_line_index_num_levels(const tg_line *line)
    int tg_line_index_level_num_rects(const tg_line *line, int levelidx)
    tg_rect tg_line_index_level_rect(const tg_line *line, int levelidx, int rectidx)
    bint tg_line_nearest_segment(
        const tg_line *line,
        double (*rect_dist)(tg_rect rect, int *more, void *udata),
        double (*seg_dist)(tg_segment seg, int *more, void *udata),
        bint (*iter)(tg_segment seg, double dist, int index, void *udata),
        void *udata
    )
    void tg_line_line_search(
        const tg_line *a, const tg_line *b,
        bint (*iter)(tg_segment aseg, int aidx, tg_segment bseg, int bidx, void *udata),
        void *udata
    )
    double tg_line_length(const tg_line *line)

cdef extern from "stdlib.h":
    void qsort(void *base, size_t nmemb, size_t size, int (*compar)(const void *, const void *))

    # --- Poly functions ---
    tg_poly *tg_poly_new(
        const tg_ring *exterior, const tg_ring *const holes[], int nholes
    )
    void tg_poly_free(tg_poly *poly)
    tg_poly *tg_poly_clone(const tg_poly *poly)
    tg_poly *tg_poly_copy(const tg_poly *poly)
    size_t tg_poly_memsize(const tg_poly *poly)
    const tg_ring *tg_poly_exterior(const tg_poly *poly)
    int tg_poly_num_holes(const tg_poly *poly)
    const tg_ring *tg_poly_hole_at(const tg_poly *poly, int index)
    tg_rect tg_poly_rect(const tg_poly *poly)
    bint tg_poly_clockwise(const tg_poly *poly)

    # --- Global environment functions ---
    void tg_env_set_allocator(
        void *(*malloc)(size_t), void *(*realloc)(void*, size_t), void (*free)(void*)
    )
    void tg_env_set_index(tg_index ix)
    void tg_env_set_index_spread(int spread)
    void tg_env_set_print_fixed_floats(bint print)

    tg_geom *tg_geom_new_point(tg_point point)
    tg_geom *tg_geom_new_polygon(const tg_poly *poly)
    # New multi-geometry constructors
    tg_geom *tg_geom_new_multipoint(const tg_point *points, int npoints)
    tg_geom *tg_geom_new_multilinestring(const tg_line *const lines[], int nlines)
    tg_geom *tg_geom_new_multipolygon(const tg_poly *const polys[], int npolys)
    tg_geom *tg_geom_new_geometrycollection(const tg_geom *const geoms[], int ngeoms)
    tg_geom *tg_geom_new_multipoint_empty()
    tg_geom *tg_geom_new_multilinestring_empty()
    tg_geom *tg_geom_new_multipolygon_empty()
    tg_geom *tg_geom_new_geometrycollection_empty()
    tg_geom *tg_geom_new_linestring(const tg_line *line)
    tg_point tg_geom_point(const tg_geom *geom)
    tg_point tg_geom_point_at(const tg_geom *geom, int index)
    const tg_line *tg_geom_line(const tg_geom *geom)
    const tg_poly *tg_geom_poly(const tg_geom *geom)
    const tg_geom *tg_geom_geometry_at(const tg_geom *geom, int index)
    const tg_line *tg_geom_line_at(const tg_geom *geom, int index)
    const tg_poly *tg_geom_poly_at(const tg_geom *geom, int index)

cdef extern from "geos_c.h":
    ctypedef void *GEOSContextHandle_t
    ctypedef void *GEOSGeometry
    ctypedef void *GEOSCoordSequence
    GEOSContextHandle_t GEOS_init_r()
    void GEOS_finish_r(GEOSContextHandle_t handle)
    void GEOSGeom_destroy_r(GEOSContextHandle_t handle, GEOSGeometry *g)
    void GEOSCoordSeq_destroy_r(GEOSContextHandle_t handle, GEOSCoordSequence *seq)
    GEOSGeometry *GEOSUnaryUnion(const GEOSGeometry *g)
    GEOSGeometry *GEOSUnaryUnion_r(GEOSContextHandle_t handle, const GEOSGeometry *g)
    GEOSGeometry *GEOSBufferWithStyle_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g, double width,
        int quadSegs, int endCapStyle, int joinStyle, double mitreLimit
    )
    char GEOSisValid_r(GEOSContextHandle_t handle, const GEOSGeometry *g)
    GEOSGeometry *GEOSSimplify_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g, double tolerance
    )
    GEOSGeometry *GEOSTopologyPreserveSimplify_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g, double tolerance
    )
    GEOSCoordSequence *GEOSNearestPoints_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g1, const GEOSGeometry *g2
    )
    int GEOSCoordSeq_getSize_r(
        GEOSContextHandle_t handle, const GEOSCoordSequence *seq, unsigned int *size
    )
    int GEOSCoordSeq_getXY_r(
        GEOSContextHandle_t handle, const GEOSCoordSequence *seq, unsigned int i,
        double *x, double *y
    )
    GEOSGeometry *GEOSGetCentroid_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g
    )
    GEOSGeometry *GEOSConvexHull_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g
    )
    GEOSGeometry *GEOSIntersection_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g1, const GEOSGeometry *g2
    )
    GEOSGeometry *GEOSUnion_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g1, const GEOSGeometry *g2
    )
    GEOSGeometry *GEOSDifference_r(
        GEOSContextHandle_t handle, const GEOSGeometry *g1, const GEOSGeometry *g2
    )
    double GEOSProject_r(
        GEOSContextHandle_t handle, const GEOSGeometry *line, const GEOSGeometry *point
    )

cdef extern from "tgx.h":
    GEOSGeometry *tg_geom_to_geos(GEOSContextHandle_t handle, const tg_geom *geom)
    tg_geom *tg_geom_from_geos(GEOSContextHandle_t handle, GEOSGeometry *geom)
    tg_geom *tg_geom_to_meters_grid(const tg_geom *geom, tg_point origin)
    tg_geom *tg_geom_from_meters_grid(const tg_geom *geom, tg_point origin)


from libc.limits cimport INT_MAX
from libc.math cimport floor, hypot, isfinite
from libc.stdlib cimport malloc, free
import json as _json
import threading as _threading


cdef class _ThreadGEOSContext:
    cdef GEOSContextHandle_t handle

    def __cinit__(self):
        self.handle = GEOS_init_r()

    def __dealloc__(self):
        if self.handle != NULL:
            GEOS_finish_r(self.handle)


cdef object _geos_context_local = _threading.local()


cdef GEOSContextHandle_t _get_geos_context() except? NULL:
    cdef object holder
    try:
        holder = _geos_context_local.context
    except AttributeError:
        holder = _ThreadGEOSContext()
        if (<_ThreadGEOSContext>holder).handle == NULL:
            return NULL
        _geos_context_local.context = holder
    return (<_ThreadGEOSContext>holder).handle


cdef double _line_project(
    const tg_line *line, tg_point point, double *total_length
) noexcept:
    cdef int n = tg_line_num_points(line)
    cdef const tg_point *points = tg_line_points(line)
    cdef int i
    cdef double dx, dy, length_squared, segment_length, fraction
    cdef double px, py, distance_squared, best_distance_squared = -1.0
    cdef double distance_along = 0.0, best_distance_along = 0.0

    for i in range(1, n):
        dx = points[i].x - points[i - 1].x
        dy = points[i].y - points[i - 1].y
        length_squared = dx * dx + dy * dy
        segment_length = hypot(dx, dy)
        if length_squared == 0.0:
            fraction = 0.0
        else:
            fraction = (
                (point.x - points[i - 1].x) * dx
                + (point.y - points[i - 1].y) * dy
            ) / length_squared
            if fraction < 0.0:
                fraction = 0.0
            elif fraction > 1.0:
                fraction = 1.0

        px = point.x - (points[i - 1].x + fraction * dx)
        py = point.y - (points[i - 1].y + fraction * dy)
        distance_squared = px * px + py * py
        if best_distance_squared < 0.0 or distance_squared < best_distance_squared:
            best_distance_squared = distance_squared
            best_distance_along = distance_along + fraction * segment_length
        distance_along += segment_length
    total_length[0] = distance_along
    return best_distance_along


cdef void _line_nearest_point(
    const tg_line *line, tg_point point, double *nearest_x, double *nearest_y
) noexcept:
    cdef int n = tg_line_num_points(line)
    cdef const tg_point *points = tg_line_points(line)
    cdef int i
    cdef double dx, dy, length_squared, fraction
    cdef double px, py, distance_squared, best_distance_squared = -1.0
    cdef double x, y

    for i in range(1, n):
        dx = points[i].x - points[i - 1].x
        dy = points[i].y - points[i - 1].y
        length_squared = dx * dx + dy * dy
        if length_squared == 0.0:
            fraction = 0.0
        else:
            fraction = (
                (point.x - points[i - 1].x) * dx
                + (point.y - points[i - 1].y) * dy
            ) / length_squared
            if fraction < 0.0:
                fraction = 0.0
            elif fraction > 1.0:
                fraction = 1.0
        x = points[i - 1].x + fraction * dx
        y = points[i - 1].y + fraction * dy
        px = point.x - x
        py = point.y - y
        distance_squared = px * px + py * py
        if best_distance_squared < 0.0 or distance_squared < best_distance_squared:
            best_distance_squared = distance_squared
            nearest_x[0] = x
            nearest_y[0] = y


cdef bint _line_centroid(
    const tg_line *line, double *x, double *y, double *weight
) noexcept:
    cdef int n = tg_line_num_points(line)
    cdef const tg_point *points = tg_line_points(line)
    cdef double dx, dy, length, x0, y0
    cdef double total = 0.0, xsum = 0.0, ysum = 0.0
    cdef int i
    if n == 0:
        return False
    x0 = points[0].x
    y0 = points[0].y
    for i in range(1, n):
        dx = points[i].x - points[i - 1].x
        dy = points[i].y - points[i - 1].y
        length = hypot(dx, dy)
        total += length
        xsum += ((points[i].x + points[i - 1].x) * 0.5 - x0) * length
        ysum += ((points[i].y + points[i - 1].y) * 0.5 - y0) * length
    if total == 0.0:
        return False
    x[0] = x0 + xsum / total
    y[0] = y0 + ysum / total
    weight[0] = total
    return True


cdef bint _ring_centroid(
    const tg_ring *ring, double *x, double *y, double *area
) noexcept:
    cdef int n = tg_ring_num_points(ring)
    cdef const tg_point *points = tg_ring_points(ring)
    cdef double cross, cross_sum = 0.0, xsum = 0.0, ysum = 0.0
    cdef double x1, y1, x2, y2, x0, y0
    cdef int i
    if n == 0:
        return False
    x0 = points[0].x
    y0 = points[0].y
    for i in range(1, n):
        x1 = points[i - 1].x - x0
        y1 = points[i - 1].y - y0
        x2 = points[i].x - x0
        y2 = points[i].y - y0
        cross = x1 * y2 - x2 * y1
        cross_sum += cross
        xsum += (x1 + x2) * cross
        ysum += (y1 + y2) * cross
    if cross_sum == 0.0:
        return False
    x[0] = x0 + xsum / (3.0 * cross_sum)
    y[0] = y0 + ysum / (3.0 * cross_sum)
    area[0] = abs(cross_sum) * 0.5
    return True


cdef bint _poly_centroid(
    const tg_poly *poly, double *x, double *y, double *area_out
) noexcept:
    cdef int n_holes = tg_poly_num_holes(poly)
    cdef int i
    cdef double cx, cy, area, total_area = 0.0, xsum = 0.0, ysum = 0.0
    if not _ring_centroid(tg_poly_exterior(poly), &cx, &cy, &area):
        return False
    total_area = area
    xsum = cx * area
    ysum = cy * area
    for i in range(n_holes):
        if not _ring_centroid(tg_poly_hole_at(poly, i), &cx, &cy, &area):
            continue
        total_area -= area
        xsum -= cx * area
        ysum -= cy * area
    if total_area <= 0.0:
        return False
    x[0] = xsum / total_area
    y[0] = ysum / total_area
    area_out[0] = total_area
    return True


cdef tg_geom *_simplify_line(const tg_line *line, double tolerance) except NULL:
    cdef int n = tg_line_num_points(line)
    cdef const tg_point *points = tg_line_points(line)
    cdef unsigned char *keep = NULL
    cdef int *starts = NULL
    cdef int *ends = NULL
    cdef tg_point *simplified_points = NULL
    cdef tg_line *simplified_line = NULL
    cdef tg_geom *result = NULL
    cdef int stack_size = 0
    cdef int start, end, index, output_count = 0
    cdef int i
    cdef double tolerance_squared = tolerance * tolerance
    cdef double dx, dy, length_squared, projection, px, py, distance_squared
    cdef double max_distance_squared

    if n <= 2:
        result = tg_geom_new_linestring(line)
        if result == NULL:
            raise MemoryError("Failed to clone LineString during simplify")
        return result
    if (<size_t>n) > ((<size_t>-1) // sizeof(int)) or (
        <size_t>n
    ) > ((<size_t>-1) // sizeof(tg_point)):
        raise OverflowError("LineString has too many points to simplify")

    keep = <unsigned char *>malloc(<size_t>n * sizeof(unsigned char))
    starts = <int *>malloc(<size_t>n * sizeof(int))
    ends = <int *>malloc(<size_t>n * sizeof(int))
    if keep == NULL or starts == NULL or ends == NULL:
        free(keep)
        free(starts)
        free(ends)
        raise MemoryError("Failed to allocate LineString simplify workspace")

    for i in range(n):
        keep[i] = 0
    keep[0] = 1
    keep[n - 1] = 1
    starts[stack_size] = 0
    ends[stack_size] = n - 1
    stack_size += 1

    while stack_size > 0:
        stack_size -= 1
        start = starts[stack_size]
        end = ends[stack_size]
        dx = points[end].x - points[start].x
        dy = points[end].y - points[start].y
        length_squared = dx * dx + dy * dy
        max_distance_squared = -1.0
        index = -1
        for i in range(start + 1, end):
            if length_squared == 0.0:
                px = points[i].x - points[start].x
                py = points[i].y - points[start].y
                distance_squared = px * px + py * py
            else:
                projection = (
                    (points[i].x - points[start].x) * dx
                    + (points[i].y - points[start].y) * dy
                ) / length_squared
                if projection < 0.0:
                    projection = 0.0
                elif projection > 1.0:
                    projection = 1.0
                px = points[i].x - (points[start].x + projection * dx)
                py = points[i].y - (points[start].y + projection * dy)
                distance_squared = px * px + py * py
            if distance_squared > max_distance_squared:
                max_distance_squared = distance_squared
                index = i
        if index >= 0 and max_distance_squared > tolerance_squared:
            keep[index] = 1
            starts[stack_size] = start
            ends[stack_size] = index
            starts[stack_size + 1] = index
            ends[stack_size + 1] = end
            stack_size += 2

    for i in range(n):
        if keep[i]:
            output_count += 1
    simplified_points = <tg_point *>malloc(<size_t>output_count * sizeof(tg_point))
    if simplified_points == NULL:
        free(keep)
        free(starts)
        free(ends)
        raise MemoryError("Failed to allocate simplified LineString")
    output_count = 0
    for i in range(n):
        if keep[i]:
            simplified_points[output_count] = points[i]
            output_count += 1
    simplified_line = tg_line_new(simplified_points, output_count)
    free(simplified_points)
    free(keep)
    free(starts)
    free(ends)
    if simplified_line == NULL:
        raise MemoryError("Failed to create simplified LineString")
    result = tg_geom_new_linestring(simplified_line)
    tg_line_free(simplified_line)
    if result == NULL:
        raise MemoryError("Failed to create simplified geometry")
    return result


cdef tg_geom *_convex_hull_small(const tg_point *points, int n) except? NULL:
    cdef tg_point sorted_points[64]
    cdef tg_point hull[130]
    cdef tg_line *line = NULL
    cdef tg_ring *ring = NULL
    cdef tg_poly *poly = NULL
    cdef tg_geom *result = NULL
    cdef tg_point point
    cdef int i, j, unique_count = 0, hull_count = 0, lower_count
    cdef double x, y, cross

    if n < 1 or n > 64:
        return NULL
    for i in range(n):
        x = points[i].x
        y = points[i].y
        if (
            x < -33554432.0
            or x > 33554432.0
            or y < -33554432.0
            or y > 33554432.0
            or floor(x) != x
            or floor(y) != y
        ):
            return NULL
        sorted_points[i] = points[i]

    for i in range(1, n):
        point = sorted_points[i]
        j = i
        while j > 0 and (
            sorted_points[j - 1].x > point.x
            or (
                sorted_points[j - 1].x == point.x
                and sorted_points[j - 1].y > point.y
            )
        ):
            sorted_points[j] = sorted_points[j - 1]
            j -= 1
        sorted_points[j] = point

    for i in range(n):
        if (
            unique_count == 0
            or sorted_points[i].x != sorted_points[unique_count - 1].x
            or sorted_points[i].y != sorted_points[unique_count - 1].y
        ):
            sorted_points[unique_count] = sorted_points[i]
            unique_count += 1

    if unique_count == 1:
        result = tg_geom_new_point(sorted_points[0])
        if result == NULL:
            raise MemoryError("Failed to create convex hull Point")
        return result
    if unique_count == 2:
        line = tg_line_new(sorted_points, 2)
        if line == NULL:
            raise MemoryError("Failed to create convex hull LineString")
        result = tg_geom_new_linestring(line)
        tg_line_free(line)
        if result == NULL:
            raise MemoryError("Failed to create convex hull geometry")
        return result

    for i in range(unique_count):
        while hull_count >= 2:
            cross = (
                (hull[hull_count - 1].x - hull[hull_count - 2].x)
                * (sorted_points[i].y - hull[hull_count - 2].y)
                - (hull[hull_count - 1].y - hull[hull_count - 2].y)
                * (sorted_points[i].x - hull[hull_count - 2].x)
            )
            if cross > 0.0:
                break
            hull_count -= 1
        hull[hull_count] = sorted_points[i]
        hull_count += 1

    lower_count = hull_count
    for i in range(unique_count - 2, -1, -1):
        while hull_count > lower_count:
            cross = (
                (hull[hull_count - 1].x - hull[hull_count - 2].x)
                * (sorted_points[i].y - hull[hull_count - 2].y)
                - (hull[hull_count - 1].y - hull[hull_count - 2].y)
                * (sorted_points[i].x - hull[hull_count - 2].x)
            )
            if cross > 0.0:
                break
            hull_count -= 1
        hull[hull_count] = sorted_points[i]
        hull_count += 1
    hull_count -= 1

    if hull_count == 2:
        line = tg_line_new(hull, 2)
        if line == NULL:
            raise MemoryError("Failed to create convex hull LineString")
        result = tg_geom_new_linestring(line)
        tg_line_free(line)
        if result == NULL:
            raise MemoryError("Failed to create convex hull geometry")
        return result

    hull[hull_count] = hull[0]
    ring = tg_ring_new(hull, hull_count + 1)
    if ring == NULL:
        raise MemoryError("Failed to create convex hull Polygon ring")
    poly = tg_poly_new(ring, NULL, 0)
    tg_ring_free(ring)
    if poly == NULL:
        raise MemoryError("Failed to create convex hull Polygon")
    result = tg_geom_new_polygon(poly)
    tg_poly_free(poly)
    if result == NULL:
        raise MemoryError("Failed to create convex hull geometry")
    return result


cdef int _compare_tg_points(const void *left, const void *right) noexcept:
    cdef const tg_point *a = <const tg_point *>left
    cdef const tg_point *b = <const tg_point *>right
    if a.x < b.x:
        return -1
    if a.x > b.x:
        return 1
    if a.y < b.y:
        return -1
    if a.y > b.y:
        return 1
    return 0


cdef tg_geom *_convex_hull_points(const tg_point *points, int n) except NULL:
    cdef tg_point *sorted_points = NULL
    cdef tg_point *hull = NULL
    cdef tg_point *workspace = NULL
    cdef tg_line *line = NULL
    cdef tg_ring *ring = NULL
    cdef tg_poly *poly = NULL
    cdef tg_geom *result = NULL
    cdef int i, unique_count = 0, hull_count = 0, lower_count
    cdef double cross
    cdef size_t count

    if n <= 0:
        raise ValueError("Cannot calculate a convex hull without points")
    count = <size_t>n
    if count > ((<size_t>-1) // sizeof(tg_point)) or (
        count > (((<size_t>-1) // sizeof(tg_point)) - 1) // 2
    ):
        raise OverflowError("Too many points for convex hull")
    if count > (((<size_t>-1) // sizeof(tg_point)) - 1) // 3:
        raise OverflowError("Too many points for convex hull workspace")
    workspace = <tg_point *>malloc(
        (count * 3 + 1) * sizeof(tg_point)
    )
    if workspace == NULL:
        raise MemoryError("Failed to allocate convex hull workspace")
    sorted_points = workspace
    hull = workspace + count

    try:
        for i in range(n):
            sorted_points[i] = points[i]
        qsort(sorted_points, count, sizeof(tg_point), _compare_tg_points)

        for i in range(n):
            if (
                unique_count == 0
                or sorted_points[i].x != sorted_points[unique_count - 1].x
                or sorted_points[i].y != sorted_points[unique_count - 1].y
            ):
                sorted_points[unique_count] = sorted_points[i]
                unique_count += 1

        if unique_count == 1:
            result = tg_geom_new_point(sorted_points[0])
            if result == NULL:
                raise MemoryError("Failed to create convex hull Point")
            return result
        if unique_count == 2:
            line = tg_line_new(sorted_points, 2)
            if line == NULL:
                raise MemoryError("Failed to create convex hull LineString")
            result = tg_geom_new_linestring(line)
            tg_line_free(line)
            if result == NULL:
                raise MemoryError("Failed to create convex hull geometry")
            return result

        for i in range(unique_count):
            while hull_count >= 2:
                cross = (
                    (hull[hull_count - 1].x - hull[hull_count - 2].x)
                    * (sorted_points[i].y - hull[hull_count - 2].y)
                    - (hull[hull_count - 1].y - hull[hull_count - 2].y)
                    * (sorted_points[i].x - hull[hull_count - 2].x)
                )
                if cross > 0.0:
                    break
                hull_count -= 1
            hull[hull_count] = sorted_points[i]
            hull_count += 1

        lower_count = hull_count
        for i in range(unique_count - 2, -1, -1):
            while hull_count > lower_count:
                cross = (
                    (hull[hull_count - 1].x - hull[hull_count - 2].x)
                    * (sorted_points[i].y - hull[hull_count - 2].y)
                    - (hull[hull_count - 1].y - hull[hull_count - 2].y)
                    * (sorted_points[i].x - hull[hull_count - 2].x)
                )
                if cross > 0.0:
                    break
                hull_count -= 1
            hull[hull_count] = sorted_points[i]
            hull_count += 1
        hull_count -= 1

        if hull_count == 2:
            line = tg_line_new(hull, 2)
            if line == NULL:
                raise MemoryError("Failed to create convex hull LineString")
            result = tg_geom_new_linestring(line)
            tg_line_free(line)
            if result == NULL:
                raise MemoryError("Failed to create convex hull geometry")
            return result

        hull[hull_count] = hull[0]
        ring = tg_ring_new(hull, hull_count + 1)
        if ring == NULL:
            raise MemoryError("Failed to create convex hull Polygon ring")
        poly = tg_poly_new(ring, NULL, 0)
        tg_ring_free(ring)
        if poly == NULL:
            raise MemoryError("Failed to create convex hull Polygon")
        result = tg_geom_new_polygon(poly)
        tg_poly_free(poly)
        if result == NULL:
            raise MemoryError("Failed to create convex hull geometry")
        return result
    finally:
        free(workspace)


cdef Geometry _geometry_from_ptr(tg_geom *ptr):
    if ptr == NULL:
        raise ValueError("Received NULL geometry pointer")
    cdef Geometry g = Geometry.__new__(Geometry)
    g.geom = ptr
    return g


cdef object _materialize_concrete_geometry(Geometry geom):
    """Convert generic Geometry results to concrete Shapely-like classes when possible."""
    cdef int t
    cdef object concrete

    if geom is None or geom.geom == NULL:
        return geom

    t = tg_geom_typeof(geom.geom)

    # Keep simple types as Geometry to satisfy Cython extension-type return signatures.
    if t in (1, 2, 3):
        return geom
    if t == 4:
        concrete = MultiPoint.__new__(MultiPoint)
        concrete._init_from_geometry(geom)
        return concrete
    if t == 5:
        concrete = MultiLineString.__new__(MultiLineString)
        concrete._init_from_geometry(geom)
        return concrete
    if t == 6:
        concrete = MultiPolygon.__new__(MultiPolygon)
        concrete._init_from_geometry(geom)
        return concrete
    if t == 7:
        concrete = GeometryCollection.__new__(GeometryCollection)
        concrete._init_from_geometry(geom)
        return concrete

    return geom


cdef object _geometry_from_ptr_concrete(tg_geom *ptr):
    return _materialize_concrete_geometry(_geometry_from_ptr(ptr))


def _shape_materialize_concrete(Geometry geom):
    """Materialize shape()/GeoJSON results to concrete public classes where deterministic."""
    cdef int t
    if geom is None or geom.geom == NULL:
        return geom

    t = tg_geom_typeof(geom.geom)
    if t == 1:
        return Point(geom.x, geom.y)
    if t == 2:
        return Line(geom.coords)
    if t == 3:
        return Polygon(
            geom.exterior.points(as_tuples=True),
            [ring.points(as_tuples=True) for ring in geom.interiors],
        )
    return _materialize_concrete_geometry(geom)


cdef Line _line_from_ptr(tg_line *ptr):
    if ptr == NULL:
        raise ValueError("Received NULL LineString pointer")
    cdef tg_line *cloned = tg_line_clone(ptr)
    if cloned == NULL:
        raise MemoryError("Failed to clone LineString pointer")
    cdef Line line_obj = Line.__new__(Line)
    line_obj.line = cloned
    line_obj.owns_pointer = True
    line_obj._cached_geometry = None
    line_obj._cached_length = None
    line_obj._cached_bounds = None
    return line_obj


cdef int _checked_c_count(object values, str arg_name):
    cdef Py_ssize_t n = len(values)
    if n < 0:
        raise ValueError(f"{arg_name} length must be non-negative")
    if n > INT_MAX:
        raise OverflowError(f"{arg_name} contains too many entries")
    return <int>n


cdef tuple _coerce_xy(object value, str arg_name):
    cdef double x
    cdef double y
    # Fast path for the common tuple/list coordinate input.
    if isinstance(value, (tuple, list)):
        try:
            x = float(value[0])
            y = float(value[1])
        except (TypeError, IndexError, ValueError, OverflowError):
            pass
        else:
            if not isfinite(x) or not isfinite(y):
                raise ValueError(f"{arg_name} coordinates must be finite")
            return (x, y)
    if isinstance(value, Point):
        x = (<Point>value).pt.x
        y = (<Point>value).pt.y
        if not isfinite(x) or not isfinite(y):
            raise ValueError(f"{arg_name} coordinates must be finite")
        return (x, y)
    if hasattr(value, "x") and hasattr(value, "y"):
        try:
            x = float(value.x)
            y = float(value.y)
        except Exception:
            pass
        else:
            if not isfinite(x) or not isfinite(y):
                raise ValueError(f"{arg_name} coordinates must be finite")
            return (x, y)
    try:
        x = float(value[0])
        y = float(value[1])
    except Exception:
        raise TypeError(f"{arg_name} must contain point-like entries")
    if not isfinite(x) or not isfinite(y):
        raise ValueError(f"{arg_name} coordinates must be finite")
    return (x, y)


cdef object _clone_geo_interface_payload(object value):
    """Fast deep clone for GeoJSON-like payloads (dict/list/scalars)."""
    if isinstance(value, list):
        return [_clone_geo_interface_payload(item) for item in value]
    if isinstance(value, dict):
        return {k: _clone_geo_interface_payload(v) for k, v in value.items()}
    if isinstance(value, tuple):
        return tuple(_clone_geo_interface_payload(item) for item in value)
    return value


cdef list _ring_points_as_tuples_from_ptr(const tg_ring *ring):
    cdef int n = tg_ring_num_points(ring)
    cdef const tg_point *pts = tg_ring_points(ring)
    cdef int i
    return [(pts[i].x, pts[i].y) for i in range(n)]


cdef Geometry _coerce_geometry_or_raise(object obj, str arg_name, bint allow_point_tuple=False):
    cdef Geometry g
    cdef object maybe_geom
    cdef object wkb_obj
    cdef bytes wkb_bytes
    cdef double x
    cdef double y
    if obj is None:
        raise TypeError(f"{arg_name} must be a Geometry instance")
    if isinstance(obj, Geometry):
        return <Geometry>obj
    if hasattr(obj, "as_geometry"):
        maybe_geom = obj.as_geometry()
        if isinstance(maybe_geom, Geometry):
            return <Geometry>maybe_geom
    # Tolerate mixed stacks with Shapely-like objects via WKB round-trip.
    if hasattr(obj, "wkb"):
        try:
            wkb_obj = obj.wkb
            wkb_bytes = bytes(wkb_obj)
            if len(wkb_bytes) > 0:
                g = from_wkb(wkb_bytes)
                return g
        except Exception:
            pass
    if allow_point_tuple:
        try:
            x, y = _coerce_xy(obj, arg_name)
            return Point(x, y).as_geometry()
        except Exception:
            pass
    raise TypeError(f"{arg_name} must be a Geometry instance")


def _restore_geometry_as(cls, bytes wkb_bytes):
    """Rebuild Geometry (or Geometry subclass) from WKB for pickling."""
    cdef Geometry geom = from_wkb(wkb_bytes)
    if cls is Geometry:
        return geom
    obj = cls.__new__(cls)
    (<Geometry>obj).geom = geom.geom
    geom.geom = NULL
    return obj


def _restore_poly_as(cls, exterior_coords, hole_coords):
    """Rebuild Poly/Polygon preserving the original class when pickling."""
    if cls is Poly:
        return Poly(Ring(exterior_coords), [Ring(hole) for hole in hole_coords])
    return cls(exterior_coords, hole_coords)


cdef class Geometry:
    cdef tg_geom *geom
    cdef object _cached_geo_interface
    cdef object _cached_bounds
    cdef object _cached_area
    cdef object _cached_length
    cdef object _cached_centroid

    def __cinit__(self, data=None, fmt: str = "geojson"):
        self.geom = NULL
        self._cached_geo_interface = None
        self._cached_bounds = None
        self._cached_area = None
        self._cached_length = None
        self._cached_centroid = None
        if data is not None and not isinstance(data, str):
            # Non-string data is handled by subclass __init__
            if type(self) is Geometry:
                raise TypeError("data must be a str for Geometry()")
            return
        if data is not None:
            if fmt == "geojson":
                self.geom = tg_parse_geojson(data.encode("utf-8"))
            elif fmt == "wkt":
                self.geom = tg_parse_wkt(data.encode("utf-8"))
            elif fmt == "hex":
                self.geom = tg_parse_hex(data.encode("utf-8"))
            else:
                raise ValueError("Unknown format")
            if self.geom == NULL:
                raise ValueError("Failed to parse geometry")
            err = tg_geom_error(self.geom)
            if err != NULL:
                msg = err.decode("utf-8")
                tg_geom_free(self.geom)
                self.geom = NULL
                raise ValueError(msg)
            return
        # If data is None, this might be an object created from a C pointer
        # The pointer will be set after __cinit__ in _geometry_from_ptr
        # So we just leave geom as NULL for now

    def __str__(self):
        if self.geom == NULL:
            return "Geometry(NULL)"
        # Prefer WKT for a concise, standard representation
        try:
            return self.to_wkt()
        except Exception:
            # Fallback to type string with bounds if WKT fails
            try:
                t = self.type_string()
            except Exception:
                t = "?"
            try:
                r = self.bounds
            except Exception:
                r = None
            return f"Geometry(type={t}, bounds={r})"

    def __repr__(self):
        return self.__str__()

    def __reduce__(self):
        return (_restore_geometry_as, (type(self), self.to_wkb()))

    cdef void _ensure_initialized(self, str label) except *:
        if self.geom == NULL:
            raise ValueError(f"{label} geometry is not initialized")

    cdef void _ensure_overlay_safe(self, Geometry other_geom) except *:
        self._ensure_initialized("this")
        if other_geom.geom == NULL:
            raise ValueError("other geometry is not initialized")

    def type(self) -> int:
        return tg_geom_typeof(self.geom)

    def type_string(self) -> str:
        return tg_geom_type_string(tg_geom_typeof(self.geom)).decode("utf-8")

    @property
    def bounds(self):
        """Returns (minx, miny, maxx, maxy) for Shapely compatibility"""
        cdef tg_rect r
        r = tg_geom_rect(self.geom)
        return (r.min.x, r.min.y, r.max.x, r.max.y)

    def is_feature(self) -> bool:
        return tg_geom_is_feature(self.geom) != 0

    def is_featurecollection(self) -> bool:
        return tg_geom_is_featurecollection(self.geom) != 0

    @property
    def is_empty(self):
        return tg_geom_is_empty(self.geom) != 0

    @property
    def is_valid(self):
        """Check if the geometry is valid using GEOS.

        A geometry is valid if it satisfies geometric constraints.
        For example, polygons must have proper ring orientation and no self-intersections.
        """
        if self.geom == NULL:
            return False

        cdef GEOSContextHandle_t ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        cdef GEOSGeometry *g_geos = tg_geom_to_geos(ctx, self.geom)
        if g_geos == NULL:
            raise RuntimeError("Failed to convert TG geometry to GEOS")

        cdef char result = GEOSisValid_r(ctx, g_geos)
        GEOSGeom_destroy_r(ctx, g_geos)

        return result == 1

    @property
    def dims(self) -> int:
        return tg_geom_dims(self.geom)

    @property
    def has_z(self) -> bool:
        return tg_geom_has_z(self.geom) != 0

    @property
    def has_m(self) -> bool:
        return tg_geom_has_m(self.geom) != 0

    @property
    def z(self) -> float:
        return tg_geom_z(self.geom)

    @property
    def m(self) -> float:
        return tg_geom_m(self.geom)

    @property
    def memsize(self) -> int:
        return tg_geom_memsize(self.geom)

    @property
    def num_points(self) -> int:
        return tg_geom_num_points(self.geom)

    @property
    def num_lines(self) -> int:
        return tg_geom_num_lines(self.geom)

    @property
    def num_polys(self) -> int:
        return tg_geom_num_polys(self.geom)

    @property
    def num_geometries(self) -> int:
        return tg_geom_num_geometries(self.geom)

    def equals(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_equals(self.geom, other_g.geom) != 0

    def disjoint(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_disjoint(self.geom, other_g.geom) != 0

    def contains(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_contains(self.geom, other_g.geom) != 0

    def within(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_within(self.geom, other_g.geom) != 0

    def covers(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_covers(self.geom, other_g.geom) != 0

    def coveredby(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_coveredby(self.geom, other_g.geom) != 0

    def touches(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_touches(self.geom, other_g.geom) != 0

    def intersects(self, other) -> bool:
        self._ensure_initialized("this")
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        if other_g.geom == NULL:
            raise ValueError("other geometry is not initialized")
        return tg_geom_intersects(self.geom, other_g.geom) != 0

    cdef str _to_string(
        self, size_t (*writer_func)(const tg_geom*, char*, size_t), str format_name
    ):
        if self.geom == NULL:
            raise ValueError("Geometry is not initialized")
        # First call to get the required buffer size
        cdef size_t required_size = writer_func(self.geom, NULL, 0)
        cdef size_t n
        if required_size == 0:
            return ""
        # Allocate buffer with an extra byte for the null terminator
        cdef char *buf = <char *>malloc(required_size + 1)
        if not buf:
            raise MemoryError(
                f"Failed to allocate memory for {format_name} buffer"
            )

        try:
            # Second call to actually write the data
            n = writer_func(self.geom, buf, required_size + 1)
            # Convert to bytes and remove any trailing null terminators
            result = (<bytes>buf[:n]).rstrip(b"\x00").decode("utf-8")
            return result
        finally:
            free(buf)

    def to_wkt(self) -> str:
        return self._to_string(tg_geom_wkt, "WKT")

    def to_geojson(self) -> str:
        return self._to_string(tg_geom_geojson, "GeoJSON")

    cdef bytes _to_binary(
        self,
        size_t (*writer_func)(const tg_geom*, unsigned char*, size_t),
        str format_name
    ):
        if self.geom == NULL:
            raise ValueError("Geometry is not initialized")
        # First call to get the required buffer size
        cdef size_t required_size = writer_func(self.geom, NULL, 0)
        cdef size_t n
        cdef size_t actual_len
        if required_size == 0:
            return b""

        # Allocate buffer with the exact required size
        cdef unsigned char *buf = <unsigned char *>malloc(required_size)
        if not buf:
            raise MemoryError(
                f"Failed to allocate memory for {format_name} buffer"
            )

        try:
            # Second call to actually write the data
            n = writer_func(self.geom, buf, required_size)
            # Ensure we don't read beyond the allocated buffer
            actual_len = min(n, required_size)
            result = bytes(buf[:actual_len])
            return result
        finally:
            free(buf)

    def to_wkb(self) -> bytes:
        return self._to_binary(tg_geom_wkb, "WKB")

    def to_hex(self) -> str:
        return self._to_string(tg_geom_hex, "HEX")

    def to_geobin(self) -> bytes:
        return self._to_binary(tg_geom_geobin, "Geobin")

    def to_meters_grid(self, origin: Point) -> Geometry:
        """Convert geometry to meters grid using tgx."""
        cdef tg_geom *g2
        if self.geom == NULL:
            raise ValueError("Geometry is not initialized")
        if tg_geom_is_empty(self.geom) != 0:
            g2 = tg_geom_clone(self.geom)
            if not g2:
                raise MemoryError("Failed to clone empty geometry")
            return _geometry_from_ptr(g2)
        g2 = tg_geom_to_meters_grid(self.geom, origin._get_c_point())
        if not g2:
            raise ValueError("tgx meters grid conversion failed")
        if tg_geom_error(g2) != NULL:
            err_msg = tg_geom_error(g2).decode("utf-8")
            tg_geom_free(g2)
            raise ValueError(f"tgx meters grid conversion error: {err_msg}")
        return _geometry_from_ptr(g2)

    def from_meters_grid(self, origin: Point) -> Geometry:
        """Convert geometry from meters grid using tgx."""
        cdef tg_geom *g2
        if self.geom == NULL:
            raise ValueError("Geometry is not initialized")
        if tg_geom_is_empty(self.geom) != 0:
            g2 = tg_geom_clone(self.geom)
            if not g2:
                raise MemoryError("Failed to clone empty geometry")
            return _geometry_from_ptr(g2)
        g2 = tg_geom_from_meters_grid(self.geom, origin._get_c_point())
        if not g2:
            raise ValueError("tgx from meters grid conversion failed")
        if tg_geom_error(g2) != NULL:
            err_msg = tg_geom_error(g2).decode("utf-8")
            tg_geom_free(g2)
            raise ValueError(f"tgx from meters grid conversion error: {err_msg}")
        return _geometry_from_ptr(g2)

    cpdef Point point(self):
        """Get point from Point geometry"""
        cdef tg_point pt = tg_geom_point(self.geom)
        return Point(pt.x, pt.y)

    cpdef Line line(self):
        """Get line from LineString geometry"""
        cdef const tg_line *ln = tg_geom_line(self.geom)
        return _line_from_ptr(<tg_line *>ln)

    cpdef Poly poly(self):
        """Get polygon from Polygon geometry"""
        cdef const tg_poly *p = tg_geom_poly(self.geom)
        return Poly._from_c_poly(<tg_poly *>p)  # Cast away const

    def __getitem__(self, idx: int) -> Geometry:
        cdef const tg_geom *g
        cdef int t = tg_geom_typeof(self.geom)
        cdef int n
        cdef tg_point pt
        cdef const tg_line *ln
        cdef const tg_poly *poly
        # 1: Point, 2: LineString, 3: Polygon, 4: MultiPoint,
        # 5: MultiLineString, 6: MultiPolygon, 7: GeometryCollection
        if t == 4:  # MultiPoint
            n = tg_geom_num_points(self.geom)
            if not (0 <= idx < n):
                raise IndexError("MultiPoint index out of range")
            pt = tg_geom_point_at(self.geom, idx)
            return _geometry_from_ptr_concrete(tg_geom_new_point(pt))
        elif t == 5:  # MultiLineString
            n = tg_geom_num_lines(self.geom)
            if not (0 <= idx < n):
                raise IndexError("MultiLineString index out of range")
            ln = tg_geom_line_at(self.geom, idx)
            return _geometry_from_ptr_concrete(tg_geom_new_linestring(<tg_line *>ln))
        elif t == 6:  # MultiPolygon
            n = tg_geom_num_polys(self.geom)
            if not (0 <= idx < n):
                raise IndexError("MultiPolygon index out of range")
            poly = tg_geom_poly_at(self.geom, idx)
            return _geometry_from_ptr_concrete(tg_geom_new_polygon(<tg_poly *>poly))
        elif t == 7:  # GeometryCollection
            g = tg_geom_geometry_at(self.geom, idx)
            if g == NULL:
                raise IndexError("GeometryCollection index out of range")
            return _geometry_from_ptr_concrete(tg_geom_clone(g))
        else:
            raise IndexError("Indexing not supported for this geometry type")

    def __len__(self) -> int:
        cdef int t
        self._ensure_initialized("this")
        t = tg_geom_typeof(self.geom)
        if t == 4:
            return tg_geom_num_points(self.geom)
        if t == 5:
            return tg_geom_num_lines(self.geom)
        if t == 6:
            return tg_geom_num_polys(self.geom)
        if t == 7:
            return tg_geom_num_geometries(self.geom)
        raise TypeError(
            f"object of type '{self.__class__.__module__}.{self.__class__.__name__}' has no len()"
        )

    def __bool__(self) -> bool:
        """Shapely-compatible truthiness: empty geometries are falsey."""
        self._ensure_initialized("this")
        return tg_geom_is_empty(self.geom) == 0

    @staticmethod
    def from_linestring(points) -> Geometry:
        """Create LineString geometry from points"""
        line = Line(points)
        return _geometry_from_ptr(tg_geom_new_linestring(line._get_c_line()))

    def __dealloc__(self):
        if self.geom:
            tg_geom_free(self.geom)

    # internal accessor for C pointer
    cdef tg_geom *_get_c_geom(self) noexcept:
        return self.geom

    def _init_from_geometry(self, Geometry other):
        """Copy geom pointer from another Geometry (used by Python subclasses)."""
        self._cached_geo_interface = None
        self._cached_bounds = None
        self._cached_area = None
        self._cached_length = None
        self._cached_centroid = None
        if self.geom is not NULL:
            tg_geom_free(self.geom)
            self.geom = NULL
        if other.geom is not NULL:
            self.geom = tg_geom_clone(other.geom)
            if self.geom == NULL:
                raise MemoryError("Failed to clone Geometry")
        else:
            self.geom = NULL

    def __eq__(self, other):
        if other is None:
            return False
        cdef Geometry other_g
        try:
            other_g = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            return NotImplemented
        if self.geom is NULL or other_g.geom is NULL:
            return self.geom is NULL and other_g.geom is NULL
        return tg_geom_equals(self.geom, other_g.geom) != 0

    def __hash__(self):
        if self.geom is NULL:
            return hash(None)
        return hash(self.to_wkb())

    # Shapely-compatible properties
    @property
    def geom_type(self):
        """Returns geometry type string for Shapely compatibility"""
        self._ensure_initialized("this")
        return self.type_string()

    @property
    def bounds(self):
        """Returns (minx, miny, maxx, maxy) for Shapely compatibility"""
        self._ensure_initialized("this")
        if self._cached_bounds is not None:
            return self._cached_bounds
        cdef tg_rect r = tg_geom_rect(self.geom)
        self._cached_bounds = (r.min.x, r.min.y, r.max.x, r.max.y)
        return self._cached_bounds

    @property
    def area(self) -> float:
        """Returns area for Polygon geometries"""
        self._ensure_initialized("this")
        if self._cached_area is not None:
            return self._cached_area
        cdef int t = tg_geom_typeof(self.geom)
        cdef const tg_poly *poly
        cdef const tg_ring *hole
        cdef double total
        cdef int n, i, nholes, h
        if t == 3:  # Polygon
            poly = tg_geom_poly(self.geom)
            total = tg_ring_area(tg_poly_exterior(poly))
            nholes = tg_poly_num_holes(poly)
            for h in range(nholes):
                hole = tg_poly_hole_at(poly, h)
                total -= tg_ring_area(hole)
            self._cached_area = total
            return total
        elif t == 6:  # MultiPolygon
            total = 0.0
            n = tg_geom_num_polys(self.geom)
            for i in range(n):
                poly = tg_geom_poly_at(self.geom, i)
                total += tg_ring_area(tg_poly_exterior(poly))
                nholes = tg_poly_num_holes(poly)
                for h in range(nholes):
                    hole = tg_poly_hole_at(poly, h)
                    total -= tg_ring_area(hole)
            self._cached_area = total
            return total
        self._cached_area = 0.0
        return 0.0

    @property
    def length(self) -> float:
        """Returns length for LineString geometries"""
        self._ensure_initialized("this")
        if self._cached_length is not None:
            return self._cached_length
        cdef int t = tg_geom_typeof(self.geom)
        cdef const tg_line *line
        cdef const tg_poly *poly
        cdef double total
        cdef int n, i, nholes, h
        cdef const tg_ring *hole
        if t == 2:  # LineString
            line = tg_geom_line(self.geom)
            total = tg_line_length(line)
            self._cached_length = total
            return total
        elif t == 5:  # MultiLineString
            total = 0.0
            n = tg_geom_num_lines(self.geom)
            for i in range(n):
                line = tg_geom_line_at(self.geom, i)
                total += tg_line_length(line)
            self._cached_length = total
            return total
        elif t == 3:  # Polygon - return perimeter
            poly = tg_geom_poly(self.geom)
            total = tg_ring_perimeter(tg_poly_exterior(poly))
            nholes = tg_poly_num_holes(poly)
            for h in range(nholes):
                hole = tg_poly_hole_at(poly, h)
                total += tg_ring_perimeter(hole)
            self._cached_length = total
            return total
        elif t == 6:  # MultiPolygon
            total = 0.0
            n = tg_geom_num_polys(self.geom)
            for i in range(n):
                poly = tg_geom_poly_at(self.geom, i)
                total += tg_ring_perimeter(tg_poly_exterior(poly))
                nholes = tg_poly_num_holes(poly)
                for h in range(nholes):
                    hole = tg_poly_hole_at(poly, h)
                    total += tg_ring_perimeter(hole)
            self._cached_length = total
            return total
        self._cached_length = 0.0
        return 0.0

    @property
    def wkt(self) -> str:
        """Returns WKT representation"""
        return self.to_wkt()

    @property
    def wkb(self) -> bytes:
        """Returns WKB representation"""
        return self.to_wkb()

    @property
    def coords(self) -> list:
        """Returns coordinate sequence for Point/LineString geometries"""
        cdef int t = tg_geom_typeof(self.geom)
        cdef tg_point pt
        cdef const tg_line *line
        cdef int n, i
        cdef const tg_point *pts
        if t == 1:  # Point
            pt = tg_geom_point(self.geom)
            return [(pt.x, pt.y)]
        elif t == 2:  # LineString
            line = tg_geom_line(self.geom)
            n = tg_line_num_points(line)
            pts = tg_line_points(line)
            return [(pts[i].x, pts[i].y) for i in range(n)]
        else:
            raise AttributeError(f"coords not available for {self.type_string()}")

    @property
    def x(self) -> float:
        """Point x coordinate (Shapely-compatible)."""
        if tg_geom_typeof(self.geom) != 1:
            raise AttributeError(f"x not available for {self.type_string()}")
        if tg_geom_is_empty(self.geom) != 0:
            raise ValueError("x is not available for empty Point geometries")
        return tg_geom_point(self.geom).x

    @property
    def y(self) -> float:
        """Point y coordinate (Shapely-compatible)."""
        if tg_geom_typeof(self.geom) != 1:
            raise AttributeError(f"y not available for {self.type_string()}")
        if tg_geom_is_empty(self.geom) != 0:
            raise ValueError("y is not available for empty Point geometries")
        return tg_geom_point(self.geom).y

    @property
    def exterior(self) -> Ring:
        cdef const tg_poly *poly
        cdef tg_ring *cloned
        cdef Ring r
        if tg_geom_typeof(self.geom) != 3:
            raise AttributeError(f"{self.type_string()} has no exterior")
        poly = tg_geom_poly(self.geom)
        cloned = tg_ring_clone(tg_poly_exterior(poly))
        if not cloned:
            raise MemoryError("Failed to clone exterior ring")
        r = Ring.__new__(Ring)
        r.ring = cloned
        r.owns_pointer = True
        r._cached_geometry = None
        r._cached_area = None
        r._cached_length = None
        r._cached_bounds = None
        return r

    @property
    def interiors(self) -> list:
        cdef const tg_poly *poly
        cdef int n, i
        cdef tg_ring *cloned
        cdef Ring r
        cdef list result
        if tg_geom_typeof(self.geom) != 3:
            raise AttributeError(f"{self.type_string()} has no interiors")
        poly = tg_geom_poly(self.geom)
        n = tg_poly_num_holes(poly)
        result = []
        for i in range(n):
            cloned = tg_ring_clone(tg_poly_hole_at(poly, i))
            if not cloned:
                raise MemoryError("Failed to clone interior ring")
            r = Ring.__new__(Ring)
            r.ring = cloned
            r.owns_pointer = True
            r._cached_geometry = None
            result.append(r)
        return result

    @property
    def boundary(self):
        cdef int t = tg_geom_typeof(self.geom)
        cdef int n, i, j, n_pts, k, n_holes
        cdef const tg_poly *poly
        cdef const tg_ring *ext
        cdef const tg_ring *hole
        cdef const tg_point *pts_ptr
        cdef list lines
        cdef Ring ext_ring
        if t == 3:
            poly = tg_geom_poly(self.geom)
            n_holes = tg_poly_num_holes(poly)
            if n_holes == 0:
                ext_ring = self.exterior
                return Line(ext_ring.points(as_tuples=True))
            lines = []
            ext = tg_poly_exterior(poly)
            n_pts = tg_ring_num_points(ext)
            pts_ptr = tg_ring_points(ext)
            lines.append([(pts_ptr[k].x, pts_ptr[k].y) for k in range(n_pts)])
            for i in range(n_holes):
                hole = tg_poly_hole_at(poly, i)
                n_pts = tg_ring_num_points(hole)
                pts_ptr = tg_ring_points(hole)
                lines.append([(pts_ptr[k].x, pts_ptr[k].y) for k in range(n_pts)])
            return MultiLineString(lines)
        if t == 6:
            n = tg_geom_num_polys(self.geom)
            lines = []
            for i in range(n):
                poly = tg_geom_poly_at(self.geom, i)
                ext = tg_poly_exterior(poly)
                n_pts = tg_ring_num_points(ext)
                pts_ptr = tg_ring_points(ext)
                lines.append([(pts_ptr[k].x, pts_ptr[k].y) for k in range(n_pts)])
                n_holes = tg_poly_num_holes(poly)
                for j in range(n_holes):
                    hole = tg_poly_hole_at(poly, j)
                    n_pts = tg_ring_num_points(hole)
                    pts_ptr = tg_ring_points(hole)
                    lines.append([(pts_ptr[k].x, pts_ptr[k].y) for k in range(n_pts)])
            return MultiLineString(lines)
        raise AttributeError(f"boundary not available for {self.type_string()}")

    @property
    def geoms(self):
        """Return child geometries for multi and collection geometries."""
        cdef int t = tg_geom_typeof(self.geom)
        cdef int n, i
        cdef tg_point pt
        cdef const tg_line *ln
        cdef const tg_poly *poly
        cdef const tg_geom *g
        cdef list result

        result = []
        if t == 4:
            n = tg_geom_num_points(self.geom)
            for i in range(n):
                pt = tg_geom_point_at(self.geom, i)
                result.append(Point(pt.x, pt.y))
            return tuple(result)
        if t == 5:
            n = tg_geom_num_lines(self.geom)
            for i in range(n):
                ln = tg_geom_line_at(self.geom, i)
                result.append(_geometry_from_ptr_concrete(tg_geom_new_linestring(<tg_line *>ln)))
            return tuple(result)
        if t == 6:
            n = tg_geom_num_polys(self.geom)
            for i in range(n):
                poly = tg_geom_poly_at(self.geom, i)
                result.append(_geometry_from_ptr_concrete(tg_geom_new_polygon(<tg_poly *>poly)))
            return tuple(result)
        if t == 7:
            n = tg_geom_num_geometries(self.geom)
            for i in range(n):
                g = tg_geom_geometry_at(self.geom, i)
                if g != NULL:
                    result.append(_geometry_from_ptr_concrete(tg_geom_clone(g)))
            return tuple(result)
        if t in (1, 2, 3):
            # Tolerate collection-style access for singleton geometries in Shapely-compat flows.
            return (self,)
        raise AttributeError(f"geoms not available for {self.type_string()}")

    @property
    def __geo_interface__(self) -> dict:
        """Returns GeoJSON-like dict for Shapely compatibility"""
        if self._cached_geo_interface is not None:
            return _clone_geo_interface_payload(self._cached_geo_interface)

        if self.geom == NULL:
            return {}

        cdef char buf[1024]
        cdef char *p_buf = buf
        cdef size_t n = tg_geom_geojson(self.geom, p_buf, sizeof(buf))
        cdef bint allocated = False
        if n >= sizeof(buf):
            p_buf = <char *>malloc(n + 1)
            if not p_buf:
                raise MemoryError()
            allocated = True
            tg_geom_geojson(self.geom, p_buf, n + 1)

        try:
            res = _json.loads(p_buf[:n].decode("utf-8"))
            self._cached_geo_interface = res
            return _clone_geo_interface_payload(res)
        finally:
            if allocated:
                free(p_buf)

    # --- Factory methods ---
    @staticmethod
    def from_multipoint(points) -> Geometry:
        """
        Create a MultiPoint geometry from an iterable of Point or (x, y) tuples.
        """
        if not isinstance(points, list):
            points = list(points)
        cdef int n = _checked_c_count(points, "points")
        cdef tg_geom *gptr
        if n == 0:
            gptr = tg_geom_new_multipoint_empty()
            if not gptr:
                raise ValueError("Failed to create empty MultiPoint")
            return _geometry_from_ptr_concrete(gptr)
        if (<size_t>(<unsigned int>n)) > ((<size_t>-1) // sizeof(tg_point)):
            raise OverflowError("points is too large")
        cdef tg_point *pts = <tg_point *>malloc((<size_t>(<unsigned int>n)) * sizeof(tg_point))
        if not pts:
            raise MemoryError("Failed to allocate points for MultiPoint")
        cdef int i
        try:
            for i in range(n):
                obj = points[i]
                if isinstance(obj, Point):
                    pts[i] = (<Point>obj)._get_c_point()
                else:
                    try:
                        # Fast path for tuple/list-like coordinate entries.
                        x, y = _coerce_xy(obj, f"points[{i}]")
                        pts[i].x = x
                        pts[i].y = y
                    except (TypeError, IndexError, ValueError, KeyError):
                        # Fallback to more robust coercion if fast path fails.
                        x, y = _coerce_xy(obj, "points")
                        pts[i].x = x
                        pts[i].y = y
            gptr = tg_geom_new_multipoint(pts, n)
        finally:
            free(pts)
        if not gptr:
            raise ValueError("Failed to create MultiPoint")
        return _geometry_from_ptr_concrete(gptr)

    @staticmethod
    def from_multilinestring(lines) -> Geometry:
        """
        Create a MultiLineString from an iterable of Line or sequences of (x,y).
        """
        if not isinstance(lines, list):
            lines = list(lines)
        cdef int n = _checked_c_count(lines, "lines")
        cdef tg_geom *gptr
        if n == 0:
            gptr = tg_geom_new_multilinestring_empty()
            if not gptr:
                raise ValueError("Failed to create empty MultiLineString")
            return _geometry_from_ptr_concrete(gptr)
        if (<size_t>(<unsigned int>n)) > ((<size_t>-1) // sizeof(tg_line *)):
            raise OverflowError("lines is too large")
        cdef const tg_line **arr = <const tg_line **>malloc(
            (<size_t>(<unsigned int>n)) * sizeof(tg_line *)
        )
        if not arr:
            raise MemoryError("Failed to allocate lines array for MultiLineString")
        cdef int i
        temp_created = []  # keep refs to any temporary Line we create
        try:
            for i in range(n):
                obj = lines[i]
                if isinstance(obj, Line):
                    arr[i] = (<Line>obj)._get_c_line()
                else:
                    # assume it's an iterable of (x, y) tuples
                    tmp = Line(obj)
                    temp_created.append(tmp)
                    arr[i] = tmp._get_c_line()
                if arr[i] == NULL:
                    raise ValueError(f"line {i} is not initialized")
            gptr = tg_geom_new_multilinestring(arr, n)
        finally:
            free(arr)
        if not gptr:
            raise ValueError("Failed to create MultiLineString")
        return _geometry_from_ptr_concrete(gptr)

    @staticmethod
    def from_multipolygon(polys) -> Geometry:
        """Create a MultiPolygon from an iterable of Poly objects."""
        if not isinstance(polys, list):
            polys = list(polys)
        cdef int n = _checked_c_count(polys, "polys")
        cdef tg_geom *gptr
        if n == 0:
            gptr = tg_geom_new_multipolygon_empty()
            if not gptr:
                raise ValueError("Failed to create empty MultiPolygon")
            return _geometry_from_ptr_concrete(gptr)
        if (<size_t>(<unsigned int>n)) > ((<size_t>-1) // sizeof(tg_poly *)):
            raise OverflowError("polys is too large")
        cdef const tg_poly **arr = <const tg_poly **>malloc(
            (<size_t>(<unsigned int>n)) * sizeof(tg_poly *)
        )
        if not arr:
            raise MemoryError("Failed to allocate polys array for MultiPolygon")
        cdef int i
        try:
            for i in range(n):
                obj = polys[i]
                if not isinstance(obj, Poly):
                    raise TypeError("multipolygon expects a sequence of Poly")
                arr[i] = (<Poly>obj)._get_c_poly()
                if arr[i] == NULL:
                    raise ValueError(f"polygon {i} is not initialized")
            gptr = tg_geom_new_multipolygon(arr, n)
        finally:
            free(arr)
        if not gptr:
            raise ValueError("Failed to create MultiPolygon")
        return _geometry_from_ptr_concrete(gptr)

    @staticmethod
    def from_geometrycollection(geoms) -> Geometry:
        """
        Create a GeometryCollection from an iterable of Geometry, Point, Line,
        Ring, or Poly. For Point or (x,y) input, temporary tg_geom objects are
        created and freed after cloning.
        """
        if not isinstance(geoms, list):
            geoms = list(geoms)
        cdef int n = _checked_c_count(geoms, "geoms")
        cdef tg_geom *gptr
        if n == 0:
            gptr = tg_geom_new_geometrycollection_empty()
            if not gptr:
                raise ValueError("Failed to create empty GeometryCollection")
            return _geometry_from_ptr_concrete(gptr)
        if (<size_t>(<unsigned int>n)) > ((<size_t>-1) // sizeof(tg_geom *)):
            raise OverflowError("geoms is too large")
        cdef const tg_geom **arr = <const tg_geom **>malloc(
            (<size_t>(<unsigned int>n)) * sizeof(tg_geom *)
        )
        if not arr:
            raise MemoryError("Failed to allocate geoms array for GeometryCollection")
        cdef tg_geom **temp_to_free = NULL
        cdef int temp_count = 0
        cdef int i
        cdef int j
        cdef tg_geom *tmpg = NULL
        cdef tg_poly *tmp_poly = NULL
        cdef tg_point tmppt
        cdef Geometry g_obj
        cdef list coerced_geoms
        # two-pass allocation for temporary geoms created
        # from Points/tuples/Line/Ring/Poly
        for i in range(n):
            obj = geoms[i]
            if isinstance(obj, Geometry):
                continue
            elif isinstance(obj, (Point, Line, Ring, Poly)):
                temp_count += 1
            else:
                # try tuple-like point
                try:
                    _x, _y = _coerce_xy(obj, f"geoms[{i}]")
                    temp_count += 1
                except ValueError:
                    free(arr)
                    raise
                except Exception:
                    free(arr)
                    raise TypeError(
                        "geometrycollection expects Geometry, Point/(x,y), "
                        "Line, Ring, or Poly"
                    )
        if temp_count > 0:
            if (<size_t>(<unsigned int>temp_count)) > ((<size_t>-1) // sizeof(tg_geom *)):
                free(arr)
                raise OverflowError("temp_count is too large")
            temp_to_free = <tg_geom **>malloc(
                (<size_t>(<unsigned int>temp_count)) * sizeof(tg_geom *)
            )
            if not temp_to_free:
                free(arr)
                raise MemoryError(
                    "Failed to allocate temporary geoms for GeometryCollection"
                )
        temp_count = 0
        coerced_geoms = []
        for i in range(n):
            obj = geoms[i]
            if isinstance(obj, Geometry):
                g_obj = <Geometry>obj
                if g_obj.geom != NULL and tg_geom_dims(g_obj.geom) > 2:
                    g_obj = force_2d(g_obj)
                    coerced_geoms.append(g_obj)
                arr[i] = g_obj._get_c_geom()
                if arr[i] == NULL:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(f"geometry {i} is not initialized")
            elif hasattr(obj, "as_geometry") or hasattr(obj, "wkb"):
                g_obj = _coerce_geometry_or_raise(obj, "geoms", allow_point_tuple=False)
                if g_obj.geom != NULL and tg_geom_dims(g_obj.geom) > 2:
                    g_obj = force_2d(g_obj)
                coerced_geoms.append(g_obj)
                arr[i] = g_obj._get_c_geom()
                if arr[i] == NULL:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(f"geometry {i} is not initialized")
            elif isinstance(obj, Point):
                tmpg = tg_geom_new_point((<Point>obj)._get_c_point())
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary Point geometry"
                    )
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            elif isinstance(obj, Line):
                tmpg = tg_geom_new_linestring((<Line>obj)._get_c_line())
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary LineString geometry"
                    )
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            elif isinstance(obj, Ring):
                # Convert ring to a temporary polygon geometry
                tmp_poly = tg_poly_new((<Ring>obj)._get_c_ring(), NULL, 0)
                if not tmp_poly:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError("Failed to create temporary Poly from Ring")
                tmpg = tg_geom_new_polygon(<const tg_poly *>tmp_poly)
                tg_poly_free(tmp_poly)
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary Polygon geometry from Ring"
                    )
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            elif isinstance(obj, Poly):
                tmpg = tg_geom_new_polygon((<Poly>obj)._get_c_poly())
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary Polygon geometry"
                    )
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            else:
                # assume tuple-like point already validated
                tmpx, tmpy = _coerce_xy(obj, f"geoms[{i}]")
                tmppt = tg_point(x=tmpx, y=tmpy)
                tmpg2 = tg_geom_new_point(tmppt)
                if not tmpg2:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary Point geometry"
                    )
                temp_to_free[temp_count] = tmpg2
                temp_count += 1
                arr[i] = tmpg2
        gptr = tg_geom_new_geometrycollection(arr, n)
        # free temporaries
        if temp_to_free != NULL:
            for i in range(temp_count):
                if temp_to_free[i] != NULL:
                    tg_geom_free(temp_to_free[i])
            free(temp_to_free)
        free(arr)
        if not gptr:
            raise ValueError("Failed to create GeometryCollection")
        return _geometry_from_ptr_concrete(gptr)

    @staticmethod
    def unary_union(geoms) -> Geometry:
        """Return the unary union of a sequence of geometries using GEOS."""
        if not isinstance(geoms, list):
            geoms = list(geoms)
        cdef int n = _checked_c_count(geoms, "geoms")
        if n == 0:
            raise ValueError("unary_union requires at least one geometry")
        if (<size_t>(<unsigned int>n)) > ((<size_t>-1) // sizeof(tg_geom *)):
            raise OverflowError("geoms is too large")
        cdef const tg_geom **arr = <const tg_geom **>malloc(
            (<size_t>(<unsigned int>n)) * sizeof(tg_geom *)
        )
        if not arr:
            raise MemoryError("Failed to allocate geometry array for unary_union")
        cdef tg_geom **temp_to_free = NULL
        cdef int temp_count = 0
        cdef int i, j
        cdef tg_geom *tmpg = NULL
        cdef tg_poly *tmp_poly = NULL
        cdef tg_point tmppt
        cdef Geometry g_obj
        # Count temporaries needed
        for i in range(n):
            obj = geoms[i]
            if isinstance(obj, Geometry):
                continue
            elif isinstance(obj, (Point, Line, Ring, Poly)):
                temp_count += 1
            elif hasattr(obj, "as_geometry") or hasattr(obj, "wkb"):
                temp_count += 1
            else:
                try:
                    _x, _y = _coerce_xy(obj, f"geoms[{i}]")
                    temp_count += 1
                except ValueError:
                    free(arr)
                    raise
                except Exception:
                    free(arr)
                    raise TypeError(
                        "unary_union expects Geometry, Point/(x,y), Line, Ring, or Poly"
                    )
        if temp_count > 0:
            if (<size_t>(<unsigned int>temp_count)) > ((<size_t>-1) // sizeof(tg_geom *)):
                free(arr)
                raise OverflowError("temp_count is too large")
            temp_to_free = <tg_geom **>malloc(
                (<size_t>(<unsigned int>temp_count)) * sizeof(tg_geom *)
            )
            if not temp_to_free:
                free(arr)
                raise MemoryError(
                    "Failed to allocate temporary geoms for unary_union"
                )
        temp_count = 0
        coerced_geoms = []
        for i in range(n):
            obj = geoms[i]
            if isinstance(obj, Geometry):
                g_obj = <Geometry>obj
                if g_obj.geom != NULL and tg_geom_dims(g_obj.geom) > 2:
                    g_obj = force_2d(g_obj)
                    coerced_geoms.append(g_obj)
                arr[i] = g_obj._get_c_geom()
                if arr[i] == NULL:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(f"geometry {i} is not initialized")
            elif hasattr(obj, "as_geometry") or hasattr(obj, "wkb"):
                g_obj = _coerce_geometry_or_raise(obj, "geoms", allow_point_tuple=False)
                if g_obj.geom != NULL and tg_geom_dims(g_obj.geom) > 2:
                    g_obj = force_2d(g_obj)
                coerced_geoms.append(g_obj)
                arr[i] = g_obj._get_c_geom()
                if arr[i] == NULL:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(f"geometry {i} is not initialized")
            elif isinstance(obj, Point):
                tmpg = tg_geom_new_point((<Point>obj)._get_c_point())
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError("Failed to create temporary Point geometry")
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            elif isinstance(obj, Line):
                tmpg = tg_geom_new_linestring((<Line>obj)._get_c_line())
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary LineString geometry"
                    )
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            elif isinstance(obj, Ring):
                tmp_poly = tg_poly_new((<Ring>obj)._get_c_ring(), NULL, 0)
                if not tmp_poly:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError("Failed to create temporary Poly from Ring")
                tmpg = tg_geom_new_polygon(<const tg_poly *>tmp_poly)
                tg_poly_free(tmp_poly)
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary Polygon geometry from Ring"
                    )
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            elif isinstance(obj, Poly):
                tmpg = tg_geom_new_polygon((<Poly>obj)._get_c_poly())
                if not tmpg:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary Polygon geometry"
                    )
                temp_to_free[temp_count] = tmpg
                temp_count += 1
                arr[i] = tmpg
            else:
                tmpx, tmpy = _coerce_xy(obj, f"geoms[{i}]")
                tmppt = tg_point(x=tmpx, y=tmpy)
                tmpg2 = tg_geom_new_point(tmppt)
                if not tmpg2:
                    if temp_to_free != NULL:
                        for j in range(temp_count):
                            if temp_to_free[j] != NULL:
                                tg_geom_free(temp_to_free[j])
                        free(temp_to_free)
                    free(arr)
                    raise ValueError(
                        "Failed to create temporary Point geometry"
                    )
                temp_to_free[temp_count] = tmpg2
                temp_count += 1
                arr[i] = tmpg2
        gptr = tg_geom_new_geometrycollection(arr, n)
        if temp_to_free != NULL:
            for i in range(temp_count):
                if temp_to_free[i] != NULL:
                    tg_geom_free(temp_to_free[i])
            free(temp_to_free)
        free(arr)
        if not gptr:
            raise ValueError("Failed to create GeometryCollection for unary_union")
        cdef GEOSContextHandle_t ctx = _get_geos_context()
        if ctx == NULL:
            tg_geom_free(gptr)
            raise RuntimeError("Failed to initialize GEOS context")
        cdef int child_count
        cdef const tg_geom *child
        cdef GEOSGeometry *g_next
        cdef GEOSGeometry *g_accum
        cdef GEOSGeometry *g_tmp_union
        cdef GEOSGeometry *g_geos = tg_geom_to_geos(ctx, gptr)
        cdef GEOSGeometry *g_union = NULL
        if g_geos != NULL:
            g_union = GEOSUnaryUnion_r(ctx, g_geos)
            if g_union == NULL:
                GEOSGeom_destroy_r(ctx, g_geos)
                tg_geom_free(gptr)
                raise RuntimeError("GEOSUnaryUnion failed")
        else:
            # Fallback to iterative unions when TG->GEOS conversion fails for
            # the temporary geometry collection itself.
            child_count = tg_geom_num_geometries(gptr)
            g_accum = NULL
            for i in range(child_count):
                child = tg_geom_geometry_at(gptr, i)
                g_next = tg_geom_to_geos(ctx, child)
                if g_next == NULL:
                    if g_accum != NULL:
                        GEOSGeom_destroy_r(ctx, g_accum)
                    tg_geom_free(gptr)
                    raise RuntimeError(
                        "Failed to convert TG geometry to GEOS in unary_union fallback"
                    )
                if g_accum == NULL:
                    g_accum = g_next
                else:
                    g_tmp_union = GEOSUnion_r(ctx, g_accum, g_next)
                    GEOSGeom_destroy_r(ctx, g_next)
                    GEOSGeom_destroy_r(ctx, g_accum)
                    if g_tmp_union == NULL:
                        tg_geom_free(gptr)
                        raise RuntimeError("GEOSUnion failed in unary_union fallback")
                    g_accum = g_tmp_union
            g_union = g_accum
        cdef tg_geom *g_tg = tg_geom_from_geos(ctx, g_union)
        GEOSGeom_destroy_r(ctx, g_union)
        if g_geos != NULL:
            GEOSGeom_destroy_r(ctx, g_geos)
        tg_geom_free(gptr)
        if g_tg == NULL:
            raise RuntimeError("Failed to convert GEOS geometry to TG")
        if tg_geom_error(g_tg) != NULL:
            err_msg = tg_geom_error(g_tg).decode("utf-8")
            tg_geom_free(g_tg)
            raise RuntimeError(f"unary_union: TGX conversion error: {err_msg}")
        return _geometry_from_ptr_concrete(g_tg)

    def buffer(self, distance: float, quad_segs: int = 16,
               cap_style: int = 1, join_style: int = 1,
               mitre_limit: float = 5.0) -> Geometry:
        """
        Return a geometry that is the input geometry buffered by the given distance.

        Parameters:
        -----------
        distance : float
            The buffer distance in the geometry's units
        quad_segs : int
            Number of segments per quadrant (default: 16). Higher values = smoother buffer.
        cap_style : int
            End cap style: 1=round (default), 2=flat, 3=square
        join_style : int
            Join style: 1=round (default), 2=mitre, 3=bevel
        mitre_limit : float
            Mitre ratio limit for joins (default: 5.0)

        Returns:
        --------
        Geometry
            A new Geometry representing the buffered shape
        """
        if distance == 0:
            return self

        if not (0 < cap_style < 4):
            raise ValueError("cap_style must be 1 (round), 2 (flat), or 3 (square)")

        if not (0 < join_style < 4):
            raise ValueError("join_style must be 1 (round), 2 (flat), or 3 (bevel)")

        if quad_segs < 1:
            raise ValueError("quad_segs must be >= 1")

        if not mitre_limit > 0.0:
            raise ValueError("mitre_limit must be > 0.0")

        cdef GEOSContextHandle_t ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        cdef GEOSGeometry *g_geos = tg_geom_to_geos(ctx, self.geom)
        if g_geos == NULL:
            raise RuntimeError("Failed to convert TG geometry to GEOS")

        cdef GEOSGeometry *g_buffered = GEOSBufferWithStyle_r(
            ctx, g_geos, distance, quad_segs, cap_style, join_style, mitre_limit
        )
        if g_buffered == NULL:
            GEOSGeom_destroy_r(ctx, g_geos)
            raise RuntimeError(f"GEOSBuffer failed with distance {distance}")

        cdef tg_geom *g_tg = tg_geom_from_geos(ctx, g_buffered)
        GEOSGeom_destroy_r(ctx, g_buffered)
        GEOSGeom_destroy_r(ctx, g_geos)
        if g_tg == NULL:
            raise RuntimeError("Failed to convert GEOS geometry to TG")
        if tg_geom_error(g_tg) != NULL:
            err_msg = tg_geom_error(g_tg).decode("utf-8")
            tg_geom_free(g_tg)
            raise RuntimeError(f"buffer: TGX conversion error: {err_msg}")
        return _geometry_from_ptr_concrete(g_tg)

    def simplify(self, tolerance: float, preserve_topology: bool = True) -> Geometry:
        """
        Return a simplified geometry produced by the Douglas-Peucker algorithm.

        Parameters:
        -----------
        tolerance : float
            The tolerance distance. Coordinates of the simplified geometry will be no more
            than the tolerance distance from the original.
        preserve_topology : bool
            If True (default), use topology-preserving simplification which is more
            computationally expensive but prevents self-intersections and invalid geometries.
            If False, use the standard Douglas-Peucker algorithm which may produce
            self-intersecting geometries but is faster.

        Returns:
        --------
        Geometry
            A new Geometry representing the simplified shape
        """
        if tolerance < 0:
            raise ValueError("tolerance must be >= 0")

        self._ensure_initialized("this")
        if not preserve_topology and tg_geom_typeof(self.geom) == 2:
            return _geometry_from_ptr_concrete(
                _simplify_line(tg_geom_line(self.geom), tolerance)
            )

        cdef GEOSContextHandle_t ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        cdef GEOSGeometry *g_geos = tg_geom_to_geos(ctx, self.geom)
        if g_geos == NULL:
            raise RuntimeError("Failed to convert TG geometry to GEOS")

        cdef GEOSGeometry *g_simplified
        if preserve_topology:
            g_simplified = GEOSTopologyPreserveSimplify_r(ctx, g_geos, tolerance)
        else:
            g_simplified = GEOSSimplify_r(ctx, g_geos, tolerance)

        if g_simplified == NULL:
            GEOSGeom_destroy_r(ctx, g_geos)
            raise RuntimeError(
                f"Simplification failed with tolerance {tolerance}"
                f" (preserve_topology={preserve_topology})"
            )

        cdef tg_geom *g_tg = tg_geom_from_geos(ctx, g_simplified)
        GEOSGeom_destroy_r(ctx, g_simplified)
        GEOSGeom_destroy_r(ctx, g_geos)
        if g_tg == NULL:
            raise RuntimeError("Failed to convert GEOS geometry to TG")
        if tg_geom_error(g_tg) != NULL:
            err_msg = tg_geom_error(g_tg).decode("utf-8")
            tg_geom_free(g_tg)
            raise RuntimeError(f"simplify: TGX conversion error: {err_msg}")
        return _geometry_from_ptr_concrete(g_tg)

    @property
    def centroid(self):
        """
        Return the centroid of the geometry.

        The centroid is the geometric center of mass of the geometry.
        For polygons, this may lie outside the polygon.

        Returns:
        --------
        Geometry
            A Point geometry representing the centroid

        Raises:
        -------
        RuntimeError
            If the centroid calculation fails
        """
        cdef tg_point point
        cdef const tg_line *component_line
        cdef const tg_poly *component_poly
        cdef double x, y, weight, component_weight
        cdef double xsum = 0.0, ysum = 0.0, total_weight = 0.0
        cdef int geom_type, i, count
        self._ensure_initialized("this")
        if self._cached_centroid is not None:
            return self._cached_centroid
        geom_type = tg_geom_typeof(self.geom)
        if geom_type == 1 and not tg_geom_is_empty(self.geom):
            point = tg_geom_point(self.geom)
            self._cached_centroid = Point(point.x, point.y)
            return self._cached_centroid
        elif geom_type == 2 and _line_centroid(
            tg_geom_line(self.geom), &x, &y, &weight
        ):
            self._cached_centroid = Point(x, y)
            return self._cached_centroid
        elif geom_type == 3 and _poly_centroid(
            tg_geom_poly(self.geom), &x, &y, &weight
        ):
            self._cached_centroid = Point(x, y)
            return self._cached_centroid
        elif geom_type == 4:
            count = tg_geom_num_points(self.geom)
            for i in range(count):
                point = tg_geom_point_at(self.geom, i)
                xsum += point.x
                ysum += point.y
            if count > 0:
                self._cached_centroid = Point(xsum / count, ysum / count)
                return self._cached_centroid
        elif geom_type == 5:
            count = tg_geom_num_lines(self.geom)
            for i in range(count):
                component_line = tg_geom_line_at(self.geom, i)
                if _line_centroid(
                    component_line, &x, &y, &component_weight
                ):
                    xsum += x * component_weight
                    ysum += y * component_weight
                    total_weight += component_weight
            if total_weight > 0.0:
                self._cached_centroid = Point(xsum / total_weight, ysum / total_weight)
                return self._cached_centroid
        elif geom_type == 6:
            count = tg_geom_num_polys(self.geom)
            for i in range(count):
                component_poly = tg_geom_poly_at(self.geom, i)
                if _poly_centroid(
                    component_poly, &x, &y, &component_weight
                ):
                    xsum += x * component_weight
                    ysum += y * component_weight
                    total_weight += component_weight
            if total_weight > 0.0:
                self._cached_centroid = Point(
                    xsum / total_weight, ysum / total_weight
                )
                return self._cached_centroid

        cdef GEOSContextHandle_t ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        cdef GEOSGeometry *g_geos = tg_geom_to_geos(ctx, self.geom)
        if g_geos == NULL:
            raise RuntimeError("Failed to convert TG geometry to GEOS")

        cdef GEOSGeometry *g_centroid = GEOSGetCentroid_r(ctx, g_geos)
        if g_centroid == NULL:
            GEOSGeom_destroy_r(ctx, g_geos)
            raise RuntimeError("GEOSGetCentroid failed")

        cdef tg_geom *g_tg = tg_geom_from_geos(ctx, g_centroid)
        GEOSGeom_destroy_r(ctx, g_centroid)
        GEOSGeom_destroy_r(ctx, g_geos)
        if g_tg == NULL:
            raise RuntimeError("Failed to convert GEOS geometry to TG")
        if tg_geom_error(g_tg) != NULL:
            err_msg = tg_geom_error(g_tg).decode("utf-8")
            tg_geom_free(g_tg)
            raise RuntimeError(f"centroid: TGX conversion error: {err_msg}")
        cdef Geometry centroid_geom = _geometry_from_ptr(g_tg)
        if tg_geom_typeof(centroid_geom.geom) == 1 and tg_geom_is_empty(centroid_geom.geom) == 0:
            self._cached_centroid = Point(centroid_geom.x, centroid_geom.y)
            return self._cached_centroid
        self._cached_centroid = _materialize_concrete_geometry(centroid_geom)
        return self._cached_centroid

    @property
    def convex_hull(self) -> Geometry:
        """
        Return the convex hull of the geometry.

        The convex hull is the smallest convex geometry that encloses all points
        in the input geometry. It is equivalent to the geometry you would get by
        stretching a rubber band around the points.

        Returns:
        --------
        Geometry
            A Polygon (or Point/LineString for degenerate cases) representing
            the convex hull

        Raises:
        -------
        RuntimeError
            If the convex hull calculation fails

        Examples:
        ---------
        >>> from togo import Polygon
        >>> poly = Polygon([(0, 0), (2, 0), (2, 2), (1, 1), (0, 2), (0, 0)])
        >>> hull = poly.convex_hull
        >>> print(hull.to_wkt())
        POLYGON((0 0,2 0,2 2,0 2,0 0))
        """
        cdef tg_point point
        cdef const tg_line *line
        cdef const tg_poly *poly
        cdef const tg_ring *exterior
        cdef const tg_point *points
        cdef tg_geom *cloned
        cdef tg_geom *small_hull
        cdef tg_point *point_array
        cdef int geom_type, point_count, i
        self._ensure_initialized("this")
        geom_type = tg_geom_typeof(self.geom)
        if geom_type == 1 and not tg_geom_is_empty(self.geom):
            point = tg_geom_point(self.geom)
            return Point(point.x, point.y)
        if geom_type == 4:
            point_count = tg_geom_num_points(self.geom)
            if point_count > 0:
                if (<size_t>point_count) > ((<size_t>-1) // sizeof(tg_point)):
                    raise OverflowError("Too many MultiPoint coordinates for convex hull")
                point_array = <tg_point *>malloc(
                    (<size_t>point_count) * sizeof(tg_point)
                )
                if point_array == NULL:
                    raise MemoryError("Failed to allocate MultiPoint convex hull points")
                try:
                    for i in range(point_count):
                        point_array[i] = tg_geom_point_at(self.geom, i)
                        if not isfinite(point_array[i].x) or not isfinite(point_array[i].y):
                            break
                    if i == point_count - 1 and isfinite(point_array[i].x) and isfinite(
                        point_array[i].y
                    ):
                        small_hull = _convex_hull_points(point_array, point_count)
                        return _geometry_from_ptr_concrete(small_hull)
                finally:
                    free(point_array)
        if geom_type == 2:
            line = tg_geom_line(self.geom)
            if tg_line_num_points(line) == 2:
                points = tg_line_points(line)
                if points[0].x != points[1].x or points[0].y != points[1].y:
                    cloned = tg_geom_clone(self.geom)
                    if cloned == NULL:
                        raise MemoryError("Failed to clone LineString in convex_hull")
                    return _geometry_from_ptr_concrete(cloned)
        elif geom_type == 3:
            poly = tg_geom_poly(self.geom)
            if tg_poly_num_holes(poly) == 0:
                exterior = tg_poly_exterior(poly)
                if tg_ring_convex(exterior):
                    cloned = tg_geom_clone(self.geom)
                    if cloned == NULL:
                        raise MemoryError("Failed to clone Polygon in convex_hull")
                    return _geometry_from_ptr_concrete(cloned)
        if geom_type == 2 and tg_line_num_points(line) > 2:
            small_hull = _convex_hull_small(
                tg_line_points(line), tg_line_num_points(line)
            )
            if small_hull != NULL:
                return _geometry_from_ptr_concrete(small_hull)
        elif geom_type == 3 and tg_poly_num_holes(poly) == 0:
            exterior = tg_poly_exterior(poly)
            small_hull = _convex_hull_small(
                tg_ring_points(exterior), tg_ring_num_points(exterior)
            )
            if small_hull != NULL:
                return _geometry_from_ptr_concrete(small_hull)

        cdef GEOSContextHandle_t ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        cdef GEOSGeometry *g_geos = tg_geom_to_geos(ctx, self.geom)
        if g_geos == NULL:
            raise RuntimeError("Failed to convert TG geometry to GEOS")

        cdef GEOSGeometry *g_hull = GEOSConvexHull_r(ctx, g_geos)
        if g_hull == NULL:
            GEOSGeom_destroy_r(ctx, g_geos)
            raise RuntimeError("GEOSConvexHull failed")

        cdef tg_geom *g_tg = tg_geom_from_geos(ctx, g_hull)
        GEOSGeom_destroy_r(ctx, g_hull)
        GEOSGeom_destroy_r(ctx, g_geos)
        if g_tg == NULL:
            raise RuntimeError("Failed to convert GEOS geometry to TG")
        if tg_geom_error(g_tg) != NULL:
            err_msg = tg_geom_error(g_tg).decode("utf-8")
            tg_geom_free(g_tg)
            raise RuntimeError(f"convex_hull: TGX conversion error: {err_msg}")
        return _geometry_from_ptr(g_tg)

    def intersection(self, other) -> Geometry:
        """
        Return the geometric intersection of this geometry with another.

        The intersection is the set of points common to both geometries.
        This method is compatible with Shapely's intersection.

        Parameters:
        -----------
        other : Geometry
            The other geometry to compute the intersection with

        Returns:
        --------
        Geometry
            A Geometry representing the intersection. The result type depends
            on the input geometries and their spatial relationship:
            - Point-Point: Point (if they overlap) or empty
            - Line-Line: Point, LineString, or MultiLineString
            - Polygon-Polygon: Point, LineString, Polygon, or MultiPolygon
            - Empty if geometries do not intersect

        Raises:
        -------
        RuntimeError
            If the intersection calculation fails

        Examples:
        ---------
        >>> from togo import Geometry
        >>> poly1 = Geometry("POLYGON((0 0, 2 0, 2 2, 0 2, 0 0))", fmt="wkt")
        >>> poly2 = Geometry("POLYGON((1 1, 3 1, 3 3, 1 3, 1 1))", fmt="wkt")
        >>> result = poly1.intersection(poly2)
        >>> print(result.geom_type)
        Polygon
        """
        cdef GEOSContextHandle_t ctx
        cdef GEOSGeometry *g1_geos
        cdef GEOSGeometry *g2_geos
        cdef GEOSGeometry *g_intersection
        cdef tg_geom *g_tg
        cdef tg_geom *empty
        cdef tg_geom *fast_result
        cdef Geometry other_geom
        cdef Geometry lhs_geom
        cdef Geometry rhs_geom
        cdef tg_rect lhs_rect
        cdef tg_rect rhs_rect

        # Coerce wrapper geometry objects
        if other is None:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        try:
            other_geom = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            # Return empty geometry collection
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        self._ensure_overlay_safe(other_geom)

        lhs_geom = self
        rhs_geom = other_geom
        if tg_geom_dims(self.geom) > 2:
            lhs_geom = force_2d(self)
        if tg_geom_dims(other_geom.geom) > 2:
            rhs_geom = force_2d(other_geom)

        if tg_geom_is_empty(lhs_geom.geom) != 0 or tg_geom_is_empty(rhs_geom.geom) != 0:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr_concrete(empty)

        lhs_rect = tg_geom_rect(lhs_geom.geom)
        rhs_rect = tg_geom_rect(rhs_geom.geom)
        if (
            lhs_rect.max.x < rhs_rect.min.x
            or rhs_rect.max.x < lhs_rect.min.x
            or lhs_rect.max.y < rhs_rect.min.y
            or rhs_rect.max.y < lhs_rect.min.y
        ):
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr_concrete(empty)

        if tg_geom_equals(lhs_geom.geom, rhs_geom.geom):
            fast_result = tg_geom_clone(lhs_geom.geom)
            if fast_result == NULL:
                raise MemoryError("Failed to clone geometry in intersection")
            return _geometry_from_ptr_concrete(fast_result)
        if tg_geom_covers(lhs_geom.geom, rhs_geom.geom):
            fast_result = tg_geom_clone(rhs_geom.geom)
            if fast_result == NULL:
                raise MemoryError("Failed to clone geometry in intersection")
            return _geometry_from_ptr_concrete(fast_result)
        if tg_geom_covers(rhs_geom.geom, lhs_geom.geom):
            fast_result = tg_geom_clone(lhs_geom.geom)
            if fast_result == NULL:
                raise MemoryError("Failed to clone geometry in intersection")
            return _geometry_from_ptr_concrete(fast_result)

        ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        g1_geos = tg_geom_to_geos(ctx, lhs_geom.geom)
        if g1_geos == NULL:
            raise RuntimeError("Failed to convert first geometry to GEOS")

        g2_geos = tg_geom_to_geos(ctx, rhs_geom.geom)
        if g2_geos == NULL:
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("Failed to convert second geometry to GEOS")

        g_intersection = GEOSIntersection_r(ctx, g1_geos, g2_geos)
        if g_intersection == NULL:
            GEOSGeom_destroy_r(ctx, g2_geos)
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("GEOSIntersection failed")

        g_tg = tg_geom_from_geos(ctx, g_intersection)
        GEOSGeom_destroy_r(ctx, g_intersection)
        GEOSGeom_destroy_r(ctx, g2_geos)
        GEOSGeom_destroy_r(ctx, g1_geos)
        if g_tg == NULL:
            raise RuntimeError("Failed to convert GEOS geometry to TG")
        if tg_geom_error(g_tg) != NULL:
            err_msg = tg_geom_error(g_tg).decode("utf-8")
            tg_geom_free(g_tg)
            raise RuntimeError(f"intersection: TGX conversion error: {err_msg}")
        return _geometry_from_ptr_concrete(g_tg)

    def union(self, other) -> Geometry:
        """Return the geometric union of this geometry with another."""
        cdef GEOSContextHandle_t ctx
        cdef GEOSGeometry *g1_geos
        cdef GEOSGeometry *g2_geos
        cdef GEOSGeometry *g_union
        cdef tg_geom *g_tg
        cdef tg_geom *empty
        cdef tg_geom *cloned
        cdef tg_geom *fast_result
        cdef const tg_poly *disjoint_polys[2]
        cdef Geometry other_geom
        cdef Geometry lhs_geom
        cdef Geometry rhs_geom

        if other is None:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr_concrete(empty)

        try:
            other_geom = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr_concrete(empty)

        self._ensure_overlay_safe(other_geom)

        lhs_geom = self
        rhs_geom = other_geom
        if tg_geom_dims(self.geom) > 2:
            lhs_geom = force_2d(self)
        if tg_geom_dims(other_geom.geom) > 2:
            rhs_geom = force_2d(other_geom)

        if tg_geom_is_empty(lhs_geom.geom) != 0:
            cloned = tg_geom_clone(rhs_geom.geom)
            if cloned == NULL:
                raise MemoryError("Failed to clone geometry in union")
            return _geometry_from_ptr_concrete(cloned)
        if tg_geom_is_empty(rhs_geom.geom) != 0:
            cloned = tg_geom_clone(lhs_geom.geom)
            if cloned == NULL:
                raise MemoryError("Failed to clone geometry in union")
            return _geometry_from_ptr_concrete(cloned)

        if tg_geom_equals(lhs_geom.geom, rhs_geom.geom):
            fast_result = tg_geom_clone(lhs_geom.geom)
            if fast_result == NULL:
                raise MemoryError("Failed to clone geometry in union")
            return _geometry_from_ptr_concrete(fast_result)
        if tg_geom_covers(lhs_geom.geom, rhs_geom.geom):
            fast_result = tg_geom_clone(lhs_geom.geom)
            if fast_result == NULL:
                raise MemoryError("Failed to clone geometry in union")
            return _geometry_from_ptr_concrete(fast_result)
        if tg_geom_covers(rhs_geom.geom, lhs_geom.geom):
            fast_result = tg_geom_clone(rhs_geom.geom)
            if fast_result == NULL:
                raise MemoryError("Failed to clone geometry in union")
            return _geometry_from_ptr_concrete(fast_result)
        if (
            tg_geom_typeof(lhs_geom.geom) == 3
            and tg_geom_typeof(rhs_geom.geom) == 3
            and tg_geom_disjoint(lhs_geom.geom, rhs_geom.geom)
        ):
            disjoint_polys[0] = tg_geom_poly(lhs_geom.geom)
            disjoint_polys[1] = tg_geom_poly(rhs_geom.geom)
            fast_result = tg_geom_new_multipolygon(disjoint_polys, 2)
            if fast_result == NULL:
                raise MemoryError("Failed to create MultiPolygon in union")
            return _geometry_from_ptr_concrete(fast_result)

        ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        g1_geos = tg_geom_to_geos(ctx, lhs_geom.geom)
        if g1_geos == NULL:
            raise RuntimeError("Failed to convert first geometry to GEOS")

        g2_geos = tg_geom_to_geos(ctx, rhs_geom.geom)
        if g2_geos == NULL:
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("Failed to convert second geometry to GEOS")

        g_union = GEOSUnion_r(ctx, g1_geos, g2_geos)
        if g_union == NULL:
            GEOSGeom_destroy_r(ctx, g2_geos)
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("GEOSUnion failed")

        g_tg = tg_geom_from_geos(ctx, g_union)
        GEOSGeom_destroy_r(ctx, g_union)
        GEOSGeom_destroy_r(ctx, g2_geos)
        GEOSGeom_destroy_r(ctx, g1_geos)
        if g_tg == NULL:
            raise RuntimeError("Failed to convert GEOS geometry to TG")
        if tg_geom_error(g_tg) != NULL:
            err_msg = tg_geom_error(g_tg).decode("utf-8")
            tg_geom_free(g_tg)
            raise RuntimeError(f"union: TGX conversion error: {err_msg}")
        return _geometry_from_ptr_concrete(g_tg)

    def difference(self, other) -> Geometry:
        """Return the geometric difference of this geometry and another."""
        cdef GEOSContextHandle_t ctx
        cdef GEOSGeometry *g1_geos
        cdef GEOSGeometry *g2_geos
        cdef GEOSGeometry *g_difference
        cdef tg_geom *g_tg
        cdef tg_geom *empty
        cdef tg_geom *cloned
        cdef Geometry other_geom
        cdef Geometry lhs_geom
        cdef Geometry rhs_geom

        if other is None:
            cloned = tg_geom_clone(self.geom)
            if cloned == NULL:
                raise MemoryError("Failed to clone geometry in difference")
            return _geometry_from_ptr_concrete(cloned)

        try:
            other_geom = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr_concrete(empty)

        self._ensure_overlay_safe(other_geom)

        lhs_geom = self
        rhs_geom = other_geom
        if tg_geom_dims(self.geom) > 2:
            lhs_geom = force_2d(self)
        if tg_geom_dims(other_geom.geom) > 2:
            rhs_geom = force_2d(other_geom)

        if tg_geom_is_empty(lhs_geom.geom) != 0:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr_concrete(empty)
        if tg_geom_is_empty(rhs_geom.geom) != 0:
            cloned = tg_geom_clone(lhs_geom.geom)
            if cloned == NULL:
                raise MemoryError("Failed to clone geometry in difference")
            return _geometry_from_ptr_concrete(cloned)
        if tg_geom_disjoint(lhs_geom.geom, rhs_geom.geom):
            cloned = tg_geom_clone(lhs_geom.geom)
            if cloned == NULL:
                raise MemoryError("Failed to clone geometry in difference")
            return _geometry_from_ptr_concrete(cloned)

        ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        g1_geos = tg_geom_to_geos(ctx, lhs_geom.geom)
        if g1_geos == NULL:
            raise RuntimeError("Failed to convert first geometry to GEOS")

        g2_geos = tg_geom_to_geos(ctx, rhs_geom.geom)
        if g2_geos == NULL:
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("Failed to convert second geometry to GEOS")

        g_difference = GEOSDifference_r(ctx, g1_geos, g2_geos)
        if g_difference == NULL:
            GEOSGeom_destroy_r(ctx, g2_geos)
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("GEOSDifference failed")

        g_tg = tg_geom_from_geos(ctx, g_difference)
        if g_tg == NULL:
            GEOSGeom_destroy_r(ctx, g_difference)
            GEOSGeom_destroy_r(ctx, g2_geos)
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("Failed to convert GEOS geometry to TG")

        GEOSGeom_destroy_r(ctx, g_difference)
        GEOSGeom_destroy_r(ctx, g2_geos)
        GEOSGeom_destroy_r(ctx, g1_geos)

        return _geometry_from_ptr_concrete(g_tg)

    def project(self, point, normalized: bool = False) -> float:
        """Return distance along a linear geometry to the nearest point projection."""
        cdef GEOSContextHandle_t ctx
        cdef GEOSGeometry *g_line
        cdef GEOSGeometry *g_point
        cdef double result
        cdef Geometry point_geom
        cdef double total_len
        cdef int t

        self._ensure_initialized("this")
        t = tg_geom_typeof(self.geom)
        if t not in (2, 5):
            raise TypeError(
                "project() is only defined for LineString and MultiLineString geometries"
            )

        point_geom = _coerce_geometry_or_raise(point, "point")

        if (
            t == 2
            and tg_geom_typeof(point_geom.geom) == 1
            and tg_geom_is_empty(point_geom.geom) == 0
            and tg_line_num_points(tg_geom_line(self.geom)) >= 2
        ):
            result = _line_project(
                tg_geom_line(self.geom), tg_geom_point(point_geom.geom), &total_len
            )
            if normalized:
                if total_len <= 0.0:
                    return 0.0
                return max(0.0, min(1.0, result / total_len))
            return result

        ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        g_line = tg_geom_to_geos(ctx, self.geom)
        if g_line == NULL:
            raise RuntimeError("Failed to convert line geometry to GEOS")

        g_point = tg_geom_to_geos(ctx, point_geom._get_c_geom())
        if g_point == NULL:
            GEOSGeom_destroy_r(ctx, g_line)
            raise RuntimeError("Failed to convert point geometry to GEOS")

        result = GEOSProject_r(ctx, g_line, g_point)
        GEOSGeom_destroy_r(ctx, g_point)
        GEOSGeom_destroy_r(ctx, g_line)

        if result < 0:
            raise RuntimeError("GEOSProject failed")

        if normalized:
            total_len = self.length
            if total_len <= 0.0:
                return 0.0
            return max(0.0, min(1.0, result / total_len))

        return result

    cdef tuple _get_nearest_point_coords(self, Geometry other):
        """
        Extract the nearest point coordinates, using native TG paths where available.

        Returns a tuple of (x1, y1, x2, y2) representing the two nearest points
        between this geometry and the other geometry.

        This method is shared by nearest_points() and shortest_line().

        Parameters:
        -----------
        other : Geometry
            The other geometry to find the nearest points to

        Returns:
        --------
        tuple
            A tuple of (x1, y1, x2, y2) representing coordinates of the two
            nearest points

        Raises:
        -------
        RuntimeError
            If the GEOS fallback fails
        """
        cdef GEOSContextHandle_t ctx
        cdef int self_type, other_type
        cdef tg_point self_point, other_point
        cdef double nearest_x, nearest_y
        cdef GEOSGeometry *g1_geos
        cdef GEOSGeometry *g2_geos
        cdef GEOSCoordSequence *coords
        cdef double x1, y1, x2, y2
        cdef int ret

        self_type = tg_geom_typeof(self.geom)
        other_type = tg_geom_typeof(other.geom)
        if (
            self_type == 1
            and other_type == 1
            and tg_geom_is_empty(self.geom) == 0
            and tg_geom_is_empty(other.geom) == 0
        ):
            self_point = tg_geom_point(self.geom)
            other_point = tg_geom_point(other.geom)
            return (self_point.x, self_point.y, other_point.x, other_point.y)
        if (
            self_type == 2
            and other_type == 1
            and tg_geom_is_empty(other.geom) == 0
            and tg_line_num_points(tg_geom_line(self.geom)) >= 2
        ):
            other_point = tg_geom_point(other.geom)
            _line_nearest_point(
                tg_geom_line(self.geom), other_point, &nearest_x, &nearest_y
            )
            return (nearest_x, nearest_y, other_point.x, other_point.y)
        if (
            self_type == 1
            and other_type == 2
            and tg_geom_is_empty(self.geom) == 0
            and tg_line_num_points(tg_geom_line(other.geom)) >= 2
        ):
            self_point = tg_geom_point(self.geom)
            _line_nearest_point(
                tg_geom_line(other.geom), self_point, &nearest_x, &nearest_y
            )
            return (self_point.x, self_point.y, nearest_x, nearest_y)

        ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        g1_geos = tg_geom_to_geos(ctx, self.geom)
        if g1_geos == NULL:
            raise RuntimeError("Failed to convert first TG geometry to GEOS")

        g2_geos = tg_geom_to_geos(ctx, other.geom)
        if g2_geos == NULL:
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("Failed to convert second TG geometry to GEOS")

        coords = GEOSNearestPoints_r(ctx, g1_geos, g2_geos)
        if coords == NULL:
            GEOSGeom_destroy_r(ctx, g2_geos)
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("GEOSNearestPoints failed")

        # Extract the two coordinates directly (GEOS always returns exactly 2 points)
        ret = GEOSCoordSeq_getXY_r(ctx, coords, 0, &x1, &y1)
        if ret != 1:
            GEOSCoordSeq_destroy_r(ctx, coords)
            GEOSGeom_destroy_r(ctx, g2_geos)
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("Failed to get first coordinate")

        ret = GEOSCoordSeq_getXY_r(ctx, coords, 1, &x2, &y2)
        if ret != 1:
            GEOSCoordSeq_destroy_r(ctx, coords)
            GEOSGeom_destroy_r(ctx, g2_geos)
            GEOSGeom_destroy_r(ctx, g1_geos)
            raise RuntimeError("Failed to get second coordinate")

        # Clean up GEOS resources
        GEOSCoordSeq_destroy_r(ctx, coords)
        GEOSGeom_destroy_r(ctx, g2_geos)
        GEOSGeom_destroy_r(ctx, g1_geos)

        return (x1, y1, x2, y2)

    def nearest_points(self, other) -> tuple:
        """
        Return a tuple of the nearest points between two geometries.

        Returns a tuple of two Point objects: (point_from_self, point_from_other).
        The first point is the nearest point in this geometry to the other geometry,
        and the second point is the nearest point in the other geometry to this geometry.

        This method is compatible with Shapely's nearest_points function.

        Parameters:
        -----------
        other : Geometry
            The other geometry to find the nearest point to

        Returns:
        --------
        tuple
            A tuple of (Point, Point) representing the nearest points between the two geometries

        Raises:
        -------
        ValueError
            If the operation fails
        """
        cdef Geometry other_geom
        try:
            other_geom = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            raise ValueError("other must be a Geometry object")

        # Use helper method to get coordinates
        cdef double x1, y1, x2, y2
        x1, y1, x2, y2 = self._get_nearest_point_coords(other_geom)

        # Create Point objects efficiently using __new__ to avoid __init__ overhead
        cdef Point pt1 = Point.__new__(Point)
        pt1.pt.x = x1
        pt1.pt.y = y1

        cdef Point pt2 = Point.__new__(Point)
        pt2.pt.x = x2
        pt2.pt.y = y2

        return (pt1, pt2)

    def shortest_line(self, other):
        """
        Return the shortest LineString connecting two geometries.

        This is the line connecting the nearest points between two geometries.
        This method is compatible with Shapely v2's shortest_line.

        Parameters:
        -----------
        other : Geometry
            The other geometry to find the shortest line to

        Returns:
        --------
        Line
            A LineString (Line) connecting the two nearest points

        Raises:
        -------
        ValueError
            If the operation fails
        """
        cdef Geometry other_geom
        try:
            other_geom = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            raise ValueError("other must be a Geometry object")

        # Use helper method to get coordinates
        cdef double x1, y1, x2, y2
        x1, y1, x2, y2 = self._get_nearest_point_coords(other_geom)

        # Create Line directly from coordinates using tg_line_new
        cdef tg_point *pts = <tg_point *>malloc(2 * sizeof(tg_point))
        if not pts:
            raise MemoryError("Failed to allocate points for Line")

        pts[0].x = x1
        pts[0].y = y1
        pts[1].x = x2
        pts[1].y = y2

        cdef tg_line *line_ptr = tg_line_new(pts, 2)
        free(pts)

        if not line_ptr:
            raise ValueError("Failed to create Line")

        # Create Line object and set ownership
        cdef Line result = Line.__new__(Line)
        result.line = line_ptr
        result.owns_pointer = True
        return result


cdef class Point:
    cdef tg_point pt
    cdef object _cached_geometry
    cdef object _cached_centroid

    def __init__(self, x: float, y: float):
        if not isfinite(x) or not isfinite(y):
            raise ValueError("Point coordinates must be finite")
        self.pt.x = x
        self.pt.y = y
        self._cached_geometry = None
        self._cached_centroid = None

    def __str__(self):
        return f"Point({self.pt.x}, {self.pt.y})"

    def __repr__(self):
        return self.__str__()

    def __eq__(self, other):
        if isinstance(other, Point):
            return self.pt.x == (<Point>other).pt.x and self.pt.y == (<Point>other).pt.y
        if isinstance(other, Geometry):
            try:
                return self.as_geometry().equals(other)
            except Exception:
                return False
        if hasattr(other, "as_geometry"):
            try:
                return self.as_geometry().equals(other.as_geometry())
            except Exception:
                return False
        return NotImplemented

    def __hash__(self):
        return hash((self.pt.x, self.pt.y))

    def __bool__(self) -> bool:
        return True

    def __reduce__(self):
        return (Point, (self.pt.x, self.pt.y))

    def __getattr__(self, name):
        # Delegate missing Shapely-style methods/properties to the Geometry view.
        return getattr(self.as_geometry(), name)

    @property
    def x(self) -> float:
        return self.pt.x

    @property
    def y(self) -> float:
        return self.pt.y

    def as_tuple(self) -> tuple:
        return (self.pt.x, self.pt.y)

    cdef tg_point _get_c_point(self) noexcept:
        return self.pt

    def as_geometry(self) -> Geometry:
        # Cache geometry result since Point is immutable
        if self._cached_geometry is None:
            self._cached_geometry = self._as_geometry()
        return self._cached_geometry

    cdef Geometry _as_geometry(self):
        return _geometry_from_ptr(tg_geom_new_point(self.pt))

    # Shapely-compatible properties
    @property
    def geom_type(self) -> str:
        """Returns 'Point' for Shapely compatibility"""
        return "Point"

    @property
    def coords(self) -> list:
        """Returns coordinate sequence for Shapely compatibility"""
        return [(self.pt.x, self.pt.y)]

    @property
    def bounds(self) -> tuple:
        """Returns (minx, miny, maxx, maxy) for Shapely compatibility"""
        return (self.pt.x, self.pt.y, self.pt.x, self.pt.y)

    @property
    def is_empty(self) -> bool:
        """Always False for non-null Point"""
        return False

    @property
    def is_valid(self) -> bool:
        """A Point is always valid."""
        return True

    @property
    def wkt(self) -> str:
        """Returns WKT representation"""
        return self.as_geometry().to_wkt()

    @property
    def wkb(self) -> bytes:
        """Returns WKB representation"""
        return self.as_geometry().to_wkb()

    @property
    def __geo_interface__(self) -> dict:
        """Returns GeoJSON-like dict for Shapely compatibility"""
        return {"type": "Point", "coordinates": [self.pt.x, self.pt.y]}

    def buffer(self, distance: float, quad_segs: int = 16,
               cap_style: int = 1, join_style: int = 1,
               mitre_limit: float = 5.0) -> Geometry:
        """
        Return a geometry that is this Point buffered by the given distance.
        This creates a circular polygon around the point.

        Parameters:
        -----------
        distance : float
            The buffer distance (radius) in the geometry's units
        quad_segs : int
            Number of segments per quadrant (default: 16). Higher values = smoother circle.
        cap_style : int
            End cap style: 1=round (default), 2=flat, 3=square
        join_style : int
            Join style: 1=round (default), 2=mitre, 3=bevel
        mitre_limit : float
            Mitre ratio limit for joins (default: 5.0)

        Returns:
        --------
        Geometry
            A new Geometry representing the buffered point (as a polygon)
        """
        return self.as_geometry().buffer(distance, quad_segs, cap_style, join_style, mitre_limit)

    def simplify(self, tolerance: float, preserve_topology: bool = True) -> Geometry:
        """
        Return a simplified geometry produced by the Douglas-Peucker algorithm.

        Parameters:
        -----------
        tolerance : float
            The tolerance distance. Coordinates of the simplified geometry will be no more
            than the tolerance distance from the original.
        preserve_topology : bool
            If True (default), use topology-preserving simplification.
            If False, use the standard Douglas-Peucker algorithm.

        Returns:
        --------
        Geometry
            A new Geometry representing the simplified shape
        """
        return self.as_geometry().simplify(tolerance, preserve_topology)

    def nearest_points(self, other) -> tuple:
        """
        Return a tuple of the nearest points between this point and another geometry.

        Returns a tuple of two Point objects: (point_from_self, point_from_other).

        Parameters:
        -----------
        other : Geometry, Point, LineString, Polygon, or other geometry
            The other geometry to find the nearest point to

        Returns:
        --------
        tuple
            A tuple of (Point, Point) representing the nearest points between the two geometries

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().nearest_points(other)
        elif hasattr(other, "as_geometry"):
            # Assume it's another geometry type with as_geometry method
            return self.as_geometry().nearest_points(other.as_geometry())
        raise ValueError(f"other must be a Geometry object, got {type(other)}")

    def shortest_line(self, other):
        """
        Return the shortest LineString connecting this point to another geometry.

        This is the line connecting the nearest points between two geometries.
        This method is compatible with Shapely v2's shortest_line.

        Parameters:
        -----------
        other : Geometry, Point, LineString, Polygon, or other geometry
            The other geometry to find the shortest line to

        Returns:
        --------
        Line
            A LineString (Line) connecting the two nearest points

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().shortest_line(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().shortest_line(other.as_geometry())
        raise ValueError(f"other must be a Geometry object, got {type(other)}")

    @property
    def centroid(self):
        """
        Return the centroid of the point (which is the point itself).

        Returns:
        --------
        Geometry
            A Point geometry representing the centroid
        """
        if self._cached_centroid is None:
            self._cached_centroid = Point(self.pt.x, self.pt.y)
        return self._cached_centroid

    @property
    def convex_hull(self) -> Geometry:
        """
        Return the convex hull of the point (which is the point itself).

        Returns:
        --------
        Geometry
            A Point geometry representing the convex hull
        """
        return Point(self.pt.x, self.pt.y)

    def intersection(self, other) -> Geometry:
        """
        Return the geometric intersection of this point with another geometry.

        The intersection is the set of points common to both geometries.
        This method is compatible with Shapely's intersection.

        Parameters:
        -----------
        other : Geometry, Point, LineString, Polygon, or other geometry
            The other geometry to compute the intersection with

        Returns:
        --------
        Geometry
            A Geometry representing the intersection. May be empty if geometries
            do not intersect.

        Examples:
        ---------
        >>> from togo import Point, LineString
        >>> p = Point(1, 1)
        >>> line = LineString([(1, 1), (2, 2)])
        >>> result = p.intersection(line)
        >>> print(result.geom_type)
        Point
        """
        cdef tg_geom *empty

        if other is None:
            # Return empty geometry (Shapely-compatible)
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().intersection(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().intersection(other.as_geometry())

        # Return empty for unrecognized types (Shapely-compatible)
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    def union(self, other) -> Geometry:
        cdef tg_geom *empty

        if other is None:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().union(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().union(other.as_geometry())

        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)


cdef class Rect:
    cdef tg_rect rect
    cdef object _cached_geometry

    def __init__(self, min_pt: Point, max_pt: Point):
        self.rect.min = min_pt.pt
        self.rect.max = max_pt.pt
        self._cached_geometry = None

    def __str__(self):
        return (
            f"Rect(min=({self.rect.min.x}, {self.rect.min.y}), "
            f"max=({self.rect.max.x}, {self.rect.max.y}))"
        )

    def __repr__(self):
        return self.__str__()

    @property
    def min(self) -> Point:
        return Point(self.rect.min.x, self.rect.min.y)

    @property
    def max(self) -> Point:
        return Point(self.rect.max.x, self.rect.max.y)

    def center(self) -> Point:
        cdef tg_point c = tg_rect_center(self.rect)
        return Point(c.x, c.y)

    cdef tg_rect _get_c_rect(self) noexcept:
        return self.rect

    def expand(self, other) -> Rect:
        cdef tg_rect r
        if isinstance(other, Rect):
            r = tg_rect_expand(self.rect, (<Rect>other)._get_c_rect())
            return Rect(Point(r.min.x, r.min.y), Point(r.max.x, r.max.y))
        elif isinstance(other, Point):
            r = tg_rect_expand_point(self.rect, (<Point>other)._get_c_point())
            return Rect(Point(r.min.x, r.min.y), Point(r.max.x, r.max.y))
        else:
            raise TypeError("expand expects Rect or Point")

    def intersects(self, other) -> bool:
        if isinstance(other, Rect):
            return tg_rect_intersects_rect(
                self.rect, (<Rect>other)._get_c_rect()
            )
        elif isinstance(other, Point):
            return tg_rect_intersects_point(
                self.rect, (<Point>other)._get_c_point()
            )
        else:
            raise TypeError("intersects expects Rect or Point")

    def as_geometry(self) -> Geometry:
        # Cache geometry result since Rect is immutable
        if self._cached_geometry is None:
            self._cached_geometry = self._as_geometry()
        return self._cached_geometry

    cdef Geometry _as_geometry(self):
        minx, miny = self.rect.min.x, self.rect.min.y
        maxx, maxy = self.rect.max.x, self.rect.max.y
        corners = [
            (minx, miny),
            (maxx, miny),
            (maxx, maxy),
            (minx, maxy),
            (minx, miny)
        ]
        ring = Ring(corners)
        poly = Poly(ring)
        return _geometry_from_ptr(tg_geom_new_polygon(poly.poly))


cdef class Ring:
    cdef tg_ring *ring
    cdef bint owns_pointer
    cdef object _cached_geometry
    cdef object _cached_area
    cdef object _cached_length
    cdef object _cached_bounds

    def __init__(self, points):
        if not isinstance(points, list):
            points = list(points)
        cdef int n = _checked_c_count(points, "points")
        cdef int i
        cdef double x
        cdef double y
        cdef double first_x, first_y, last_x, last_y
        cdef bint appended_first

        appended_first = False

        # Auto-close the ring if it's not already closed (for Shapely compatibility)
        if n > 0:
            first_x, first_y = _coerce_xy(points[0], "points[0]")
            last_x, last_y = _coerce_xy(points[-1], "points[-1]")
            # Check if first and last points are different (within floating point tolerance)
            if not (abs(first_x - last_x) < 1e-10 and abs(first_y - last_y) < 1e-10):
                # Ring is not closed, add first point at the end
                points.append(points[0])
                n = _checked_c_count(points, "points")
                appended_first = True

        if (<size_t>(<unsigned int>n)) > ((<size_t>-1) // sizeof(tg_point)):
            raise OverflowError("points is too large")
        cdef tg_point *pts = <tg_point *>malloc((<size_t>(<unsigned int>n)) * sizeof(tg_point))
        if not pts:
            raise MemoryError("Failed to allocate points for Ring")
        try:
            if n > 0:
                # Reuse already-coerced endpoints to avoid duplicate coercion work.
                pts[0].x = first_x
                pts[0].y = first_y
            for i in range(1, n):
                if i == n - 1:
                    if appended_first:
                        pts[i].x = first_x
                        pts[i].y = first_y
                        continue
                    pts[i].x = last_x
                    pts[i].y = last_y
                    continue
                x, y = _coerce_xy(points[i], "points")
                pts[i].x = x
                pts[i].y = y
            self.ring = tg_ring_new(pts, n)
        finally:
            free(pts)
        if not self.ring:
            raise ValueError("Failed to create Ring")
        self.owns_pointer = True
        self._cached_geometry = None
        self._cached_area = None
        self._cached_length = None
        self._cached_bounds = None

    def __str__(self):
        try:
            n = tg_ring_num_points(self.ring)
            pts = tg_ring_points(self.ring)
            pypts = [(pts[i].x, pts[i].y) for i in range(n)]
            return f"Ring(n={n}, points={pypts})"
        except Exception:
            return "Ring(<unavailable>)"

    def __repr__(self):
        return self.__str__()

    def __eq__(self, other):
        cdef Geometry other_g
        if other is None:
            return False
        try:
            other_g = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            return NotImplemented
        return self.as_geometry().equals(other_g)

    def __hash__(self):
        return hash(self.as_geometry().to_wkb())

    def __bool__(self) -> bool:
        return not self.is_empty

    def __reduce__(self):
        return (Ring, (self.points(as_tuples=True),))

    def __getattr__(self, name):
        # Delegate missing Shapely-style methods/properties to the Geometry view.
        return getattr(self.as_geometry(), name)

    @staticmethod
    cdef Ring from_ptr(tg_ring *ptr):
        if ptr == NULL:
            raise ValueError("Received NULL Ring pointer")
        cdef tg_ring *cloned = tg_ring_clone(ptr)
        if cloned == NULL:
            raise MemoryError("Failed to clone Ring pointer")
        cdef Ring r = Ring.__new__(Ring)
        r.ring = cloned
        r.owns_pointer = True
        r._cached_geometry = None
        return r

    cdef tg_ring *_get_c_ring(self) noexcept:
        return self.ring

    def __dealloc__(self):
        if self.ring and self.owns_pointer:
            tg_ring_free(self.ring)

    @property
    def num_points(self) -> int:
        return tg_ring_num_points(self.ring)

    def points(self, as_tuples=False) -> list[tuple] | list[Point]:
        cdef int n = tg_ring_num_points(self.ring)
        cdef const tg_point *pts = tg_ring_points(self.ring)
        if as_tuples:
            return [(pts[i].x, pts[i].y) for i in range(n)]
        else:
            return [Point(pts[i].x, pts[i].y) for i in range(n)]

    @property
    def area(self) -> float:
        if self._cached_area is None:
            self._cached_area = tg_ring_area(self.ring)
        return self._cached_area

    @property
    def length(self) -> float:
        if self._cached_length is None:
            self._cached_length = tg_ring_perimeter(self.ring)
        return self._cached_length

    def rect(self) -> Rect:
        cdef tg_rect r
        if self._cached_bounds is None:
            r = tg_ring_rect(self.ring)
            self._cached_bounds = Rect(
                Point(r.min.x, r.min.y), Point(r.max.x, r.max.y)
            )
        return self._cached_bounds

    @property
    def is_convex(self) -> bool:
        return tg_ring_convex(self.ring)

    @property
    def is_clockwise(self) -> bool:
        return tg_ring_clockwise(self.ring)

    def as_geometry(self) -> Geometry:
        # Cache geometry result since Ring is immutable
        if self._cached_geometry is None:
            self._cached_geometry = self._as_geometry()
        return self._cached_geometry

    cdef Geometry _as_geometry(self):
        cdef tg_poly *p = tg_poly_new(self.ring, NULL, 0)
        if not p:
            raise ValueError("Failed to create Poly from Ring")
        cdef tg_geom *g = tg_geom_new_polygon(<const tg_poly *>p)
        tg_poly_free(p)
        if not g:
            raise ValueError("Failed to create Geometry from Ring")
        return _geometry_from_ptr(g)

    def as_poly(self) -> Poly:
        # Build a new Poly object from this Ring
        return Poly(self)

    # Shapely-compatible properties
    @property
    def coords(self):
        """Returns coordinate sequence for Shapely compatibility"""
        return self.points(as_tuples=True)

    @property
    def is_empty(self):
        """Check if Ring is empty"""
        return tg_ring_num_points(self.ring) == 0

    @property
    def is_valid(self):
        """A Ring is always valid."""
        return True

    @property
    def __geo_interface__(self) -> dict:
        """Returns GeoJSON-like dict for Shapely compatibility."""
        return {"type": "LinearRing", "coordinates": self.points(as_tuples=True)}

    def buffer(self, distance: float, quad_segs: int = 16,
               cap_style: int = 1, join_style: int = 1,
               mitre_limit: float = 5.0) -> Geometry:
        """
        Return a geometry that is this Ring buffered by the given distance.

        Parameters:
        -----------
        distance : float
            The buffer distance in the geometry's units. Positive = outward, negative = inward
        quad_segs : int
            Number of segments per quadrant (default: 16). Higher values = smoother buffer.
        cap_style : int
            End cap style: 1=round (default), 2=flat, 3=square
        join_style : int
            Join style: 1=round (default), 2=mitre, 3=bevel
        mitre_limit : float
            Mitre ratio limit for joins (default: 5.0)

        Returns:
        --------
        Geometry
            A new Geometry representing the buffered ring
        """
        return self.as_geometry().buffer(distance, quad_segs, cap_style, join_style, mitre_limit)

    def simplify(self, tolerance: float, preserve_topology: bool = True) -> Geometry:
        """
        Return a simplified geometry produced by the Douglas-Peucker algorithm.

        Parameters:
        -----------
        tolerance : float
            The tolerance distance. Coordinates of the simplified geometry will be no more
            than the tolerance distance from the original.
        preserve_topology : bool
            If True (default), use topology-preserving simplification.
            If False, use the standard Douglas-Peucker algorithm.

        Returns:
        --------
        Geometry
            A new Geometry representing the simplified shape
        """
        return self.as_geometry().simplify(tolerance, preserve_topology)

    def nearest_points(self, other) -> tuple:
        """
        Return a tuple of the nearest points between this ring and another geometry.

        Returns a tuple of two Point objects: (point_from_self, point_from_other).

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry
            The other geometry to find the nearest point to

        Returns:
        --------
        tuple
            A tuple of (Point, Point) representing the nearest points between the two
            geometries

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().nearest_points(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().nearest_points(other.as_geometry())
        else:
            raise ValueError(f"other must be a Geometry object, got {type(other)}")

    def shortest_line(self, other):
        """
        Return the shortest LineString connecting this ring to another geometry.

        This is the line connecting the nearest points between two geometries.
        This method is compatible with Shapely v2's shortest_line.

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry
            The other geometry to find the shortest line to

        Returns:
        --------
        Line
            A LineString (Line) connecting the two nearest points

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().shortest_line(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().shortest_line(other.as_geometry())
        else:
            raise ValueError(f"other must be a Geometry object, got {type(other)}")

    @property
    def centroid(self):
        """
        Return the centroid of the ring.

        Returns:
        --------
        Geometry
            A Point geometry representing the centroid
        """
        return self.as_geometry().centroid

    @property
    def convex_hull(self) -> Geometry:
        """
        Return the convex hull of the ring.

        Returns:
        --------
        Geometry
            A Polygon (or LineString for collinear points) representing the convex hull
        """
        return self.as_geometry().convex_hull

    def intersection(self, other) -> Geometry:
        """
        Return the geometric intersection of this ring with another geometry.

        The intersection is the set of points common to both geometries.
        This method is compatible with Shapely's intersection.

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry
            The other geometry to compute the intersection with

        Returns:
        --------
        Geometry
            A Geometry representing the intersection. May be empty if geometries
            do not intersect.

        Examples:
        ---------
        >>> from togo import Ring, Point
        >>> ring = Ring([(0, 0), (4, 0), (4, 4), (0, 4), (0, 0)])
        >>> point = Point(2, 2)
        >>> result = ring.intersection(point.as_geometry())
        >>> print(result.geom_type)
        Point
        """
        cdef tg_geom *empty

        if other is None:
            # Return empty geometry (Shapely-compatible)
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().intersection(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().intersection(other.as_geometry())

        # Return empty for unrecognized types (Shapely-compatible)
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    def union(self, other) -> Geometry:
        cdef tg_geom *empty

        if other is None:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().union(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().union(other.as_geometry())

        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    def intersects(self, other) -> bool:
        """Check if this polygon intersects another geometry (Shapely-compatible).

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry type
            The other geometry to check intersection with

        Returns:
        --------
        bool
            True if the geometries intersect, False otherwise
        """
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        return self.as_geometry().intersects(other_g)

    @property
    def boundary(self):
        """Return the polygon boundary as LineString or MultiLineString (Shapely-compatible).

        Returns:
        --------
        Line or MultiLineString
            Exterior ring as LineString, or exterior + holes as MultiLineString
        """
        ext = self.exterior
        holes = self.interiors
        pts = ext.points(as_tuples=True)
        if len(holes) == 0:
            return Line(pts)
        lines = [pts]
        for hole in holes:
            lines.append(hole.points(as_tuples=True))
        return MultiLineString(lines)


cdef class Line:
    cdef tg_line *line
    cdef bint owns_pointer
    cdef object _cached_geometry
    cdef object _cached_length
    cdef object _cached_bounds

    def __init__(self, points):
        if not isinstance(points, list):
            points = list(points)
        cdef int n = _checked_c_count(points, "points")
        cdef int i
        cdef double x
        cdef double y
        if (<size_t>(<unsigned int>n)) > ((<size_t>-1) // sizeof(tg_point)):
            raise OverflowError("points is too large")
        cdef tg_point *pts = <tg_point *>malloc((<size_t>(<unsigned int>n)) * sizeof(tg_point))
        if not pts:
            raise MemoryError("Failed to allocate points for Line")
        try:
            for i in range(n):
                x, y = _coerce_xy(points[i], "points")
                pts[i].x = x
                pts[i].y = y
            self.line = tg_line_new(pts, n)
        finally:
            free(pts)
        if not self.line:
            raise ValueError("Failed to create Line")
        self.owns_pointer = True
        self._cached_geometry = None
        self._cached_length = None
        self._cached_bounds = None

    def __dealloc__(self):
        if self.line and self.owns_pointer:
            tg_line_free(self.line)

    def __str__(self):
        try:
            n = tg_line_num_points(self.line)
            pts = tg_line_points(self.line)
            pypts = [(pts[i].x, pts[i].y) for i in range(n)]
            return f"Line(n={n}, points={pypts})"
        except Exception:
            return "Line(<unavailable>)"

    def __repr__(self):
        return self.__str__()

    def __eq__(self, other):
        cdef Geometry other_g
        if other is None:
            return False
        try:
            other_g = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            return NotImplemented
        return self.as_geometry().equals(other_g)

    def __hash__(self):
        return hash(self.as_geometry().to_wkb())

    def __bool__(self) -> bool:
        return not self.is_empty

    def __reduce__(self):
        return (Line, (self.points(as_tuples=True),))

    def __getattr__(self, name):
        # Delegate missing Shapely-style methods/properties to the Geometry view.
        return getattr(self.as_geometry(), name)

    @property
    def num_points(self) -> int:
        return tg_line_num_points(self.line)

    def points(self, as_tuples=False) -> list[tuple] | list[Point]:
        cdef int n = tg_line_num_points(self.line)
        cdef const tg_point *pts = tg_line_points(self.line)
        if as_tuples:
            return [(pts[i].x, pts[i].y) for i in range(n)]
        else:
            return [Point(pts[i].x, pts[i].y) for i in range(n)]

    @property
    def length(self) -> float:
        if self._cached_length is None:
            self._cached_length = tg_line_length(self.line)
        return self._cached_length

    def rect(self) -> Rect:
        cdef tg_rect r
        if self._cached_bounds is None:
            r = tg_line_rect(self.line)
            self._cached_bounds = Rect(
                Point(r.min.x, r.min.y), Point(r.max.x, r.max.y)
            )
        return self._cached_bounds

    def is_clockwise(self) -> bool:
        return tg_line_clockwise(self.line)

    def as_geometry(self) -> Geometry:
        # Cache geometry result since Line is immutable
        if self._cached_geometry is None:
            self._cached_geometry = self._as_geometry()
        return self._cached_geometry

    cdef Geometry _as_geometry(self):
        cdef tg_geom *g = tg_geom_new_linestring(self.line)
        if not g:
            raise ValueError("Failed to create Geometry from LineString")
        return _geometry_from_ptr(g)

    cdef tg_line *_get_c_line(self) noexcept:
        return self.line

    def __getitem__(self, idx: int) -> Point:
        n = self.num_points
        if not (0 <= idx < n):
            raise IndexError("Line index out of range")
        cdef tg_point pt = tg_line_point_at(self.line, idx)
        return Point(pt.x, pt.y)

    # Shapely-compatible properties
    @property
    def geom_type(self) -> str:
        """Returns 'LineString' for Shapely compatibility"""
        return "LineString"

    @property
    def coords(self) -> list:
        """Returns coordinate sequence for Shapely compatibility"""
        return self.points(as_tuples=True)

    @property
    def bounds(self) -> tuple:
        """Returns (minx, miny, maxx, maxy) for Shapely compatibility"""
        cdef tg_rect r = tg_line_rect(self.line)
        return (r.min.x, r.min.y, r.max.x, r.max.y)

    @property
    def is_empty(self) -> bool:
        """Check if LineString is empty"""
        return tg_line_num_points(self.line) == 0

    @property
    def is_valid(self) -> bool:
        """A LineString is always valid."""
        return True

    @property
    def boundary(self) -> Geometry:
        """Return line endpoints as MultiPoint; closed lines have empty boundary."""
        cdef int n = tg_line_num_points(self.line)
        cdef const tg_point *pts
        if n < 2:
            return Geometry.from_multipoint([])
        pts = tg_line_points(self.line)
        if pts[0].x == pts[n - 1].x and pts[0].y == pts[n - 1].y:
            return Geometry.from_multipoint([])
        return Geometry.from_multipoint(
            [(pts[0].x, pts[0].y), (pts[n - 1].x, pts[n - 1].y)]
        )

    @property
    def wkt(self) -> str:
        """Returns WKT representation"""
        return self.as_geometry().to_wkt()

    @property
    def wkb(self) -> bytes:
        """Returns WKB representation"""
        return self.as_geometry().to_wkb()

    @property
    def __geo_interface__(self) -> dict:
        """Returns GeoJSON-like dict for Shapely compatibility"""
        return {"type": "LineString", "coordinates": self.points(as_tuples=True)}

    def buffer(self, distance: float, quad_segs: int = 16,
               cap_style: int = 1, join_style: int = 1,
               mitre_limit: float = 5.0) -> Geometry:
        """
        Return a geometry that is this LineString buffered by the given distance.

        Parameters:
        -----------
        distance : float
            The buffer distance in the geometry's units
        quad_segs : int
            Number of segments per quadrant (default: 16). Higher values = smoother buffer.
        cap_style : int
            End cap style: 1=round (default), 2=flat, 3=square
        join_style : int
            Join style: 1=round (default), 2=mitre, 3=bevel
        mitre_limit : float
            Mitre ratio limit for joins (default: 5.0)

        Returns:
        --------
        Geometry
            A new Geometry representing the buffered line
        """
        return self.as_geometry().buffer(distance, quad_segs, cap_style, join_style, mitre_limit)

    def simplify(self, tolerance: float, preserve_topology: bool = True) -> Geometry:
        """
        Return a simplified geometry produced by the Douglas-Peucker algorithm.

        Parameters:
        -----------
        tolerance : float
            The tolerance distance. Coordinates of the simplified geometry will be no more
            than the tolerance distance from the original.
        preserve_topology : bool
            If True (default), use topology-preserving simplification.
            If False, use the standard Douglas-Peucker algorithm.

        Returns:
        --------
        Geometry
            A new Geometry representing the simplified shape
        """
        return self.as_geometry().simplify(tolerance, preserve_topology)

    def nearest_points(self, other) -> tuple:
        """
        Return a tuple of the nearest points between this line and another geometry.

        Returns a tuple of two Point objects: (point_from_self, point_from_other).

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry
            The other geometry to find the nearest point to

        Returns:
        --------
        tuple
            A tuple of (Point, Point) representing the nearest points between the two geometries

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().nearest_points(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().nearest_points(other.as_geometry())
        raise ValueError(f"other must be a Geometry object, got {type(other)}")

    def shortest_line(self, other):
        """
        Return the shortest LineString connecting this line to another geometry.

        This is the line connecting the nearest points between two geometries.
        This method is compatible with Shapely v2's shortest_line.

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry
            The other geometry to find the shortest line to

        Returns:
        --------
        Line
            A LineString (Line) connecting the two nearest points

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().shortest_line(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().shortest_line(other.as_geometry())
        else:
            raise ValueError(f"other must be a Geometry object, got {type(other)}")

    @property
    def centroid(self):
        """
        Return the centroid of the linestring.

        Returns:
        --------
        Geometry
            A Point geometry representing the centroid
        """
        return self.as_geometry().centroid

    @property
    def convex_hull(self) -> Geometry:
        """
        Return the convex hull of the linestring.

        Returns:
        --------
        Geometry
            A Polygon (or LineString for collinear points) representing the convex hull
        """
        return self.as_geometry().convex_hull

    def intersection(self, other) -> Geometry:
        """
        Return the geometric intersection of this linestring with another geometry.

        The intersection is the set of points common to both geometries.
        This method is compatible with Shapely's intersection.

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry
            The other geometry to compute the intersection with

        Returns:
        --------
        Geometry
            A Geometry representing the intersection. May be empty if geometries
            do not intersect.

        Examples:
        ---------
        >>> from togo import LineString, Polygon
        >>> line = LineString([(0, 0), (2, 2)])
        >>> poly = Polygon([(1, 0), (3, 0), (3, 2), (1, 2), (1, 0)])
        >>> result = line.intersection(poly)
        >>> print(result.geom_type)
        LineString
        """
        cdef tg_geom *empty

        if other is None:
            # Return empty geometry (Shapely-compatible)
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().intersection(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().intersection(other.as_geometry())

        # Return empty for unrecognized types (Shapely-compatible)
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    def union(self, other) -> Geometry:
        cdef tg_geom *empty

        if other is None:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().union(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().union(other.as_geometry())

        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    def project(self, point, normalized: bool = False) -> float:
        """Return the distance along the line to the nearest point on the line
        to the given point (Shapely-compatible).

        Parameters:
        -----------
        point : Point, Geometry, or any geometry with as_geometry()
            The point to project onto the line

        Returns:
        --------
        float
            The distance along the line from its start to the projected point
        """
        return self.as_geometry().project(point, normalized)


cdef class Poly:
    cdef tg_poly *poly
    cdef bint owns_pointer
    cdef object _cached_geometry
    cdef object _cached_exterior
    cdef object _cached_geo_interface
    cdef object _cached_bounds
    cdef object _cached_area
    cdef object _cached_length

    def __init__(self, exterior, holes=None):
        cdef int nholes = 0
        cdef int i
        cdef tg_ring **hole_ptrs = NULL
        cdef tg_ring **holes_arr = NULL
        cdef tg_ring *ext_ring
        cdef tg_ring *hole_ptr
        if not isinstance(exterior, Ring):
            raise TypeError("exterior must be a Ring")
        ext_ring = (<Ring>exterior)._get_c_ring()
        if ext_ring == NULL:
            raise ValueError("exterior Ring is not initialized")
        # Handle holes
        if holes is None or len(holes) == 0:
            nholes = 0
            holes_arr = NULL
        else:
            nholes = _checked_c_count(holes, "holes")
            if (<size_t>(<unsigned int>nholes)) > ((<size_t>-1) // sizeof(tg_ring *)):
                raise OverflowError("holes is too large")
            hole_ptrs = <tg_ring **>malloc(
                (<size_t>(<unsigned int>nholes)) * sizeof(tg_ring *)
            )
            if not hole_ptrs:
                raise MemoryError("Failed to allocate holes array")
            try:
                for i in range(nholes):
                    if not isinstance(holes[i], Ring):
                        raise TypeError("holes must be a list of Ring")
                    hole_ptr = (<Ring>holes[i])._get_c_ring()
                    if hole_ptr == NULL:
                        raise ValueError(f"hole {i} Ring is not initialized")
                    hole_ptrs[i] = hole_ptr
            except Exception:
                free(hole_ptrs)
                raise
            holes_arr = hole_ptrs
        self.poly = tg_poly_new(ext_ring, <const tg_ring * const *>holes_arr, nholes)
        if hole_ptrs != NULL:
            free(hole_ptrs)
        if not self.poly:
            raise ValueError("Failed to create Poly")
        self.owns_pointer = True
        self._cached_geometry = None
        self._cached_exterior = None
        self._cached_geo_interface = None
        self._cached_bounds = None
        self._cached_area = None
        self._cached_length = None

    def __dealloc__(self):
        if self.poly and self.owns_pointer:
            tg_poly_free(self.poly)

    def __str__(self):
        try:
            ext_n = tg_poly_num_holes(self.poly)  # temporarily store holes count
            # rect
            r = tg_poly_rect(self.poly)
            rect_str = f"(({r.min.x}, {r.min.y}), ({r.max.x}, {r.max.y}))"
            holes_n = ext_n
            return f"Poly(holes={holes_n}, rect={rect_str})"
        except Exception:
            return "Poly(<unavailable>)"

    def __repr__(self):
        return self.__str__()

    def __eq__(self, other):
        cdef Geometry other_g
        if other is None:
            return False
        try:
            other_g = _coerce_geometry_or_raise(other, "other")
        except TypeError:
            return NotImplemented
        return self.as_geometry().equals(other_g)

    def __hash__(self):
        return hash(self.as_geometry().to_wkb())

    def __bool__(self) -> bool:
        return not self.is_empty

    def __reduce__(self):
        cdef int i
        cdef int nholes = tg_poly_num_holes(self.poly)
        cdef list hole_coords = []
        for i in range(nholes):
            hole_coords.append(_ring_points_as_tuples_from_ptr(tg_poly_hole_at(self.poly, i)))
        return (
            _restore_poly_as,
            (
                type(self),
                _ring_points_as_tuples_from_ptr(tg_poly_exterior(self.poly)),
                hole_coords,
            ),
        )

    def __getattr__(self, name):
        # Delegate missing Shapely-style methods/properties to the Geometry view.
        return getattr(self.as_geometry(), name)

    def _get_cached_exterior(self, ring_type):
        cdef const tg_ring *ext
        if self._cached_exterior is None:
            ext = tg_poly_exterior(self.poly)
            if ring_type is Ring:
                self._cached_exterior = Ring.from_ptr(<tg_ring *>ext)
            else:
                self._cached_exterior = ring_type(_ring_points_as_tuples_from_ptr(ext))
        return self._cached_exterior

    @property
    def exterior(self) -> Ring:
        return <Ring>self._get_cached_exterior(Ring)

    def num_holes(self) -> int:
        return tg_poly_num_holes(self.poly)

    @staticmethod
    cdef Poly _from_c_poly(tg_poly *ptr):
        if ptr == NULL:
            raise ValueError("Received NULL Polygon pointer")
        cdef tg_poly *cloned = tg_poly_clone(ptr)
        if cloned == NULL:
            raise MemoryError("Failed to clone Polygon pointer")
        cdef Poly poly = Poly.__new__(Poly)
        poly.poly = cloned
        poly.owns_pointer = True
        poly._cached_geometry = None
        poly._cached_exterior = None
        poly._cached_geo_interface = None
        poly._cached_bounds = None
        poly._cached_area = None
        poly._cached_length = None
        return poly

    def hole(self, idx: int) -> Ring:
        cdef const tg_ring *h = tg_poly_hole_at(self.poly, idx)
        return Ring.from_ptr(<tg_ring *>h)

    def rect(self) -> Rect:
        cdef tg_rect r = tg_poly_rect(self.poly)
        return Rect(Point(r.min.x, r.min.y), Point(r.max.x, r.max.y))

    def is_clockwise(self) -> bool:
        return tg_poly_clockwise(self.poly)

    def as_geometry(self) -> Geometry:
        # Cache geometry result since Poly is immutable
        if self._cached_geometry is None:
            self._cached_geometry = self._as_geometry()
        return self._cached_geometry

    cdef Geometry _as_geometry(self):
        cdef tg_geom *g = tg_geom_new_polygon(self.poly)
        if not g:
            raise ValueError("Failed to create Geometry from Polygon")
        return _geometry_from_ptr(g)

    cdef tg_poly *_get_c_poly(self) noexcept:
        return self.poly

    # Shapely-compatible properties
    @property
    def geom_type(self) -> str:
        """Returns 'Polygon' for Shapely compatibility"""
        return "Polygon"

    @property
    def bounds(self) -> tuple:
        """Returns (minx, miny, maxx, maxy) for Shapely compatibility"""
        cdef tg_rect r
        if self._cached_bounds is None:
            r = tg_poly_rect(self.poly)
            self._cached_bounds = (r.min.x, r.min.y, r.max.x, r.max.y)
        return self._cached_bounds

    @property
    def area(self) -> float:
        """Returns the area of the polygon"""
        cdef int i
        cdef double total
        if self._cached_area is None:
            total = tg_ring_area(tg_poly_exterior(self.poly))
            for i in range(tg_poly_num_holes(self.poly)):
                total -= tg_ring_area(tg_poly_hole_at(self.poly, i))
            self._cached_area = total
        return self._cached_area

    @property
    def length(self) -> float:
        """Returns the perimeter of exterior and interior rings"""
        cdef int i
        cdef double total
        if self._cached_length is None:
            total = tg_ring_perimeter(tg_poly_exterior(self.poly))
            for i in range(tg_poly_num_holes(self.poly)):
                total += tg_ring_perimeter(tg_poly_hole_at(self.poly, i))
            self._cached_length = total
        return self._cached_length

    @property
    def is_empty(self) -> bool:
        """Check if Polygon is empty"""
        cdef const tg_ring *ext = tg_poly_exterior(self.poly)
        return tg_ring_num_points(ext) == 0

    @property
    def is_valid(self) -> bool:
        """Check if the polygon is valid using GEOS.

        A polygon is valid if it satisfies geometric constraints,
        such as proper ring orientation and no self-intersections.
        """
        cdef GEOSContextHandle_t ctx = _get_geos_context()
        if ctx == NULL:
            raise RuntimeError("Failed to initialize GEOS context")

        cdef tg_geom *g_tg = tg_geom_new_polygon(self.poly)
        if not g_tg:
            raise RuntimeError("Failed to create geometry from polygon")

        cdef GEOSGeometry *g_geos = tg_geom_to_geos(ctx, g_tg)
        tg_geom_free(g_tg)
        if g_geos == NULL:
            raise RuntimeError("Failed to convert TG geometry to GEOS")

        cdef char result = GEOSisValid_r(ctx, g_geos)
        GEOSGeom_destroy_r(ctx, g_geos)

        return result == 1

    @property
    def wkt(self) -> str:
        """Returns WKT representation"""
        return self.as_geometry().to_wkt()

    @property
    def wkb(self) -> bytes:
        """Returns WKB representation"""
        return self.as_geometry().to_wkb()

    @property
    def interiors(self) -> list:
        """Returns list of holes for Shapely compatibility"""
        return [self.hole(i) for i in range(self.num_holes())]

    @property
    def __geo_interface__(self) -> dict:
        """Returns GeoJSON-like dict for Shapely compatibility"""
        if self._cached_geo_interface is not None:
            return _clone_geo_interface_payload(self._cached_geo_interface)

        if self.poly == NULL:
            return {}

        cdef int i
        cdef int nholes = tg_poly_num_holes(self.poly)
        ext_coords = _ring_points_as_tuples_from_ptr(tg_poly_exterior(self.poly))
        if nholes == 0:
            self._cached_geo_interface = {
                "type": "Polygon",
                "coordinates": [ext_coords],
            }
        else:
            hole_coords = []
            for i in range(nholes):
                hole_coords.append(_ring_points_as_tuples_from_ptr(tg_poly_hole_at(self.poly, i)))
            self._cached_geo_interface = {
                "type": "Polygon",
                "coordinates": [ext_coords] + hole_coords,
            }

        return _clone_geo_interface_payload(self._cached_geo_interface)

    def buffer(self, distance: float, quad_segs: int = 16,
               cap_style: int = 1, join_style: int = 1,
               mitre_limit: float = 5.0) -> Geometry:
        """
        Return a geometry that is this Polygon buffered by the given distance.

        Parameters:
        -----------
        distance : float
            The buffer distance in the geometry's units. Positive = outward, negative = inward
        quad_segs : int
            Number of segments per quadrant (default: 16). Higher values = smoother buffer.
        cap_style : int
            End cap style: 1=round (default), 2=flat, 3=square
        join_style : int
            Join style: 1=round (default), 2=mitre, 3=bevel
        mitre_limit : float
            Mitre ratio limit for joins (default: 5.0)

        Returns:
        --------
        Geometry
            A new Geometry representing the buffered polygon
        """
        return self.as_geometry().buffer(distance, quad_segs, cap_style, join_style, mitre_limit)

    def simplify(self, tolerance: float, preserve_topology: bool = True) -> Geometry:
        """
        Return a simplified geometry produced by the Douglas-Peucker algorithm.

        Parameters:
        -----------
        tolerance : float
            The tolerance distance. Coordinates of the simplified geometry will be no more
            than the tolerance distance from the original.
        preserve_topology : bool
            If True (default), use topology-preserving simplification.
            If False, use the standard Douglas-Peucker algorithm.

        Returns:
        --------
        Geometry
            A new Geometry representing the simplified shape
        """
        return self.as_geometry().simplify(tolerance, preserve_topology)

    def nearest_points(self, other) -> tuple:
        """
        Return a tuple of the nearest points between this polygon and another geometry.

        Returns a tuple of two Point objects: (point_from_self, point_from_other).

        Parameters:
        -----------
        other : Geometry, Point, LineString, Polygon, or other geometry
            The other geometry to find the nearest point to

        Returns:
        --------
        tuple
            A tuple of (Point, Point) representing the nearest points between the two geometries

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().nearest_points(other)
        elif hasattr(other, "as_geometry"):
            # Assume it's another geometry type with as_geometry method
            return self.as_geometry().nearest_points(other.as_geometry())
        else:
            raise ValueError(f"other must be a Geometry object, got {type(other)}")

    def shortest_line(self, other):
        """
        Return the shortest LineString connecting this polygon to another geometry.

        This is the line connecting the nearest points between two geometries.
        This method is compatible with Shapely v2's shortest_line.

        Parameters:
        -----------
        other : Geometry, Point, LineString, Polygon, or other geometry
            The other geometry to find the shortest line to

        Returns:
        --------
        Line
            A LineString (Line) connecting the two nearest points

        Raises:
        -------
        ValueError
            If other is None or not a valid geometry
        """
        if other is None:
            raise ValueError("other must be a Geometry object, not None")

        if isinstance(other, Geometry):
            return self.as_geometry().shortest_line(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().shortest_line(other.as_geometry())
        else:
            raise ValueError(f"other must be a Geometry object, got {type(other)}")

    @property
    def centroid(self):
        """
        Return the centroid of the polygon.

        The centroid is the geometric center of mass of the polygon.
        For polygons, this may lie outside the polygon if it is concave.

        Returns:
        --------
        Geometry
            A Point geometry representing the centroid
        """
        return self.as_geometry().centroid

    @property
    def convex_hull(self) -> Geometry:
        """
        Return the convex hull of the polygon.

        The convex hull is the smallest convex geometry that encloses all points
        in the polygon.

        Returns:
        --------
        Geometry
            A Polygon geometry representing the convex hull
        """
        return self.as_geometry().convex_hull

    def intersection(self, other) -> Geometry:
        """
        Return the geometric intersection of this polygon with another geometry.

        The intersection is the set of points common to both geometries.
        This method is compatible with Shapely's intersection.

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry
            The other geometry to compute the intersection with

        Returns:
        --------
        Geometry
            A Geometry representing the intersection. May be empty if geometries
            do not intersect.

        Examples:
        ---------
        >>> from togo import Polygon
        >>> poly1 = Polygon([(0, 0), (2, 0), (2, 2), (0, 2), (0, 0)])
        >>> poly2 = Polygon([(1, 1), (3, 1), (3, 3), (1, 3), (1, 1)])
        >>> result = poly1.intersection(poly2)
        >>> print(result.geom_type)
        Polygon
        """
        cdef tg_geom *empty

        if other is None:
            # Return empty geometry (Shapely-compatible)
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().intersection(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().intersection(other.as_geometry())

        # Return empty for unrecognized types (Shapely-compatible)
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    def union(self, other) -> Geometry:
        cdef tg_geom *empty

        if other is None:
            empty = tg_geom_new_geometrycollection_empty()
            return _geometry_from_ptr(empty)

        if isinstance(other, Geometry):
            return self.as_geometry().union(other)
        elif hasattr(other, "as_geometry"):
            return self.as_geometry().union(other.as_geometry())

        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    def intersects(self, other) -> bool:
        """Check if this polygon intersects another geometry (Shapely-compatible).

        Parameters:
        -----------
        other : Geometry, Point, Line, Ring, Poly, or other geometry type
            The other geometry to check intersection with

        Returns:
        --------
        bool
            True if the geometries intersect, False otherwise
        """
        cdef Geometry other_g = _coerce_geometry_or_raise(other, "other")
        return self.as_geometry().intersects(other_g)

    @property
    def boundary(self):
        """Return the polygon boundary as LineString or MultiLineString (Shapely-compatible).

        Returns:
        --------
        Line or MultiLineString
            Exterior ring as LineString, or exterior + holes as MultiLineString
        """
        ext = self.exterior
        holes = self.interiors
        pts = ext.points(as_tuples=True)
        if len(holes) == 0:
            return Line(pts)
        lines = [pts]
        for hole in holes:
            lines.append(hole.points(as_tuples=True))
        return MultiLineString(lines)


cdef class Segment:
    cdef public tg_segment seg

    def __init__(self, a, b):
        if isinstance(a, Point):
            self.seg.a.x = a.x
            self.seg.a.y = a.y
        else:
            ax, ay = _coerce_xy(a, "a")
            self.seg.a.x = ax
            self.seg.a.y = ay
        if isinstance(b, Point):
            self.seg.b.x = b.x
            self.seg.b.y = b.y
        else:
            bx, by = _coerce_xy(b, "b")
            self.seg.b.x = bx
            self.seg.b.y = by

    def __str__(self):
        return (
            f"Segment(a=({self.seg.a.x}, {self.seg.a.y}), "
            f"b=({self.seg.b.x}, {self.seg.b.y}))"
        )

    def __repr__(self):
        return self.__str__()

    def rect(self) -> tuple:
        cdef tg_rect r = tg_segment_rect(self.seg)
        return ((r.min.x, r.min.y), (r.max.x, r.max.y))

    def intersects(self, other) -> bool:
        if isinstance(other, Segment):
            return tg_segment_intersects_segment(self.seg, other.seg)
        raise TypeError("Expected Segment")

    @property
    def a(self) -> Point:
        return Point(self.seg.a.x, self.seg.a.y)

    @property
    def b(self) -> Point:
        return Point(self.seg.b.x, self.seg.b.y)


import enum
from typing import Optional, Union, Sequence


class TGIndex(enum.IntEnum):
    """
    Used for setting the polygon indexing default mode.
    DEFAULT: Use the library default indexing strategy. Currently NATURAL.
    NONE: No indexing.
    NATURAL: see
        https://github.com/tidwall/tg/blob/main/docs/POLYGON_INDEXING.md#natural
    YSTRIPES: see
        https://github.com/tidwall/tg/blob/main/docs/POLYGON_INDEXING.md#ystripes
    """

    DEFAULT = TG_DEFAULT
    NONE = TG_NONE
    NATURAL = TG_NATURAL
    YSTRIPES = TG_YSTRIPES


def set_polygon_indexing_mode(ix: TGIndex) -> None:
    """
    Set the polygon indexing mode. Accepts values from TGIndex enum.
    Internally it changes the global tg_index.
    """
    if not isinstance(ix, TGIndex):
        raise TypeError("set_index expects a togo.TGIndex enum value")
    tg_env_set_index(ix)


# Shapely-compatible aliases
LineString = Line


class LinearRing(Line):
    """Shapely-compatible LinearRing that remains LineString-compatible."""

    def __init__(self, points):
        if not isinstance(points, list):
            points = list(points)
        if points and points[0] != points[-1]:
            points.append(points[0])
        super().__init__(points)

    @property
    def geom_type(self) -> str:
        return "LinearRing"

    @property
    def __geo_interface__(self) -> dict:
        return {"type": "LinearRing", "coordinates": self.points(as_tuples=True)}

    def __reduce__(self):
        return (LinearRing, (self.points(as_tuples=True),))


class Polygon(Poly):
    """Shapely-compatible Polygon class that extends Poly.

    Create a Polygon geometry from an exterior ring (list of coordinates or Ring object)
    and optional holes (list of lists of coordinates or Ring objects).
    """

    def __init__(
        self,
        exterior: Union[Ring, Sequence[Tuple[float, float]]],
        holes: Optional[Sequence[Union[Ring, Sequence[Tuple[float, float]]]]] = None
    ) -> None:
        """Initialize Polygon from exterior ring and optional holes.

        Parameters:
        -----------
        exterior : Ring or list of coordinates
            The exterior ring. If a list, will be converted to Ring.
        holes : list of Ring or list of coordinate lists, optional
            List of hole rings. Each hole will be converted to Ring if needed.
        """
        # Convert exterior to Ring if needed
        if not isinstance(exterior, Ring):
            exterior = Ring(exterior)

        # Convert holes to Ring objects if needed
        if holes:
            holes = [Ring(h) if not isinstance(h, Ring) else h for h in holes]

        # Call parent Poly.__init__
        super().__init__(exterior, holes)

    @classmethod
    def from_bounds(cls, minx, miny, maxx, maxy):
        """Create a Polygon from bounding box coordinates (Shapely-compatible).

        Parameters:
        -----------
        minx, miny, maxx, maxy : float
            The bounding box coordinates

        Returns:
        --------
        Polygon
            A rectangular Polygon
        """
        coords = [
            (minx, miny), (maxx, miny), (maxx, maxy), (minx, maxy), (minx, miny)
        ]
        return cls(coords)

    @property
    def exterior(self) -> LinearRing:
        """Return the exterior as a LinearRing (also a LineString)."""
        return self._get_cached_exterior(LinearRing)


class MultiPolygon(Geometry):
    """Shapely-compatible MultiPolygon class (supports isinstance checks).

    Create a MultiPolygon from a list of Poly/Polygon objects or coordinate sequences.
    """

    def __new__(cls, polys=None):
        return Geometry.__new__(cls)

    def __init__(self, polys=None):
        if polys is None:
            tmp = Geometry.from_multipolygon([])
        else:
            if not isinstance(polys, list):
                polys = list(polys)
            if all(isinstance(p, Poly) for p in polys):
                tmp = Geometry.from_multipolygon(polys)
                self._init_from_geometry(tmp)
                return
            # Convert Polygon objects / coordinate sequences to Poly for from_multipolygon
            converted = []
            for p in polys:
                if isinstance(p, Poly):
                    converted.append(p)
                else:
                    # Accept either (shell, holes) or a shell coordinate sequence
                    if len(p) > 0 and isinstance(p[0], (tuple, list)) and len(p[0]) == 2:
                        converted.append(Polygon(p))
                    else:
                        converted.append(Polygon(p[0], p[1] if len(p) > 1 else None))
            tmp = Geometry.from_multipolygon(converted)
        self._init_from_geometry(tmp)

    def __repr__(self):
        return f"MultiPolygon({self.to_wkt()})"


class MultiLineString(Geometry):
    """Shapely-compatible MultiLineString class (supports isinstance checks).

    Create a MultiLineString from a list of Line/LineString objects or coordinate sequences.
    """

    def __new__(cls, lines=None):
        return Geometry.__new__(cls)

    def __init__(self, lines=None):
        if lines is None:
            tmp = Geometry.from_multilinestring([])
        else:
            tmp = Geometry.from_multilinestring(lines)
        self._init_from_geometry(tmp)

    def __repr__(self):
        return f"MultiLineString({self.to_wkt()})"


class MultiPoint(Geometry):
    """Shapely-compatible MultiPoint class (supports isinstance checks)."""

    def __new__(cls, points=None):
        return Geometry.__new__(cls)

    def __init__(self, points=None):
        if points is None:
            points = []
        tmp = Geometry.from_multipoint(points)
        self._init_from_geometry(tmp)

    def __repr__(self):
        return f"MultiPoint({self.to_wkt()})"


class GeometryCollection(Geometry):
    """Shapely-compatible GeometryCollection class (supports isinstance checks)."""

    def __new__(cls, geoms=None):
        return Geometry.__new__(cls)

    def __init__(self, geoms=None):
        if geoms is None:
            geoms = []
        tmp = Geometry.from_geometrycollection(geoms)
        self._init_from_geometry(tmp)

    def __repr__(self):
        return f"GeometryCollection({self.to_wkt()})"


# Keep isinstance(BaseGeometry, ...) compatibility across all concrete public classes.
BaseGeometry = (
    Geometry,
    Point,
    Line,
    Polygon,
    MultiPoint,
    MultiLineString,
    MultiPolygon,
    GeometryCollection,
)


def unary_union(geoms) -> Geometry:
    """Return the unary union of a sequence of geometries using GEOS (Shapely-compatible).

    Parameters:
    -----------
    geoms : sequence of Geometry, Point, Line, Ring, Poly, Polygon, or other geometry types
        The geometries to union together

    Returns:
    --------
    Geometry
        The union of all input geometries

    Raises:
    -------
    ValueError
        If geoms is empty
    RuntimeError
        If the union operation fails
    """
    if not isinstance(geoms, list):
        geoms = list(geoms)
    return Geometry.unary_union(geoms)


def shape(obj):
    """Create a Geometry from a GeoJSON-like mapping or JSON text.

    Accepts all standard GeoJSON types plus ``LinearRing``, which is
    normalized to a Ring-based Polygon geometry so that round-trips
    through ``__geo_interface__`` (e.g. from ``Ring`` or ``Polygon.exterior``)
    never raise a parse error.
    """
    if obj is None:
        raise TypeError("shape() argument cannot be None")

    if hasattr(obj, "__geo_interface__"):
        obj = obj.__geo_interface__

    if isinstance(obj, (bytes, bytearray)):
        obj = obj.decode("utf-8")

    if isinstance(obj, str):
        return _shape_materialize_concrete(from_geojson(obj))

    if isinstance(obj, dict):
        # TG's GeoJSON parser does not recognise "LinearRing".  Normalise it
        # to a Ring so that payloads produced by Ring.__geo_interface__ (or
        # Shapely LinearRing objects) can be round-tripped through shape()
        # without error.  This is the direct cause of loky worker failures
        # when polygon boundary/exterior objects cross process boundaries.
        geom_type = obj.get("type", "")
        if geom_type == "LinearRing":
            coords = obj.get("coordinates")
            if not coords:
                coords = []
            return Ring(coords).as_geometry()
        return _shape_materialize_concrete(from_geojson(_json.dumps(obj)))

    raise TypeError("shape() requires a GeoJSON mapping/string or __geo_interface__ object")


def box(minx, miny, maxx, maxy, ccw=True) -> Polygon:
    """Create a rectangular polygon from bounds (Shapely-compatible)."""
    if ccw:
        coords = [
            (minx, miny), (maxx, miny), (maxx, maxy), (minx, maxy), (minx, miny)
        ]
    else:
        coords = [
            (minx, miny), (minx, maxy), (maxx, maxy), (maxx, miny), (minx, miny)
        ]
    return Polygon(coords)


# Shapely-compatible module-level functions
def from_wkt(wkt_string: str) -> Geometry:
    """Create a Geometry from a WKT string (Shapely-compatible)"""
    return _materialize_concrete_geometry(Geometry(wkt_string, fmt="wkt"))


def from_geojson(geojson_string: str) -> Geometry:
    """Create a Geometry from a GeoJSON string (Shapely-compatible)"""
    return _materialize_concrete_geometry(Geometry(geojson_string, fmt="geojson"))


def from_wkb(wkb_bytes: bytes) -> Geometry:
    """Create a Geometry from WKB bytes (Shapely-compatible)"""
    cdef tg_geom *g
    cdef size_t wkb_len = len(wkb_bytes)
    cdef const unsigned char *wkb_ptr
    cdef const unsigned char[::1] wkb_view = wkb_bytes
    cdef const char *err

    if wkb_len == 0:
        raise ValueError("ParseError: empty WKB")

    wkb_ptr = &wkb_view[0]
    g = tg_parse_wkb(wkb_ptr, wkb_len)

    if g == NULL:
        raise ValueError("ParseError: invalid binary")

    err = tg_geom_error(g)
    if err != NULL:
        tg_geom_free(g)
        raise ValueError(err.decode("utf-8"))

    return _geometry_from_ptr_concrete(g)


def to_wkt(geom) -> str:
    """Convert a geometry to WKT (Shapely-compatible)"""
    if hasattr(geom, "as_geometry"):
        return geom.as_geometry().to_wkt()
    elif isinstance(geom, Geometry):
        return geom.to_wkt()
    else:
        raise TypeError("Object must be a togo geometry")


def to_geojson(geom) -> str:
    """Convert a geometry to GeoJSON (Shapely-compatible)"""
    if hasattr(geom, "as_geometry"):
        return geom.as_geometry().to_geojson()
    elif isinstance(geom, Geometry):
        return geom.to_geojson()
    else:
        raise TypeError("Object must be a togo geometry")


def to_wkb(geom) -> bytes:
    """Convert a geometry to WKB (Shapely-compatible)"""
    if hasattr(geom, "as_geometry"):
        return geom.as_geometry().to_wkb()
    elif isinstance(geom, Geometry):
        return geom.to_wkb()
    else:
        raise TypeError("Object must be a togo geometry")


def transform(func, geometry) -> Geometry:
    """
    Apply a transformation function to all coordinates in a geometry.

    Similar to shapely.ops.transform, applies a callable to every coordinate
    in the geometry, recursively handling multi-geometries and geometry collections.

    Parameters:
    -----------
    func : callable
        A function that takes (x, y) and returns a tuple (x', y').
        Must return a tuple of two numbers.
    geometry : Geometry, Point, Line, Ring, Poly, or other geometry type
        The geometry to transform. If it has an as_geometry() method,
        that will be called to get the base Geometry.

    Returns:
    --------
    Geometry
        A new transformed Geometry

    Raises:
    -------
    TypeError
        If func doesn't return a valid (x, y) tuple or if geometry is invalid.

    Examples:
    ---------
    >>> def translate(x, y):
    ...     return x + 1, y + 2
    >>> point = Point(0, 0)
    >>> transformed = transform(translate, point)
    """
    # Convert to Geometry if needed
    if hasattr(geometry, "as_geometry"):
        geom = geometry.as_geometry()
    elif isinstance(geometry, Geometry):
        geom = geometry
    else:
        raise TypeError("geometry must be a togo geometry type")

    return _transform_recursive(func, geom)


def force_2d(geometry) -> Geometry:
    """Return a 2D copy of a geometry, dropping any Z/M coordinates.

    Optimized implementation that avoids Python callbacks entirely.
    """
    cdef Geometry geom = _coerce_geometry_or_raise(geometry, "geometry")
    geom._ensure_initialized("this")

    cdef int geom_type = tg_geom_typeof(geom.geom)

    # If already 2D, return a clone directly for simple geometries
    if geom_type <= 3 and tg_geom_has_z(geom.geom) == 0 and tg_geom_has_m(geom.geom) == 0:
        return _geometry_from_ptr(tg_geom_clone(geom.geom))

    # Fast path for Point - avoid Python callback entirely
    if geom_type == 1:
        return _force_2d_point(geom)
    # Fast path for LineString - avoid Python callback entirely
    elif geom_type == 2:
        return _force_2d_linestring(geom)
    # Fast path for Polygon - avoid Python callback entirely
    elif geom_type == 3:
        return _force_2d_polygon(geom)
    # Fast path for MultiPoint
    elif geom_type == 4:
        return _force_2d_multipoint(geom)
    # Fast path for MultiLineString
    elif geom_type == 5:
        return _force_2d_multilinestring(geom)
    # Fast path for MultiPolygon
    elif geom_type == 6:
        return _force_2d_multipolygon(geom)
    # GeometryCollection - recurse
    elif geom_type == 7:
        return _force_2d_collection(geom)
    else:
        raise ValueError(f"Unknown geometry type: {geom_type}")


cdef Geometry _force_2d_point(Geometry geom):
    """Fast point force_2d - no Python callbacks"""
    cdef tg_point pt = tg_geom_point(geom.geom)
    return _geometry_from_ptr(tg_geom_new_point(pt))


cdef Geometry _force_2d_linestring(Geometry geom):
    """Fast linestring force_2d - no Python callbacks"""
    cdef const tg_line *line = tg_geom_line(geom.geom)
    cdef int n = tg_line_num_points(line)
    cdef const tg_point *pts = tg_line_points(line)
    cdef list coords = []
    cdef int i

    for i in range(n):
        coords.append((pts[i].x, pts[i].y))

    cdef Line tmp_line = Line(coords)
    return _geometry_from_ptr(tg_geom_new_linestring(tmp_line._get_c_line()))


cdef Geometry _force_2d_polygon(Geometry geom):
    """Fast polygon force_2d - no Python callbacks"""
    cdef const tg_poly *poly = tg_geom_poly(geom.geom)
    cdef const tg_ring *ext_ring = tg_poly_exterior(poly)
    cdef int n = tg_ring_num_points(ext_ring)
    cdef const tg_point *pts = tg_ring_points(ext_ring)
    cdef list ext_coords = []
    cdef int i, j, k, nholes, hole_npts
    cdef const tg_ring *hole
    cdef const tg_point *hole_pts
    cdef list holes = []

    # Extract exterior ring coordinates
    for i in range(n):
        ext_coords.append((pts[i].x, pts[i].y))

    # Extract holes
    nholes = tg_poly_num_holes(poly)
    for j in range(nholes):
        hole = tg_poly_hole_at(poly, j)
        hole_npts = tg_ring_num_points(hole)
        hole_pts = tg_ring_points(hole)
        hole_coords = []
        for k in range(hole_npts):
            hole_coords.append((hole_pts[k].x, hole_pts[k].y))
        holes.append(Ring(hole_coords))

    cdef Ring ext = Ring(ext_coords)
    cdef Poly tmp_poly = Poly(ext, holes if holes else None)
    return _geometry_from_ptr(tg_geom_new_polygon(tmp_poly._get_c_poly()))


cdef Geometry _force_2d_multipoint(Geometry geom):
    """Fast multipoint force_2d - no Python callbacks"""
    cdef int n = tg_geom_num_points(geom.geom)
    cdef list coords = []
    cdef int i
    cdef tg_point pt

    for i in range(n):
        pt = tg_geom_point_at(geom.geom, i)
        coords.append((pt.x, pt.y))

    return Geometry.from_multipoint(coords)


cdef Geometry _force_2d_multilinestring(Geometry geom):
    """Fast multilinestring force_2d - no Python callbacks"""
    cdef int n = tg_geom_num_lines(geom.geom)
    cdef list lines = []
    cdef const tg_line *line
    cdef int line_npts, i, j
    cdef const tg_point *pts
    cdef list coords

    for i in range(n):
        line = tg_geom_line_at(geom.geom, i)
        line_npts = tg_line_num_points(line)
        pts = tg_line_points(line)
        coords = []
        for j in range(line_npts):
            coords.append((pts[j].x, pts[j].y))
        lines.append(coords)

    return Geometry.from_multilinestring(lines)


cdef Geometry _force_2d_multipolygon(Geometry geom):
    """Fast multipolygon force_2d - no Python callbacks"""
    cdef int n = tg_geom_num_polys(geom.geom)
    cdef list polys = []
    cdef const tg_poly *poly
    cdef const tg_ring *ext_ring
    cdef const tg_ring *hole
    cdef int i, j, k, nholes, npts, hole_npts
    cdef const tg_point *pts
    cdef const tg_point *hole_pts
    cdef list ext_coords, hole_coords, holes
    cdef Ring ext
    cdef Poly tmp_poly

    for i in range(n):
        poly = tg_geom_poly_at(geom.geom, i)
        ext_ring = tg_poly_exterior(poly)
        npts = tg_ring_num_points(ext_ring)
        pts = tg_ring_points(ext_ring)
        ext_coords = []
        for j in range(npts):
            ext_coords.append((pts[j].x, pts[j].y))

        nholes = tg_poly_num_holes(poly)
        holes = []
        for j in range(nholes):
            hole = tg_poly_hole_at(poly, j)
            hole_npts = tg_ring_num_points(hole)
            hole_pts = tg_ring_points(hole)
            hole_coords = []
            for k in range(hole_npts):
                hole_coords.append((hole_pts[k].x, hole_pts[k].y))
            holes.append(Ring(hole_coords))

        ext = Ring(ext_coords)
        tmp_poly = Poly(ext, holes if holes else None)
        polys.append(tmp_poly)

    return Geometry.from_multipolygon(polys)


cdef Geometry _force_2d_collection(Geometry geom):
    """Fast geometry collection force_2d - recurse with optimized path"""
    cdef int n = tg_geom_num_geometries(geom.geom)
    cdef list children = []
    cdef const tg_geom *child_geom
    cdef tg_geom *child_clone
    cdef Geometry child_geom_obj
    cdef int i

    for i in range(n):
        child_geom = tg_geom_geometry_at(geom.geom, i)
        child_clone = tg_geom_clone(child_geom)
        if child_clone == NULL:
            raise MemoryError("Failed to clone geometry in force_2d")
        child_geom_obj = _geometry_from_ptr(child_clone)
        children.append(force_2d(child_geom_obj))

    return Geometry.from_geometrycollection(children)


cdef tuple _validate_transform_result(object result):
    """
    Validate and convert the result from a transform function.

    Args:
        result: The return value from the transform function

    Returns:
        A tuple of (x, y) as floats

    Raises:
        TypeError: If the result is not a valid tuple of two numbers
    """
    if result is None or not isinstance(result, (tuple, list)) or len(result) != 2:
        raise TypeError("Transform function must return a tuple of (x, y)")
    try:
        x_new = float(result[0])
        y_new = float(result[1])
    except (TypeError, ValueError):
        raise TypeError("Transform function must return a tuple of two numbers")
    if not isfinite(x_new) or not isfinite(y_new):
        raise ValueError("Transform function coordinates must be finite")
    return (x_new, y_new)


cdef Geometry _transform_recursive(object func, Geometry geom):
    """Internal recursive function to transform a geometry"""
    cdef int geom_type = tg_geom_typeof(geom.geom)
    cdef int i, n, j, nholes, line_num_pts
    cdef tg_point transformed_pt
    cdef list transformed_coords
    cdef list transformed_lines
    cdef list transformed_polys
    cdef list transformed_geoms
    cdef const tg_line *line
    cdef const tg_poly *poly
    cdef const tg_geom *child_geom
    cdef tg_point pt
    cdef const tg_point *pts
    cdef const tg_point *line_pts
    cdef Poly transformed_poly

    # Point (type 1)
    if geom_type == 1:
        pt = tg_geom_point(geom.geom)
        result = func(pt.x, pt.y)
        x_new, y_new = _validate_transform_result(result)
        transformed_pt.x = x_new
        transformed_pt.y = y_new
        return _geometry_from_ptr(tg_geom_new_point(transformed_pt))

    # LineString (type 2)
    elif geom_type == 2:
        line = tg_geom_line(geom.geom)
        n = tg_line_num_points(line)
        pts = tg_line_points(line)
        transformed_coords = []
        for i in range(n):
            result = func(pts[i].x, pts[i].y)
            x_new, y_new = _validate_transform_result(result)
            transformed_coords.append((x_new, y_new))
        # Keep an explicit reference so the Line (and its C pointer) stays alive
        # until tg_geom_new_linestring has consumed the data.
        tmp_transformed_line = Line(transformed_coords)
        return _geometry_from_ptr(tg_geom_new_linestring(tmp_transformed_line._get_c_line()))

    # Polygon (type 3)
    elif geom_type == 3:
        poly = tg_geom_poly(geom.geom)
        # Transform exterior ring
        ext_ring = Ring.from_ptr(<tg_ring *>tg_poly_exterior(poly))
        transformed_ext_coords = _transform_ring_coords(func, ext_ring)
        transformed_ext = Ring(transformed_ext_coords)

        # Transform holes
        n = tg_poly_num_holes(poly)
        transformed_holes = []
        for i in range(n):
            hole_ring = Ring.from_ptr(<tg_ring *>tg_poly_hole_at(poly, i))
            transformed_hole_coords = _transform_ring_coords(func, hole_ring)
            transformed_holes.append(Ring(transformed_hole_coords))

        transformed_poly = Poly(transformed_ext, transformed_holes if transformed_holes else None)
        return _geometry_from_ptr(tg_geom_new_polygon((<Poly>transformed_poly)._get_c_poly()))

    # MultiPoint (type 4)
    elif geom_type == 4:
        n = tg_geom_num_points(geom.geom)
        transformed_coords = []
        for i in range(n):
            pt = tg_geom_point_at(geom.geom, i)
            result = func(pt.x, pt.y)
            x_new, y_new = _validate_transform_result(result)
            transformed_coords.append((x_new, y_new))
        return Geometry.from_multipoint(transformed_coords)

    # MultiLineString (type 5)
    elif geom_type == 5:
        n = tg_geom_num_lines(geom.geom)
        transformed_lines = []
        for i in range(n):
            line = tg_geom_line_at(geom.geom, i)
            line_num_pts = tg_line_num_points(line)
            line_pts = tg_line_points(line)
            transformed_coords = []
            for j in range(line_num_pts):
                result = func(line_pts[j].x, line_pts[j].y)
                x_new, y_new = _validate_transform_result(result)
                transformed_coords.append((x_new, y_new))
            transformed_lines.append(transformed_coords)
        return Geometry.from_multilinestring(transformed_lines)

    # MultiPolygon (type 6)
    elif geom_type == 6:
        n = tg_geom_num_polys(geom.geom)
        transformed_polys = []
        for i in range(n):
            poly = tg_geom_poly_at(geom.geom, i)
            # Transform exterior ring
            ext_ring = Ring.from_ptr(<tg_ring *>tg_poly_exterior(poly))
            transformed_ext_coords = _transform_ring_coords(func, ext_ring)
            transformed_ext = Ring(transformed_ext_coords)

            # Transform holes
            nholes = tg_poly_num_holes(poly)
            transformed_holes = []
            for j in range(nholes):
                hole_ring = Ring.from_ptr(<tg_ring *>tg_poly_hole_at(poly, j))
                transformed_hole_coords = _transform_ring_coords(func, hole_ring)
                transformed_holes.append(Ring(transformed_hole_coords))

            transformed_polys.append(
                Poly(transformed_ext, transformed_holes if transformed_holes else None)
            )
        return Geometry.from_multipolygon(transformed_polys)

    # GeometryCollection (type 7)
    elif geom_type == 7:
        n = tg_geom_num_geometries(geom.geom)
        transformed_geoms = []
        for i in range(n):
            child_geom = tg_geom_geometry_at(geom.geom, i)
            child_geom_obj = _geometry_from_ptr(tg_geom_clone(child_geom))
            transformed_child = _transform_recursive(func, child_geom_obj)
            transformed_geoms.append(transformed_child)
        return Geometry.from_geometrycollection(transformed_geoms)

    else:
        raise ValueError(f"Unknown geometry type: {geom_type}")


cdef list _transform_ring_coords(object func, Ring ring):
    """Helper function to transform all coordinates in a ring"""
    cdef int n = tg_ring_num_points(ring.ring)
    cdef const tg_point *pts = tg_ring_points(ring.ring)
    cdef list transformed_coords = []
    cdef int i

    for i in range(n):
        result = func(pts[i].x, pts[i].y)
        x_new, y_new = _validate_transform_result(result)
        transformed_coords.append((x_new, y_new))

    return transformed_coords


def nearest_points(geom1, geom2) -> tuple:
    """
    Return a tuple of the nearest points between two geometries.

    This is a module-level function compatible with Shapely's nearest_points.
    Returns a tuple of two Point objects: (point_from_geom1, point_from_geom2).

    Parameters:
    -----------
    geom1 : Geometry, Point, Line, Ring, Poly, or other geometry type
        The first geometry
    geom2 : Geometry, Point, Line, Ring, Poly, or other geometry type
        The second geometry

    Returns:
    --------
    tuple
        A tuple of (Point, Point) representing the nearest points between the two geometries

    Raises:
    -------
    TypeError
        If either geometry is None or invalid

    Examples:
    ---------
    >>> from togo import nearest_points, Point, LineString
    >>> p = Point(0, 0)
    >>> line = LineString([(10, 0), (10, 10)])
    >>> pt1, pt2 = nearest_points(p, line)
    >>> print(f"Distance: {((pt2.x - pt1.x)**2 + (pt2.y - pt1.y)**2)**0.5:.1f}")
    10.0
    """
    g1 = _coerce_geometry_or_raise(geom1, "geom1")
    g2 = _coerce_geometry_or_raise(geom2, "geom2")

    # Use the Geometry.nearest_points method
    return g1.nearest_points(g2)


def shortest_line(geom1, geom2):
    """
    Return the shortest LineString connecting two geometries.

    This is a module-level function compatible with Shapely v2's shortest_line.
    Returns a LineString connecting the nearest points between the two geometries.

    Parameters:
    -----------
    geom1 : Geometry, Point, Line, Ring, Poly, or other geometry type
        The first geometry
    geom2 : Geometry, Point, Line, Ring, Poly, or other geometry type
        The second geometry

    Returns:
    --------
    Line
        A LineString (Line) connecting the two nearest points

    Raises:
    -------
    ValueError
        If either geometry is None or invalid

    Examples:
    ---------
    >>> from togo import shortest_line, Point, LineString
    >>> p = Point(0, 0)
    >>> line = LineString([(10, 0), (10, 10)])
    >>> connecting = shortest_line(p, line)
    >>> print(connecting.length)
    10.0
    """
    g1 = _coerce_geometry_or_raise(geom1, "geom1")
    g2 = _coerce_geometry_or_raise(geom2, "geom2")

    # Use the Geometry.shortest_line method
    return g1.shortest_line(g2)


def intersection(geom1, geom2) -> Geometry:
    """
    Return the geometric intersection of two geometries.

    This is a module-level function compatible with Shapely's intersection.
    Returns the set of points common to both geometries.

    Parameters:
    -----------
    geom1 : Geometry, Point, Line, Ring, Poly, or other geometry type
        The first geometry
    geom2 : Geometry, Point, Line, Ring, Poly, or other geometry type
        The second geometry

    Returns:
    --------
    Geometry
        A Geometry representing the intersection. The result type depends
        on the input geometries and their spatial relationship:
        - Point-Point: Point (if they overlap) or empty
        - Line-Line: Point, LineString, or MultiLineString
        - Polygon-Polygon: Point, LineString, Polygon, or MultiPolygon
        - Empty if geometries do not intersect

    Raises:
    -------
    RuntimeError
        If the intersection calculation fails

    Examples:
    ---------
    >>> from togo import intersection, Polygon
    >>> poly1 = Polygon([(0, 0), (2, 0), (2, 2), (0, 2), (0, 0)])
    >>> poly2 = Polygon([(1, 1), (3, 1), (3, 3), (1, 3), (1, 1)])
    >>> result = intersection(poly1, poly2)
    >>> print(result.geom_type)
    Polygon
    >>> print(f"{result.area:.1f}")
    1.0
    """
    cdef tg_geom *empty

    # Convert to Geometry if needed, return empty for None/invalid (Shapely-compatible)
    try:
        g1 = _coerce_geometry_or_raise(geom1, "geom1")
    except TypeError:
        # Return empty for invalid type (Shapely-compatible)
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)
    try:
        g2 = _coerce_geometry_or_raise(geom2, "geom2")
    except TypeError:
        # Return empty for invalid type (Shapely-compatible)
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    # Use the Geometry.intersection method
    return g1.intersection(g2)


def union(geom1, geom2) -> Geometry:
    """Return the geometric union of two geometries."""
    cdef tg_geom *empty

    try:
        g1 = _coerce_geometry_or_raise(geom1, "geom1")
    except TypeError:
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)
    try:
        g2 = _coerce_geometry_or_raise(geom2, "geom2")
    except TypeError:
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    return g1.union(g2)


def difference(geom1, geom2) -> Geometry:
    """Return the geometric difference of two geometries."""
    cdef tg_geom *empty

    try:
        g1 = _coerce_geometry_or_raise(geom1, "geom1")
    except TypeError:
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)
    try:
        g2 = _coerce_geometry_or_raise(geom2, "geom2")
    except TypeError:
        empty = tg_geom_new_geometrycollection_empty()
        return _geometry_from_ptr(empty)

    return g1.difference(g2)


def convex_hull(geom):
    """
    Return the convex hull of a geometry.

    This is a module-level function compatible with Shapely's convex_hull.
    The convex hull is the smallest convex geometry that encloses all points
    in the input geometry.

    Parameters:
    -----------
    geom : Geometry, Point, Line, Ring, Poly, or other geometry type
        The geometry to compute the convex hull for

    Returns:
    --------
    Geometry
        A Polygon (or Point/LineString for degenerate cases) representing
        the convex hull

    Raises:
    -------
    TypeError
        If the geometry is None or invalid

    Examples:
    ---------
    >>> from togo import convex_hull, MultiPoint
    >>> points = MultiPoint([(0, 0), (1, 1), (0, 2), (2, 2), (3, 1), (1, 0)])
    >>> hull = convex_hull(points)
    >>> print(hull.geom_type)
    Polygon
    """
    g = _coerce_geometry_or_raise(geom, "geom")

    # Use the Geometry.convex_hull property
    return g.convex_hull


__all__ = [
    "Geometry", "BaseGeometry", "Point", "Rect", "Ring", "Line", "Poly", "Segment",
    "LineString", "LinearRing", "Polygon",
    "MultiPoint", "MultiLineString", "MultiPolygon", "GeometryCollection",
    "from_wkt", "from_geojson", "from_wkb",
    "to_wkt", "to_geojson", "to_wkb",
    "unary_union", "shape", "box", "nearest_points", "shortest_line", "convex_hull",
    "intersection", "union", "difference", "transform", "force_2d",
    "set_polygon_indexing_mode", "TGIndex"
]
