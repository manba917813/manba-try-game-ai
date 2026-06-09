extends Node2D

@export var water_floor_path: NodePath
@export var actor_sprite_paths: Array[NodePath] = []
@export_range(0.0, 1.0, 0.01) var reflection_alpha := 0.62
@export var reflection_tint := Color(0.78, 0.06, 0.08, 1.0)
@export_range(0.0, 1.0, 0.01) var vertical_compress := 0.78
@export_range(0.0, 20.0, 0.1) var ripple_amount := 3.0
@export_range(0.0, 10.0, 0.1) var ripple_speed := 2.2
@export_range(0.0, 1.0, 0.01) var max_visible_depth_ratio := 0.82
@export_range(0.0, 2.0, 0.01) var jump_depth_multiplier := 1.0

var _reflection_sprites: Array[Sprite2D] = []
var _water_floor: Node = null

func _ready() -> void:
	_water_floor = get_node_or_null(water_floor_path)
	_rebuild_reflections()

func _process(_delta: float) -> void:
	if _reflection_sprites.size() != actor_sprite_paths.size():
		_rebuild_reflections()

	var water_y := _get_water_y()
	var max_depth := get_viewport_rect().size.y * max_visible_depth_ratio

	for index in range(actor_sprite_paths.size()):
		var source := get_node_or_null(actor_sprite_paths[index]) as Sprite2D
		var reflection := _reflection_sprites[index]
		if source == null or source.texture == null:
			reflection.visible = false
			continue

		var actor := source.get_parent() as Control
		if actor == null:
			reflection.visible = false
			continue

		var actor_bottom := actor.global_position.y + actor.size.y
		var height_above_water := maxf(water_y - actor_bottom, 0.0)
		var ripple := sin(Time.get_ticks_msec() * 0.001 * ripple_speed + actor.global_position.x * 0.035) * ripple_amount
		var fade := clampf(1.0 - height_above_water / max_depth, 0.20, 1.0)
		var source_scale_y := maxf(absf(source.global_scale.y), 0.001)
		var feet_local_y := (actor_bottom - source.global_position.y) / source_scale_y
		var reflection_origin_y := water_y + height_above_water * jump_depth_multiplier + feet_local_y * source_scale_y * vertical_compress

		reflection.visible = actor_bottom <= water_y + 32.0
		reflection.texture = source.texture
		reflection.flip_h = source.flip_h
		reflection.centered = source.centered
		reflection.global_position = Vector2(
			actor.global_position.x + source.position.x + ripple,
			reflection_origin_y
		)
		reflection.rotation = source.rotation
		reflection.scale = Vector2(source.scale.x, -absf(source.scale.y) * vertical_compress)
		reflection.modulate = Color(
			reflection_tint.r,
			reflection_tint.g,
			reflection_tint.b,
			reflection_alpha * fade
		)

func _rebuild_reflections() -> void:
	for reflection in _reflection_sprites:
		if is_instance_valid(reflection):
			reflection.queue_free()

	_reflection_sprites.clear()
	for path in actor_sprite_paths:
		var reflection := Sprite2D.new()
		reflection.name = "Reflection_%s" % str(path).get_file()
		reflection.z_index = 0
		reflection.show_behind_parent = false
		add_child(reflection)
		_reflection_sprites.append(reflection)

func _get_water_y() -> float:
	if _water_floor != null and _water_floor.has_method("get_water_y"):
		return _water_floor.call("get_water_y")

	return get_viewport_rect().size.y * 0.70
