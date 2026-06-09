extends ColorRect

@export var speed := 426.667
@export var jump_height := 180.0
@export var jump_up_speed := 1146.667
@export var fall_acceleration := 1450.0
@export var max_fall_speed := 650.0
@export var refreshed_fall_speed := 35.0
@export var dash_distance := 400.0
@export var dash_duration := 0.20
@export var dash_frame_time := 0.04
@export var dash_attack_window := 0.22
@export var max_health := 1000
@export var scene_size := Vector2(1280.0, 1280.0)
@export var sprite_scale := 0.293
@export var attack_frame_time := 0.08
@export var run_frame_time := 0.09
@export var sprite_anchor := Vector2(290.0, 500.0)
#平台位置
@export var attack_damage := 10
@export var attack_range := 145.0
@export var heavy_attack_range := 185.0
@export var uppercut_attack_range := 130.0
@export var attack_height := 110.0
@export var attack_vertical_offset := -95.0
@export var heavy_attack_height := 135.0
@export var heavy_attack_vertical_offset := -105.0
@export var uppercut_attack_height := 245.0
@export var uppercut_attack_vertical_offset := -260.0
@export var air_attack_range := 170.0
@export var air_attack_height := 125.0
@export var air_attack_vertical_offset := -105.0
@export var max_jumps := 2

const IDLE_TEXTURE := preload("res://assets/player/idle.png")
const RUN_FRAMES := [
	preload("res://assets/player/run_1.png"),
	preload("res://assets/player/run_2.png"),
	preload("res://assets/player/run_3.png"),
	preload("res://assets/player/run_4.png"),
	preload("res://assets/player/run_5.png"),
	preload("res://assets/player/run_6.png")
]
const FORWARD_ATTACK_FRAMES := [
	preload("res://assets/player/forward_1.png"),
	preload("res://assets/player/forward_2.png"),
	preload("res://assets/player/forward_3.png"),
	preload("res://assets/player/forward_4.png")
]
const SLAM_ATTACK_FRAMES := [
	preload("res://assets/player/slam_1.png"),
	preload("res://assets/player/slam_2.png"),
	preload("res://assets/player/slam_3.png"),
	preload("res://assets/player/slam_4.png"),
	preload("res://assets/player/slam_5.png")
]
const HEAVY_ATTACK_FRAMES := [
	preload("res://assets/player/heavy_1.png"),
	preload("res://assets/player/heavy_2.png"),
	preload("res://assets/player/heavy_3.png"),
	preload("res://assets/player/heavy_4.png"),
	preload("res://assets/player/heavy_5.png")
]
const JUMP_FRAMES := [
	preload("res://assets/player/jump_1.png"),
	preload("res://assets/player/jump_2.png"),
	preload("res://assets/player/jump_3.png"),
	preload("res://assets/player/jump_4.png"),
	preload("res://assets/player/jump_5.png"),
	preload("res://assets/player/jump_6.png")
]
const DASH_FRAMES := [
	preload("res://assets/player/dash_1.png"),
	preload("res://assets/player/dash_2.png"),
	preload("res://assets/player/dash_3.png"),
	preload("res://assets/player/dash_4.png"),
	preload("res://assets/player/dash_5.png")
]
const UPPERCUT_FRAMES := [
	preload("res://assets/player/uppercut_1.png"),
	preload("res://assets/player/uppercut_2.png"),
	preload("res://assets/player/uppercut_3.png"),
	preload("res://assets/player/uppercut_4.png"),
	preload("res://assets/player/uppercut_5.png")
]
const AIR_SLASH_FRAMES := [
	preload("res://assets/player/air_slash_1.png"),
	preload("res://assets/player/air_slash_2.png"),
	preload("res://assets/player/air_slash_3.png"),
	preload("res://assets/player/air_slash_4.png"),
	preload("res://assets/player/air_slash_5.png"),
	preload("res://assets/player/air_slash_6.png")
]
const GROUND_PLATFORM_INDEX := 0
const PLATFORM_RECTS := [
	Rect2(Vector2(0.0, 504.0), Vector2(1280.0, 32.0)),
	Rect2(Vector2(160.0, 350.0), Vector2(359.8, 29.05)),
	Rect2(Vector2(760.0, 350.0), Vector2(359.8, 29.05))
]

