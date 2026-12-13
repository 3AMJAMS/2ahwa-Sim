class_name Shapes
extends RefCounted
## Polygon helpers for code-drawn 2D UI (the coach spotlight, the pointing
## hand, Sayed's portrait, the dawn receipt's stamp, the shop).


## Points round an ellipse centred on `c`, turned by `rot`.
static func ellipse(c: Vector2, r: Vector2, rot: float, n: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y).rotated(rot))
	return pts


## A rounded rectangle's outline.
static func rrect(r: Rect2, radius: float) -> PackedVector2Array:
	var rad := minf(radius, minf(r.size.x, r.size.y) * 0.49)
	var pts := PackedVector2Array()
	var corners := [[r.end - Vector2(rad, rad), 0.0], [Vector2(r.position.x + rad, r.end.y - rad), PI * 0.5],
		[r.position + Vector2(rad, rad), PI], [Vector2(r.end.x - rad, r.position.y + rad), PI * 1.5]]
	for corner in corners:
		for k in 5:
			var a: float = corner[1] + PI * 0.5 * k / 4.0
			pts.append(corner[0] + Vector2(cos(a), sin(a)) * rad)
	return pts
