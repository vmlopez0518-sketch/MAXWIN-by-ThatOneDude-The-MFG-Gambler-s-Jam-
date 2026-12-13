extends Node2D

# Todo se mide en píxeles de arte y se escala por P. El origen es el centro superior del bloque.
const P := 4
const K := 11                      # lado de una tecla
const G := 2                       # separación entre teclas
const ALTO_BASE := 1               # cuánto se hunde la tecla

const C_TECLA := Color(0.88, 0.88, 0.92)
const C_TECLA_PRESIONADA := Color(0.32, 0.32, 0.4)
const C_BASE := Color(0.45, 0.45, 0.55)
const C_BORDE := Color(0.08, 0.08, 0.12)
const C_LETRA := Color(0.1, 0.1, 0.16)
const C_LETRA_PRESIONADA := Color(0.75, 0.75, 0.82)
const C_FLECHA := Color(0.88, 0.88, 0.92)
const C_FLECHA_PRESIONADA := Color(0.35, 0.35, 0.42)

const LETRAS := {
	"W": ["10001", "10001", "10101", "10101", "01010"],
	"A": ["01110", "10001", "11111", "10001", "10001"],
	"S": ["01111", "10000", "01110", "00001", "11110"],
	"D": ["11110", "10001", "10001", "10001", "11110"],
}
const FLECHAS := {
	"arriba": ["00100", "01110", "11111"],
	"abajo": ["11111", "01110", "00100"],
	"izq": ["001", "011", "111", "011", "001"],
	"der": ["100", "110", "111", "110", "100"],
}

# [letra, tecla, columna, fila, flecha, posición de la flecha]
var teclas := [
	["W", KEY_W, 1, 0, "arriba", Vector2(K + G + 3, -5)],
	["A", KEY_A, 0, 1, "izq", Vector2(-5, K + G + 3)],
	["S", KEY_S, 1, 1, "abajo", Vector2(K + G + 3, 2 * K + G + ALTO_BASE + 2)],
	["D", KEY_D, 2, 1, "der", Vector2(3 * K + 2 * G + 2, K + G + 3)],
]

var presionadas := {}

func _process(_delta: float) -> void:
	var cambio := false
	for t in teclas:
		var p := Input.is_physical_key_pressed(t[1])
		if presionadas.get(t[0], false) != p:
			presionadas[t[0]] = p
			cambio = true
	if cambio:
		queue_redraw()

func _draw() -> void:
	var origen := Vector2(-(3 * K + 2 * G) / 2.0, 0)
	for t in teclas:
		var pres: bool = presionadas.get(t[0], false)
		_tecla(origen + Vector2(t[2], t[3]) * (K + G), t[0], pres)
		_patron(origen + t[5], FLECHAS[t[4]], C_FLECHA_PRESIONADA if pres else C_FLECHA)

func _tecla(pos: Vector2, letra: String, pres: bool) -> void:
	_rect(pos - Vector2.ONE, Vector2(K + 2, K + 2 + ALTO_BASE), C_BORDE)
	_rect(pos + Vector2(0, ALTO_BASE), Vector2(K, K), C_BASE)
	var cara := pos + Vector2(0, ALTO_BASE if pres else 0)
	_rect(cara, Vector2(K, K), C_TECLA_PRESIONADA if pres else C_TECLA)
	_patron(cara + Vector2(3, 3), LETRAS[letra], C_LETRA_PRESIONADA if pres else C_LETRA)

func _patron(pos: Vector2, filas: Array, color: Color) -> void:
	for y in filas.size():
		for x in filas[y].length():
			if filas[y][x] == "1":
				_rect(pos + Vector2(x, y), Vector2.ONE, color)

func _rect(pos: Vector2, tam: Vector2, color: Color) -> void:
	draw_rect(Rect2(pos * P, tam * P), color)