var base_position := Vector2.ZERO
var jump_offset := 0.0
var is_jumping := false
var is_falling := false
var fall_velocity := 0.0
var jump_start_y := 0.0
var jumps_remaining := max_jumps
var current_platform_index := -1
var drop_through_timer := 0.0
var facing_direction := 1.0
var move_direction := Vector2.ZERO
var current_health := max_health
var is_attacking := false
var attack_combo_index := 0
var attack_frame_index := 0
var attack_time := 0.0
var current_attack_frames := []
var is_heavy_attack := false
var is_uppercut_attack := false
var is_air_attack := false
var has_hit_enemy_this_attack := false
var is_dashing := false
var dash_timer := 0.0
var dash_frame_index := 0
var dash_frame_timer := 0.0
var dash_combo_timer := 0.0
var is_air_dashing := false
var run_frame_index := 0
var run_time := 0.0
var was_running := false
var landing_recovery_time := 0.0

@onready var health_label: Label = $"../PlayerHealth"
@onready var sprite: Sprite2D = $Sprite2D
@onready var enemy: ColorRect = $"../Enemy"

func _ready() -> void:
	color = Color(0.19, 0.52, 1.0, 0.0)
	sprite.centered = false
	base_position = position
	current_platform_index = _platform_at_feet()
	if current_platform_index >= 0:
		base_position.y = PLATFORM_RECTS[current_platform_index].position.y - size.y
		jumps_remaining = max_jumps
	current_health = max_health
	_show_idle()
	_update_health_label()

func _process(delta: float) -> void:
	_move_base_position(delta)
	_handle_jump(delta)
	_handle_dash(delta)
	_handle_attack(delta)
	_update_run_animation(delta)
	_clamp_base_position()
	_apply_position()

func _move_base_position(delta: float) -> void:
	move_direction = Vector2(
		Input.get_axis("move_left", "move_right"),
		0.0
	)
	if is_dashing:
		return

	base_position.x += move_direction.x * speed * delta

	if move_direction.x != 0.0:
		facing_direction = sign(move_direction.x)
		_apply_sprite_anchor()

func _handle_jump(delta: float) -> void:
	drop_through_timer = maxf(drop_through_timer - delta, 0.0)

	var wants_to_jump := Input.is_action_just_pressed("jump")
	var wants_to_drop := Input.is_action_pressed("move_down") and Input.is_action_pressed("jump_key")

	if current_platform_index >= 0:
		if wants_to_drop and current_platform_index != GROUND_PLATFORM_INDEX:
			_leave_platform(true)
		elif not _is_over_platform(current_platform_index):
			_leave_platform(false)
		elif wants_to_jump:
			_start_jump()
			return
		else:
			base_position.y = PLATFORM_RECTS[current_platform_index].position.y - size.y
			jumps_remaining = max_jumps
			return

	if is_air_dashing or is_air_attack or (is_uppercut_attack and is_jumping):
		return

	if wants_to_jump and not wants_to_drop and jumps_remaining > 0:
		_start_jump()

	if not is_jumping:
		return

	if not is_falling:
		base_position.y -= jump_up_speed * delta
		if base_position.y <= jump_start_y - jump_height:
			base_position.y = jump_start_y - jump_height
			is_falling = true
			fall_velocity = 0.0
			_show_jump_frame(3)
		elif base_position.y <= jump_start_y - jump_height * 0.55:
			_show_jump_frame(2)
		else:
			_show_jump_frame(1)
	else:
		var previous_bottom := base_position.y + size.y
		fall_velocity = minf(fall_velocity + fall_acceleration * delta, max_fall_speed)
		base_position.y += fall_velocity * delta
		var landing_platform := _find_landing_platform(previous_bottom, base_position.y + size.y)
		if landing_platform >= 0:
			_land_on_platform(landing_platform)
		elif base_position.y >= jump_start_y - jump_height * 0.42:
			_show_jump_frame(4)

func _handle_dash(delta: float) -> void:
	if Input.is_action_just_pressed("dash") and not is_attacking and not is_dashing:
		_start_dash()

	if is_dashing:
		dash_timer += delta
		dash_frame_timer += delta
		base_position.x += facing_direction * (dash_distance / dash_duration) * delta

		if dash_frame_timer >= dash_frame_time:
			dash_frame_timer = 0.0
			dash_frame_index = min(dash_frame_index + 1, DASH_FRAMES.size() - 1)
			_show_dash_frame(dash_frame_index)

		if dash_timer >= dash_duration:
			is_dashing = false
			is_air_dashing = false
			dash_combo_timer = dash_attack_window
			if is_jumping:
				_refresh_air_fall()
				_show_jump_frame(4 if is_falling else 2)
			elif move_direction.x != 0.0:
				_show_run_frame(RUN_FRAMES.size() - 1)
			else:
				_show_idle()
	elif dash_combo_timer > 0.0:
		dash_combo_timer -= delta

