extends Node

# Mete el laberinto, la consola, las manos, la bandera y el player en un pivote
# que rebota todo el tiempo y gira 180° dos veces: a GIRA_EN y a VUELVE_EN.

const GIRA_EN := 27.0
const VUELVE_EN := 16.0
const CENTRO := Vector2(435.5, 372)   # centro de MANOGMBOY
const PARTES := ["Node/TileMapLayer", "Node/MANOGMBOY", "Node/MANOARRIBA", "Node/MANOABAO", "Bandera", "PLAYER"]

const FLOTE_PX := 3.0
const FLOTE_VEL := 2.4
const BALANCEO_GRADOS := 0.8

const AMAGUE_GRADOS := -14.0
const T_AMAGUE := 0.25
const T_GIRO := 0.9
const ESCALA_GIRO := 0.86

@onready var escena := get_parent()
@onready var tv = $"../Node/Mano"

var giros := 0
var pivote: Node2D
var player: CharacterBody2D
var rot_base := 0.0
var t_flote := 0.0

func _ready() -> void:
	# Diferido: no se puede reordenar el árbol mientras la escena está entrando.
	_preparar_pivote.call_deferred()

func _preparar_pivote() -> void:
	pivote = Node2D.new()
	pivote.name = "JuegoGiratorio"
	pivote.position = CENTRO
	escena.add_child(pivote)
	escena.move_child(pivote, escena.get_node("Node").get_index() + 1)
	for ruta in PARTES:
		escena.get_node(ruta).reparent(pivote)
	player = pivote.get_node("PLAYER")

func _process(delta: float) -> void:
	if pivote == null:
		return
	t_flote += delta
	pivote.position = CENTRO + Vector2(0, sin(t_flote * FLOTE_VEL + 1.3) * FLOTE_PX)
	pivote.rotation_degrees = rot_base + sin(t_flote * FLOTE_VEL * 0.5 + 0.7) * BALANCEO_GRADOS

	if tv.terminado or not tv.empezado:
		return
	if giros == 0 and tv.tiempo_restante <= GIRA_EN:
		giros = 1
		_girar(0.0, 180.0)
	elif giros == 1 and tv.tiempo_restante <= VUELVE_EN:
		giros = 2
		_girar(180.0, 360.0)

func _girar(desde: float, hasta: float) -> void:
	player.set_physics_process(false)

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "rot_base", desde + AMAGUE_GRADOS, T_AMAGUE)
	tw.parallel().tween_property(pivote, "scale", Vector2.ONE * ESCALA_GIRO, T_AMAGUE)
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "rot_base", hasta, T_GIRO)
	tw.parallel().tween_property(pivote, "scale", Vector2.ONE, T_GIRO)
	await tw.finished
	rot_base = fmod(hasta, 360.0)

	if not tv.terminado:
		player.set_physics_process(true)
