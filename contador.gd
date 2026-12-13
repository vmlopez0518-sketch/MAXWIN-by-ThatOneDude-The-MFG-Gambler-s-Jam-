extends Node2D

const PIXEL := 10
const COLOR := Color(1, 1, 1)
const COLOR_SOMBRA := Color(0, 0, 0, 0.8)
const COLOR_URGENTE := Color(1, 0.25, 0.25)
const SEGUNDOS_URGENTE := 10

# Fuente de 3x5.
const DIGITOS := {
	"0": ["111", "101", "101", "101", "111"],
	"1": ["010", "110", "010", "010", "111"],
	"2": ["111", "001", "111", "100", "111"],
	"3": ["111", "001", "111", "001", "111"],
	"4": ["101", "101", "111", "001", "001"],
	"5": ["111", "100", "111", "001", "111"],
	"6": ["111", "100", "111", "101", "111"],
	"7": ["111", "001", "001", "001", "001"],
	"8": ["111", "101", "111", "101", "111"],
	"9": ["111", "101", "111", "001", "111"],
}

@onready var tv = $"../Node/Mano"

var texto := ""

func _process(_delta: float) -> void:
	var nuevo := "%02d" % ceili(tv.tiempo_restante)
	if nuevo != texto:
		texto = nuevo
		queue_redraw()

func _draw() -> void:
	var urgente: bool = tv.tiempo_restante <= SEGUNDOS_URGENTE
	_dibujar(Vector2.ONE * PIXEL * 0.5, COLOR_SOMBRA)
	_dibujar(Vector2.ZERO, COLOR_URGENTE if urgente else COLOR)

func _dibujar(desplazamiento: Vector2, color: Color) -> void:
	for i in texto.length():
		var filas: Array = DIGITOS[texto[i]]
		for fila in filas.size():
			for col in 3:
				if filas[fila][col] == "1":
					var pos := desplazamiento + Vector2((i * 4 + col) * PIXEL, fila * PIXEL)
					draw_rect(Rect2(pos, Vector2.ONE * PIXEL), color)
