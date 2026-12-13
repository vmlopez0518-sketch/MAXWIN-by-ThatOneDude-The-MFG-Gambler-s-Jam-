extends Node2D

@export var flote_px := 4.0
@export var flote_vel := 2.2
@export var balanceo_grados := 1.0
@export var desfase := 0.0

var pos_base: Vector2
var rot_base: float
var t := 0.0

func _ready() -> void:
	pos_base = position
	rot_base = rotation_degrees

func _process(delta: float) -> void:
	t += delta
	position = pos_base + Vector2(0, sin(t * flote_vel + desfase) * flote_px)
	rotation_degrees = rot_base + sin(t * flote_vel * 0.5 + desfase) * balanceo_grados
