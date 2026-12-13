extends Sprite2D

const DURACION := 45.0
const ESPERA_INICIO := 2.0         # tiempo congelado mientras se destapa la transición
const DURACION_ESTATICA := 0.2
const AVISO_DEDO_EN := 30.0
const AVISO_MANOS_EN := 15.0

const ESCENA_GANASTE := "res://ganaste.tscn"
const ESCENA_PERDISTE := "res://perdiste.tscn"

const FRAME_ESTATICA_A := 0
const FRAME_ESTATICA_B := 1
const FRAME_DEDO := 2
const FRAME_MANOS := 3
const FRAME_GANASTE := 4           # cigarro
const FRAME_NORMAL := 5
const FRAME_PERDISTE := 6          # dedo del medio

const FLOTE_PX := 4.0
const FLOTE_VEL := 2.0
const BALANCEO_GRADOS := 1.2
const TEMBLOR_HABLA := 1.5

# Ragebait2: [segundo del audio, frame, efecto]. Cada paso dura hasta el siguiente.
const COREO_RAGEBAIT2 := [
	[0.00, FRAME_MANOS, "pulso"],      # Yo,
	[0.60, FRAME_DEDO, "pulso"],       # what do you think about that bro?
	[1.86, FRAME_MANOS, "pulso"],      # Do you like that
	[2.34, FRAME_MANOS, "giro"],       # swoosh?
	[3.20, FRAME_GANASTE, "pulso"],    # Yes
	[3.48, FRAME_PERDISTE, "pulso"],   # or no?
	[3.82, FRAME_NORMAL, ""],
	[4.68, FRAME_MANOS, "pulso"],      # I mean for real,
	[5.38, FRAME_GANASTE, "pulso"],    # I don't care,
	[5.78, FRAME_GANASTE, "pulso"],    # bro
]

@onready var sonido_estatica: AudioStreamPlayer2D = $Estatica
@onready var sonido_congrats: AudioStreamPlayer2D = $Congrats
@onready var sonido_perdiste: AudioStreamPlayer2D = $Perdiste
@onready var ragebait1: AudioStreamPlayer2D = $Ragebait1
@onready var ragebait2: AudioStreamPlayer2D = $Ragebait2

var tiempo_restante := DURACION
var empezado := false
var terminado := false

var frame_objetivo := FRAME_NORMAL
var t_estatica := 0.0
var t_aviso := 0.0                 # lo que le queda al aviso antes de volver al normal
var voz: AudioStreamPlayer2D       # voz del aviso en curso

var coreo_activa := false
var coreo_t := 0.0
var coreo_paso := -1

var pos_base: Vector2
var escala_base: Vector2
var t_flote := 0.0
var extra_escala := 1.0
var extra_rot := 0.0
var tw_extra: Tween

func _ready() -> void:
	pos_base = position
	escala_base = scale
	frame = FRAME_NORMAL
	_espera_inicial()

func _espera_inicial() -> void:
	await get_tree().process_frame
	var player := get_tree().current_scene.find_child("PLAYER", true, false)
	player.set_physics_process(false)
	await get_tree().create_timer(ESPERA_INICIO).timeout
	empezado = true
	if not terminado:
		player.set_physics_process(true)

func _process(delta: float) -> void:
	_actualizar_timer(delta)
	_actualizar_frames(delta)
	_flotar(delta)

func _flotar(delta: float) -> void:
	t_flote += delta
	position = pos_base + Vector2(0, sin(t_flote * FLOTE_VEL) * FLOTE_PX)
	var temblor := sin(t_flote * 14.0) * TEMBLOR_HABLA if coreo_activa else 0.0
	rotation_degrees = sin(t_flote * FLOTE_VEL * 0.5) * BALANCEO_GRADOS + extra_rot + temblor
	scale = escala_base * extra_escala