func _start_dash() -> void:
	is_dashing = true
	is_air_dashing = is_jumping
	if is_air_dashing:
		_refresh_air_fall()
	dash_timer = 0.0
	dash_frame_timer = 0.0
	dash_frame_index = 0
	dash_combo_timer = 0.0
	_show_dash_frame(dash_frame_index)

func _handle_attack(delta: float) -> void:
	if Input.is_action_just_pressed("attack") and not is_attacking:
		_start_attack()

	if not is_attacking:
		return

	attack_time += delta
	if attack_time < attack_frame_time:
		return

	attack_time = 0.0
	attack_frame_index += 1
	if attack_frame_index >= current_attack_frames.size():
		is_attacking = false
		is_heavy_attack = false
		is_uppercut_attack = false
		if is_air_attack:
			is_air_attack = false
			_refresh_air_fall()
			_show_jump_frame(4)
			return
		if is_jumping:
			_refresh_air_fall()
			_show_jump_frame(4)
			return
		if move_direction.x != 0.0:
			_show_run_frame(RUN_FRAMES.size() - 1)
		else:
			_show_idle()
	else:
		_show_attack_frame()

func _start_attack() -> void:
	is_attacking = true
	var is_dash_follow_attack := is_dashing or dash_combo_timer > 0.0
	is_uppercut_attack = is_dash_follow_attack
	is_air_attack = is_jumping and not is_uppercut_attack
	is_heavy_attack = move_direction.x != 0.0 and not is_uppercut_attack and not is_air_attack
	is_dashing = false
	is_air_dashing = false
	dash_combo_timer = 0.0
	has_hit_enemy_this_attack = false
	attack_time = 0.0
	attack_frame_index = 0

	if is_air_attack:
		current_attack_frames = AIR_SLASH_FRAMES
	elif is_uppercut_attack:
		current_attack_frames = UPPERCUT_FRAMES
	elif is_heavy_attack:
		current_attack_frames = HEAVY_ATTACK_FRAMES
	elif attack_combo_index == 0:
		current_attack_frames = FORWARD_ATTACK_FRAMES
		attack_combo_index = 1
	else:
		current_attack_frames = SLAM_ATTACK_FRAMES
		attack_combo_index = 0

	_show_attack_frame()

func _update_run_animation(delta: float) -> void:
	if is_attacking:
		return

	if is_dashing:
		return

	if is_jumping:
		return

	if landing_recovery_time > 0.0:
		landing_recovery_time -= delta
		if landing_recovery_time > 0.0:
			_show_jump_frame(5)
			return

	if move_direction.x == 0.0:
		run_frame_index = 0
		run_time = 0.0
		was_running = false
		_show_idle()
		return

	if not was_running:
		was_running = true
		run_frame_index = 0
		run_time = 0.0
		_show_run_frame(run_frame_index)
		return

	run_time += delta
	if run_time >= run_frame_time:
		run_time = 0.0
		run_frame_index = (run_frame_index + 1) % RUN_FRAMES.size()
		_show_run_frame(run_frame_index)

func _show_idle() -> void:
	sprite.texture = IDLE_TEXTURE
	_apply_sprite_anchor()

func _show_run_frame(frame_index: int) -> void:
	run_frame_index = frame_index
	sprite.texture = RUN_FRAMES[run_frame_index]
	_apply_sprite_anchor()

func _show_attack_frame() -> void:
	sprite.texture = current_attack_frames[attack_frame_index]
	_apply_sprite_anchor()
	if attack_frame_index >= 1:
		_try_hit_enemy()

func _show_jump_frame(frame_index: int) -> void:
	sprite.texture = JUMP_FRAMES[frame_index]
	_apply_sprite_anchor()

func _show_dash_frame(frame_index: int) -> void:
	sprite.texture = DASH_FRAMES[frame_index]
	_apply_sprite_anchor()

func _refresh_air_fall() -> void:
	if not is_jumping:
		return

	is_falling = true
	fall_velocity = refreshed_fall_speed

func _start_jump() -> void:
	current_platform_index = -1
	is_jumping = true
	is_falling = false
	fall_velocity = 0.0
	jump_start_y = base_position.y
	landing_recovery_time = 0.0
	jumps_remaining = max(jumps_remaining - 1, 0)
	_show_jump_frame(0)

