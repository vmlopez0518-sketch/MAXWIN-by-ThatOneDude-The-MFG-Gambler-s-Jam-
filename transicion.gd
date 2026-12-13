extends CanvasLayer

# Autoload "Transicion". Uso: Transicion.cambiar_escena("res://ganaste.tscn")

const DURACION_TAPAR := 0.6
const DURACION_DESTAPAR := 0.6
const INICIO_SWOOSH := 0.4         # el swoosh.wav empieza con 0.4 s de silencio

var mat: ShaderMaterial
var ocupado := false
var sonido_click: AudioStreamPlayer
var sonido_swoosh: AudioStreamPlayer

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	mat = ShaderMaterial.new()
	mat.shader = load("res://shader/transicion.gdshader")
	var rect := ColorRect.new()
	rect.material = mat
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(rect)
	_poner(0.0, false)

	# Los sonidos viven aquí para que no se corten al cambiar de escena.
	sonido_click = _crear_sonido("res://sfx/roblox-click-sound.mp3")
	sonido_swoosh = _crear_sonido("res://sfx/swoosh.wav")

func _crear_sonido(ruta: String) -> AudioStreamPlayer:
	var s := AudioStreamPlayer.new()
	s.stream = load(ruta)
	add_child(s)
	return s

func click() -> void:
	sonido_click.play()

func cambiar_escena(ruta: String) -> void:
	if ocupado:
		return
	ocupado = true

	_poner(0.0, false)
	sonido_swoosh.play(INICIO_SWOOSH)
	await _animar(DURACION_TAPAR)

	get_tree().change_scene_to_file(ruta)
	# El cambio se aplica al final del frame; el segundo frame deja a la escena nueva dibujarse.
	await get_tree().process_frame
	await get_tree().process_frame

	_poner(0.0, true)
	await _animar(DURACION_DESTAPAR)
	_poner(0.0, false)
	ocupado = false

func _animar(duracion: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(v: float): mat.set_shader_parameter("progreso", v), 0.0, 1.0, duracion)
	await tw.finished

func _poner(progreso: float, destapar: bool) -> void:
	mat.set_shader_parameter("progreso", progreso)
	mat.set_shader_parameter("destapar", destapar)
