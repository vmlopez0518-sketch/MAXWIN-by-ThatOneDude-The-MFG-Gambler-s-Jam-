extends CharacterBody2D

const SPEED = 50.0
const INTERVALO_PASO := 0.25

@onready var sonido_caminar: AudioStreamPlayer2D = $Caminando

var t_paso := 0.0

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO

	if Input.is_physical_key_pressed(KEY_W):
		direction.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		direction.y += 1
	if Input.is_physical_key_pressed(KEY_A):
		direction.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		direction.x += 1

	velocity = direction.normalized() * SPEED
	move_and_slide()

	if direction == Vector2.ZERO:
		t_paso = 0.0
		return
	t_paso -= delta
	if t_paso <= 0.0:
		sonido_caminar.play()
		t_paso = INTERVALO_PASO
