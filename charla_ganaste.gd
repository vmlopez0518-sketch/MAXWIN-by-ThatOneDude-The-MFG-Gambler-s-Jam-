extends "res://charla.gd"

# El cereal se ve desde que dice "cereal" hasta que cierra las manos.
const CEREAL_DESDE := 7.70
const CEREAL_HASTA := 8.06

@onready var cereal: Sprite2D = $"../Cereal"

func _init() -> void:
	# Tiempos de "alrbrouwin.wav".
	coreografia = [
		[0.00, 0.64, "fijo", MANOS, 0.0],                            # for real
		[0.98, 0.98 + DURA_FLASH_YOU, "flash", DEDO, FLASH_LENTO],   # you (win)
		[3.54, 3.54 + DURA_FLASH_YOU, "flash", DEDO, FLASH],         # you (really win)
		[4.50, 5.36, "fijo", MANOS, 0.0],                            # easiest ... all time
		[6.72, 6.72 + DURA_FLASH_YOU, "flash", DEDO, FLASH],         # (there) you (go)
		[7.42, 8.06, "fijo", MANOS, 0.0],                            # there's your cereal bro
		[8.60, 8.60 + DURA_FLASH_YOU, "flash", DEDO, FLASH],         # (I hope) you (like it)
		[9.46, INF, "fijo", CIGARRO, 0.0],                           # goodbye bro
	]

func _process(delta: float) -> void:
	super(delta)
	var t := audio.get_playback_position() if audio.playing else -1.0
	cereal.visible = t >= CEREAL_DESDE and t < CEREAL_HASTA and frame == MANOS
