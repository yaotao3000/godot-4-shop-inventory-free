extends Control

const GOLD := Color("#f3c378")
const GREEN := Color("#9ac792")
const PINK := Color("#e498a7")
const PURPLE := Color("#a996d5")
var item_id := ""


func set_item(next_id: String) -> void:
	item_id = next_id
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, 30, Color("#273b31"), true, -1, true)
	var mark_color: Color = {"pear": GOLD, "preserve": PURPLE, "tulip": PINK, "carrot": GREEN}.get(item_id, GOLD)
	match item_id:
		"pear":
			draw_circle(center, 15, mark_color, true, -1, true)
		"preserve":
			draw_rect(Rect2(center - Vector2(14, 14), Vector2(28, 28)), mark_color)
		"tulip":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -18), center + Vector2(17, 0),
				center + Vector2(0, 18), center + Vector2(-17, 0)
			]), mark_color)
		_:
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -18), center + Vector2(17, 14), center + Vector2(-17, 14)
			]), mark_color)