func _platform_at_feet() -> int:
	for index in range(PLATFORM_RECTS.size()):
		var platform: Rect2 = PLATFORM_RECTS[index]
		var feet_y := base_position.y + size.y
		if absf(feet_y - platform.position.y) <= 4.0 and _is_over_platform(index):
			return index

	return -1

func _is_over_platform(platform_index: int) -> bool:
	var platform: Rect2 = PLATFORM_RECTS[platform_index]
	var feet_x := base_position.x + size.x * 0.5
	return feet_x >= platform.position.x and feet_x <= platform.position.x + platform.size.x

func _find_landing_platform(previous_bottom: float, current_bottom: float) -> int:
	if drop_through_timer > 0.0:
		var ground: Rect2 = PLATFORM_RECTS[GROUND_PLATFORM_INDEX]
		return GROUND_PLATFORM_INDEX if _is_over_platform(GROUND_PLATFORM_INDEX) and previous_bottom <= ground.position.y and current_bottom >= ground.position.y else -1

	for index in range(PLATFORM_RECTS.size()):
		var platform: Rect2 = PLATFORM_RECTS[index]
		if _is_over_platform(index) and previous_bottom <= platform.position.y + 6.0 and current_bottom >= platform.position.y:
			return index

	return -1

func _land_on_platform(platform_index: int) -> void:
	current_platform_index = platform_index
	base_position.y = PLATFORM_RECTS[platform_index].position.y - size.y
	is_jumping = false
	is_falling = false
	fall_velocity = 0.0
	jumps_remaining = max_jumps
	landing_recovery_time = 0.12
	_show_jump_frame(5)

func _leave_platform(drop_through: bool) -> void:
	current_platform_index = -1
	is_jumping = true
	is_falling = true
	fall_velocity = refreshed_fall_speed
	jump_start_y = base_position.y
	if drop_through:
		drop_through_timer = 0.22
		base_position.y += 2.0
	_show_jump_frame(4)

func _apply_sprite_anchor() -> void:
	var direction_scale := 1.0 if facing_direction >= 0.0 else -1.0

	sprite.flip_h = false
	sprite.scale = Vector2(sprite_scale * direction_scale, sprite_scale)
	sprite.position = Vector2(
		size.x * 0.5 - sprite_anchor.x * sprite_scale * direction_scale,
		size.y - sprite_anchor.y * sprite_scale
	)

func _clamp_base_position() -> void:
	var max_position := scene_size - size
	base_position.x = clampf(base_position.x, 0.0, max_position.x)
	if base_position.y >= max_position.y:
		base_position.y = max_position.y
		current_platform_index = -1
		is_jumping = false
		is_falling = false
		fall_velocity = 0.0
		jumps_remaining = max_jumps

func _apply_position() -> void:
	var final_position := base_position
	var max_position := scene_size - size
	final_position.x = clampf(final_position.x, 0.0, max_position.x)
	final_position.y = clampf(final_position.y, -jump_height, max_position.y)
	position = final_position

func _try_hit_enemy() -> void:
	if has_hit_enemy_this_attack or not is_instance_valid(enemy):
		return

	var range := attack_range
	var height := attack_height
	var vertical_offset := attack_vertical_offset
	if is_air_attack:
		range = air_attack_range
		height = air_attack_height
		vertical_offset = air_attack_vertical_offset
	elif is_uppercut_attack:
		range = uppercut_attack_range
		height = uppercut_attack_height
		vertical_offset = uppercut_attack_vertical_offset
	elif is_heavy_attack:
		range = heavy_attack_range
		height = heavy_attack_height
		vertical_offset = heavy_attack_vertical_offset

	var player_center := global_position + size * 0.5
	var forward_gap := 18.0
	var attack_x := player_center.x + forward_gap if facing_direction >= 0.0 else player_center.x - range - forward_gap
	var attack_rect := Rect2(
		Vector2(attack_x, player_center.y + vertical_offset),
		Vector2(range, height)
	)
	var enemy_rect := Rect2(enemy.global_position, enemy.size)

	if attack_rect.intersects(enemy_rect):
		has_hit_enemy_this_attack = true
		enemy.take_damage(attack_damage)

func take_damage(damage: int) -> void:
	current_health = max(current_health - damage, 0)
	_update_health_label()

func _update_health_label() -> void:
	health_label.text = "Blue HP: %s / %s" % [current_health, max_health]
