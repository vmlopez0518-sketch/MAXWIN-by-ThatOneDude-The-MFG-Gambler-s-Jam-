extends TextureButton

@export_file("*.tscn") var destino := ""
@export var desfase := 0.0

const OSCURO := Color(0.6, 0.6, 0.65)
const ESCALA_HUNDIDO := 0.93
const FLOTE_PX := 4.0
const FLOTE_VEL := 2.2

var escala_base: Vector2
var pos_base: Vector2
var encima := false
var usado := false
var tw: Tween
var t := 0.0

func _ready() -> void:
	escala_base = scale
	pos_base = position
	# Solo la parte opaca de la imagen recibe el mouse.
	var mascara := BitMap.new()
	mascara.create_from_image_alpha(texture_normal.get_image())
	texture_click_mask = mascara
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_al_entrar)
	mouse_exited.connect(_al_salir)
	pressed.connect(_al_presionar)

func _process(delta: float) -> void:
	t += delta
	var flote := 0.0 if encima or usado else sin(t * FLOTE_VEL + desfase) * FLOTE_PX
	position = pos_base + Vector2(0, flote)

func aparecer() -> void:
	visible = true
	scale = Vector2.ZERO
	_animar(1.0, Color.WHITE, 0.4)

func _animar(escala: float, color: Color, dur: float) -> void:
	if tw:
		tw.kill()
	tw = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", escala_base * escala, dur)
	tw.tween_property(self, "modulate", color, dur)

func _al_entrar() -> void:
	if usado:
		return
	encima = true
	_animar(ESCALA_HUNDIDO, OSCURO, 0.12)

func _al_salir() -> void:
	if usado:
		return
	encima = false
	_animar(1.0, Color.WHITE, 0.18)

func _al_presionar() -> void:
	if usado:
		return
	Transicion.click()
	for b in get_tree().get_nodes_in_group("botones_menu"):
		b.usado = true
		b.disabled = true
	if tw:
		tw.kill()
	tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", escala_base * 0.85, 0.06)
	tw.tween_property(self, "scale", escala_base * 1.08, 0.14)
	tw.parallel().tween_property(self, "modulate", Color(1.3, 1.3, 1.3), 0.14)
	await tw.finished
	Transicion.cambiar_escena(destino)
