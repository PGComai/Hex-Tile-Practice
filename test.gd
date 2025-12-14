extends Node2D


const RAD: float = 50.0


var circles: PackedVector2Array = []


func pointy_hex_to_pixel(hex):
	# hex to cartesian
	var x = ((sqrt(3.0) * hex.x)  +  sqrt(3.0)/2.0 * hex.y)
	var y = (                         3.0/2.0 * hex.y)
	# scale cartesian coordinates
	x = x * RAD
	y = y * RAD
	return Vector2(x, y)


func pixel_to_pointy_hex(point: Vector2):
	# invert the scaling
	var x = point.x / RAD
	var y = point.y / RAD
	# cartesian to hex
	var q = ((sqrt(3.0)/3.0 * x)  -  (1.0/3.0 * y))
	var r = ((2.0/3.0) * y)
	return axial_round(Vector2(q, r))


func axial_round(hex):
	return cube_to_axial(cube_round(axial_to_cube(hex)))


func cube_round(frac: Vector3):
	var q: int = roundi(frac.x)
	var r: int = roundi(frac.y)
	var s: int = roundi(frac.z)

	var q_diff: float = absf(q - frac.x)
	var r_diff: float = absf(r - frac.y)
	var s_diff: float = absf(s - frac.z)

	if q_diff > r_diff and q_diff > s_diff:
		q = -r-s
	elif r_diff > s_diff:
		r = -q-s
	else:
		s = -q-r

	return Vector3i(q, r, s)


func cube_to_axial(cube):
	var q = cube.x
	var r = cube.y
	return Vector2(q, r)


func axial_to_cube(hex):
	var q = hex.x
	var r = hex.y
	var s = -q-r
	return Vector3(q, r, s)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed:
			circles.append(pixel_to_pointy_hex(event.position))
			queue_redraw()


func _draw() -> void:
	for pt: Vector2 in circles:
		draw_circle(pointy_hex_to_pixel(pt), RAD/2.0, Color.WHITE)
