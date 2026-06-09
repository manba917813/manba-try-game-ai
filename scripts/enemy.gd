extends ColorRect

@export var max_health := 1000
@export var hit_frame_time := 0.09
@export var sprite_scale := 0.207
@export var sprite_anchor := Vector2(350.0, 780.0)

const IDLE_TEXTURE := preload("res://assets/enemy/idle.png")
const HIT_SHAKES := [
	Vector2(-6.667, 0.0),
	Vector2(6.667, -1.333),
	Vector2(-9.333, 1.333),
	Vector2(9.333, 0.0),
	Vector2(-4.0, -1.333),
	Vector2(0.0, 0.0)
]
const HIT_COLORS := [
	Color(1.0, 0.55, 0.55, 1.0),
	Color(1.0, 1.0, 1.0, 1.0),
	Color(1.0, 0.38, 0.38, 1.0),
	Color(1.0, 1.0, 1.0, 1.0),
	Color(1.0, 0.68, 0.68, 1.0),
	Color(1.0, 1.0, 1.0, 1.0)
]

var current_health := max_health
var is_hit := false
var hit_frame_index := 0
var hit_time := 0.0

@onready var health_label: Label = $"../EnemyHealth"
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	color = Color(0.95, 0.12, 0.12, 0.0)
	sprite.centered = false
	current_health = max_health
	_show_idle()
	_update_health_label()

func _process(delta: float) -> void:
	if not is_hit:
		return

	hit_time += delta
	if hit_time < hit_frame_time:
		return

	hit_time = 0.0
	hit_frame_index += 1
	if hit_frame_index >= HIT_SHAKES.size():
		is_hit = false
		_show_idle()
	else:
		_show_hit_frame()

func take_damage(damage: int) -> void:
	current_health = max(current_health - damage, 0)
	_play_hit()
	_update_health_label()

func _play_hit() -> void:
	is_hit = true
	hit_frame_index = 0
	hit_time = 0.0
	_show_hit_frame()

func _show_idle() -> void:
	sprite.texture = IDLE_TEXTURE
	sprite.modulate = Color.WHITE
	_apply_sprite_anchor(Vector2.ZERO)

func _show_hit_frame() -> void:
	sprite.texture = IDLE_TEXTURE
	sprite.modulate = HIT_COLORS[hit_frame_index]
	_apply_sprite_anchor(HIT_SHAKES[hit_frame_index])

func _apply_sprite_anchor(shake_offset: Vector2) -> void:
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	sprite.position = Vector2(
		size.x * 0.5 - sprite_anchor.x * sprite_scale,
		size.y - sprite_anchor.y * sprite_scale
	) + shake_offset

func _update_health_label() -> void:
	health_label.text = "Enemy HP: %s / %s" % [current_health, max_health]
