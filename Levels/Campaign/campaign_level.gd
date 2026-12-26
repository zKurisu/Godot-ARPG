extends Level

@export var area_title: String
@export_multiline var objective: String

var objective_label: Label


func _ready() -> void:
	super()
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(8, 6)
	panel.size = Vector2(296, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.16, 0.18, 0.22)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	style.corner_radius_top_left = 4
	style.corner_radius_bottom_left = 4
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(column)
	var title := Label.new()
	title.text = area_title
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.49))
	title.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.04, 0.85))
	title.add_theme_constant_override("shadow_offset_x", 1)
	title.add_theme_constant_override("shadow_offset_y", 1)
	column.add_child(title)
	objective_label = Label.new()
	objective_label.custom_minimum_size.x = 276
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.add_theme_font_size_override("font_size", 11)
	objective_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.04, 0.85))
	objective_label.add_theme_constant_override("shadow_offset_x", 1)
	objective_label.add_theme_constant_override("shadow_offset_y", 1)
	column.add_child(objective_label)
	_update_objective()


func recover_relic() -> void:
	SaveManager.add_persistent_value("windward/relic_recovered")
	_update_objective()


func _update_objective() -> void:
	if SaveManager.check_persistent_value("windward/relic_recovered"):
		if scene_file_path == "res://Levels/Area01/02.tscn":
			objective_label.text = "风铃石已归来。与拉拉和洛恩交谈，结束这次旅程。"
		else:
			objective_label.text = "已找回风铃石！沿原路返回风铃营地，把好消息告诉伙伴。"
	else:
		objective_label.text = objective
