@tool
extends ColorRect

const RED_BLACK_FLOWING_FLOOR_SHADER := preload("res://shaders/red_black_flowing_floor.gdshader")

@export_range(0.0, 1.0, 0.01) var water_start_ratio := 0.70:
	set(value):
		water_start_ratio = clampf(value, 0.0, 1.0)
		_update_rect()

@export_range(0.0, 1.0, 0.01) var water_height_ratio := 0.30:
	set(value):
		water_height_ratio = clampf(value, 0.0, 1.0)
		_update_rect()

@export var water_y := 0.0
@export var use_auto_resize := true:
	set(value):
		use_auto_resize = value
		_update_rect()

@export var debug_show_water_line := false:
	set(value):
		debug_show_water_line = value
		queue_redraw()

@export_range(0.0, 3.0, 0.01) var flow_speed := 0.35:
	set(value):
		flow_speed = value
		_set_shader_param("flow_speed", value)

@export_range(0.0, 6.0, 0.01) var wave_speed := 1.8:
	set(value):
		wave_speed = value
		_set_shader_param("wave_speed", value)

@export_range(0.0, 0.08, 0.001) var wave_strength := 0.015:
	set(value):
		wave_strength = value
		_set_shader_param("wave_strength", value)

@export_range(0.0, 3.0, 0.01) var highlight_strength := 1.2:
	set(value):
		highlight_strength = value
		_set_shader_param("highlight_strength", value)

@export_range(0.0, 3.0, 0.01) var edge_glow_strength := 1.5:
	set(value):
		edge_glow_strength = value
		_set_shader_param("edge_glow_strength", value)

@export_range(0.0, 1.0, 0.01) var alpha := 0.94:
	set(value):
		alpha = clampf(value, 0.0, 1.0)
		_set_shader_param("alpha", alpha)

func _ready() -> void:
	_ensure_material()
	_apply_shader_params()
	_update_rect()
	if not get_viewport().size_changed.is_connected(_update_rect):
		get_viewport().size_changed.connect(_update_rect)

func get_water_y() -> float:
	return water_y

func set_water_y_ratio(ratio: float) -> void:
	water_start_ratio = ratio
	_update_rect()

func _update_rect() -> void:
	if not is_inside_tree() or not use_auto_resize:
		return

	var viewport_size := get_viewport_rect().size
	water_y = viewport_size.y * water_start_ratio
	var water_height := viewport_size.y * water_height_ratio

	position = Vector2(0.0, water_y)
	size = Vector2(viewport_size.x, water_height)
	queue_redraw()

func _draw() -> void:
	if debug_show_water_line:
		draw_line(Vector2.ZERO, Vector2(size.x, 0.0), Color(1.0, 0.1, 0.05, 1.0), 2.0)

func _ensure_material() -> void:
	if material is ShaderMaterial:
		var existing_material := material as ShaderMaterial
		if existing_material.shader == null:
			existing_material.shader = RED_BLACK_FLOWING_FLOOR_SHADER
		return

	var shader_material := ShaderMaterial.new()
	shader_material.shader = RED_BLACK_FLOWING_FLOOR_SHADER
	material = shader_material

func _apply_shader_params() -> void:
	_set_shader_param("flow_speed", flow_speed)
	_set_shader_param("wave_speed", wave_speed)
	_set_shader_param("wave_strength", wave_strength)
	_set_shader_param("highlight_strength", highlight_strength)
	_set_shader_param("edge_glow_strength", edge_glow_strength)
	_set_shader_param("alpha", alpha)

func _set_shader_param(param_name: StringName, value: Variant) -> void:
	if not is_inside_tree():
		return

	_ensure_material()
	var shader_material := material as ShaderMaterial
	if shader_material != null:
		shader_material.set_shader_parameter(param_name, value)