func _actualizar_timer(delta: float) -> void:
	if not empezado or terminado:
		return
	var antes := tiempo_restante
	tiempo_restante = maxf(tiempo_restante - delta, 0.0)
	if antes > AVISO_DEDO_EN and tiempo_restante <= AVISO_DEDO_EN:
		_aviso(FRAME_DEDO, ragebait1)
	if antes > AVISO_MANOS_EN and tiempo_restante <= AVISO_MANOS_EN:
		_aviso(FRAME_MANOS, ragebait2)
	if tiempo_restante <= 0.0:
		perder()

func _actualizar_frames(delta: float) -> void:
	if t_estatica > 0.0:
		t_estatica -= delta
		if t_estatica > DURACION_ESTATICA / 2.0:
			frame = FRAME_ESTATICA_A
		elif t_estatica > 0.0:
			frame = FRAME_ESTATICA_B
		else:
			frame = frame_objetivo
			sonido_estatica.stop()
			_al_terminar_estatica()
		return

	if coreo_activa:
		_actualizar_coreo(delta)

	if t_aviso > 0.0:
		t_aviso -= delta
		if t_aviso <= 0.0:
			_parar_coreo()
			voz = null
			_cambiar_a(FRAME_NORMAL)

func _cambiar_a(nuevo: int) -> void:
	frame_objetivo = nuevo
	t_estatica = DURACION_ESTATICA
	frame = FRAME_ESTATICA_A
	sonido_estatica.play()

func _aviso(f: int, voz_aviso: AudioStreamPlayer2D) -> void:
	_cambiar_a(f)
	voz = voz_aviso
	t_aviso = voz.stream.get_length()

func _al_terminar_estatica() -> void:
	if voz == null or terminado:
		return
	voz.play()
	if voz == ragebait2:
		coreo_activa = true
		coreo_t = 0.0
		coreo_paso = -1

func _actualizar_coreo(delta: float) -> void:
	coreo_t += delta
	var paso := coreo_paso
	while paso + 1 < COREO_RAGEBAIT2.size() and coreo_t >= COREO_RAGEBAIT2[paso + 1][0]:
		paso += 1
	if paso == coreo_paso:
		return
	coreo_paso = paso
	frame = COREO_RAGEBAIT2[paso][1]
	match COREO_RAGEBAIT2[paso][2]:
		"pulso": _pulso()
		"giro": _giro()

func _parar_coreo() -> void:
	coreo_activa = false
	if tw_extra:
		tw_extra.kill()
	extra_escala = 1.0
	extra_rot = 0.0

func _pulso() -> void:
	if tw_extra:
		tw_extra.kill()
	tw_extra = create_tween()
	tw_extra.tween_property(self, "extra_escala", 1.1, 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw_extra.tween_property(self, "extra_escala", 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _giro() -> void:
	if tw_extra:
		tw_extra.kill()
	extra_rot = 0.0
	tw_extra = create_tween()
	tw_extra.tween_property(self, "extra_rot", -15.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw_extra.parallel().tween_property(self, "extra_escala", 0.85, 0.1)
	tw_extra.tween_property(self, "extra_rot", 360.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw_extra.parallel().tween_property(self, "extra_escala", 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw_extra.tween_callback(func(): extra_rot = 0.0)

func ganar() -> void:
	_terminar(FRAME_GANASTE, sonido_congrats, ESCENA_GANASTE)

func perder() -> void:
	_terminar(FRAME_PERDISTE, sonido_perdiste, ESCENA_PERDISTE)

func _terminar(frame_final: int, sonido: AudioStreamPlayer2D, escena: String) -> void:
	if terminado:
		return
	terminado = true
	t_aviso = 0.0
	_parar_coreo()
	if voz:
		voz.stop()
		voz = null
	_cambiar_a(frame_final)
	get_tree().current_scene.find_child("PLAYER", true, false).set_physics_process(false)

	sonido.play()
	await get_tree().create_timer(sonido.stream.get_length()).timeout
	Transicion.cambiar_escena(escena)
