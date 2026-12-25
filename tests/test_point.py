import math

import pytest
from togo import Geometry, Line, Point, Polygon, Ring, Segment


def test_point_basic():
    p = Point(3.5, -7.2)
    assert p.x == 3.5
    assert p.y == -7.2
    assert p.as_tuple() == (3.5, -7.2)


def test_point_zero():
    p = Point(0, 0)
    assert p.x == 0
    assert p.y == 0
    assert p.as_tuple() == (0, 0)


def test_point_negative():
    p = Point(-1.1, 2.2)
    assert p.x == -1.1
    assert p.y == 2.2
    assert p.as_tuple() == (-1.1, 2.2)


def test_point_as_geometry():
    p = Point(3.5, -7.2)
    g = p.as_geometry()
    assert isinstance(g, Geometry)
    assert g.type_string() == "Point"
    assert g.bounds == (3.5, -7.2, 3.5, -7.2)


@pytest.mark.parametrize("bad", [math.nan, math.inf, -math.inf])
def test_non_finite_point_coordinates_raise(bad):
    with pytest.raises(ValueError, match="finite"):
        Point(bad, 0)
    with pytest.raises(ValueError, match="finite"):
        Point(0, bad)


@pytest.mark.parametrize(
    ("factory", "value"),
    [
        (Line, [(math.nan, 0), (1, 1)]),
        (Ring, [(0, 0), (1, 1), (math.inf, 0)]),
        (Polygon, [(0, 0), (1, 0), (1, math.inf), (0, 0)]),
        (Segment, ((0, 0), (math.nan, 1))),
    ],
)
def test_non_finite_shape_coordinates_raise(factory, value):
    with pytest.raises(ValueError, match="finite"):
        if factory is Segment:
            factory(value[0], value[1])
        else:
            factory(value)
