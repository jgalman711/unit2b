class_name OccultSigns
extends RefCounted
## The six signs on the box's dial (DialLockView), and scratched inside its lid
## in the present (CultBox), drawn as lines. Placeholders (user, 2026-12-28).

const IDS: Array[String] = ["eye", "moon", "spiral", "star", "hourglass", "candle"]


## Draws one sign on `canvas`, `radius` from its middle to its edge.
static func draw(canvas: CanvasItem, id: String, at: Vector2, radius: float, colour: Color, width := 4.0) -> void:
	var r := radius
	match id:
		"eye":
			var lids := PackedVector2Array()
			for i in 17:
				var x := lerpf(-1.0, 1.0, i / 16.0)
				lids.append(at + Vector2(x, -0.55 * (1.0 - x * x)) * r)
			for i in range(15, 0, -1):
				var x := lerpf(-1.0, 1.0, i / 16.0)
				lids.append(at + Vector2(x, 0.55 * (1.0 - x * x)) * r)
			lids.append(lids[0])
			canvas.draw_polyline(lids, colour, width, true)
			canvas.draw_circle(at, r * 0.26, colour)
		"moon":
			# A crescent opening to the right: the outer arc round the left, the
			# inner one back.
			var outer_from := deg_to_rad(50.0)
			var inner_centre := Vector2(0.45, 0.0)
			var tip := Vector2(cos(outer_from), sin(outer_from))
			var inner_r := (tip - inner_centre).length()
			var inner_from := (tip - inner_centre).angle()
			var line := PackedVector2Array()
			for i in 25:
				var a := lerpf(outer_from, TAU - outer_from, i / 24.0)
				line.append(at + Vector2(cos(a), sin(a)) * r)
			for i in 25:
				var a := lerpf(TAU - inner_from, inner_from, i / 24.0)
				line.append(at + (inner_centre + Vector2(cos(a), sin(a)) * inner_r) * r)
			canvas.draw_polyline(line, colour, width, true)
		"spiral":
			var line := PackedVector2Array()
			for i in 61:
				var t := i / 60.0
				var a := t * TAU * 2.6
				line.append(at + Vector2(cos(a), sin(a)) * r * t)
			canvas.draw_polyline(line, colour, width, true)
		"star":
			# Seven points, each joined to the third one on.
			var line := PackedVector2Array()
			for i in 8:
				var a := -PI / 2.0 + TAU * ((i * 3) % 7) / 7.0
				line.append(at + Vector2(cos(a), sin(a)) * r)
			canvas.draw_polyline(line, colour, width, true)
		"hourglass":
			var w := 0.6 * r
			canvas.draw_polyline(PackedVector2Array([at + Vector2(-w, -r), at + Vector2(w, -r),
					at + Vector2(-w, r), at + Vector2(w, r), at + Vector2(-w, -r)]), colour, width, true)
		"candle":
			canvas.draw_polyline(PackedVector2Array([at + Vector2(-0.3, -0.1) * r, at + Vector2(0.3, -0.1) * r,
					at + Vector2(0.3, 1.0) * r, at + Vector2(-0.3, 1.0) * r, at + Vector2(-0.3, -0.1) * r]),
					colour, width, true)
			var flame := PackedVector2Array()
			for i in 21:
				var a := lerpf(0.0, TAU, i / 20.0)
				# A drop: round below, coming to a point above.
				var lean := 1.0 - (sin(a) * 0.5 + 0.5)
				flame.append(at + Vector2(cos(a) * 0.2 * (1.0 - lean * 0.85), -0.5 + sin(a) * 0.32) * r)
			canvas.draw_polyline(flame, colour, width * 0.8, true)
