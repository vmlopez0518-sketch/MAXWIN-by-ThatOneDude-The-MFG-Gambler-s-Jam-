extends Sprite2D

const DEDO := 0
const MANOS := 1
const DEDO_MEDIO := 2
const NORMAL := 3
const CIGARRO := 4

const FLASH := 0.06
const FLASH_LENTO := 0.12
const FLASH_DEDO_MEDIO := 0.1
const DURA_FLASH_YOU := 0.4

# [inicio, fin, "fijo" | "flash", frame, intervalo del flash], en segundos de "u lost bro.wav".
# "flash" alterna el frame con NORMAL.
var coreografia := [
	[0.68, 0.68 + DURA_FLASH_YOU, "flash", DEDO, FLASH_LENTO],   # you (lost bro)
	[2.76, 3.86, "fijo", MANOS, 0.0],                           # easiest ... all
	[4.02, 4.02 + DURA_FLASH_YOU, "flash", DEDO, FLASH],         # you (lost bro)
	[4.84, 5.24, "fijo", MANOS, 0.0],                           # for real
	[5.42, 5.42 + DURA_FLASH_YOU, "flash", DEDO, FLASH],         # you (didn't get)
	[7.0, 7.94, "fijo", CIGARRO, 0.0],                          # thanks for your money bro
	[7.94, 9.16, "flash", DEDO_MEDIO, FLASH_DEDO_MEDIO],         # you bad
	[9.16, INF, "fijo", DEDO_MEDIO, 0.0],                       # bro
]

@onready var audio: AudioStreamPlayer2D = $"../AudioStreamPlayer2D"
@onready var boton_back: TextureButton = $"../BackButton"

func _ready() -> void:
	frame = NORMAL

func _process(_delta: float) -> void:
	if audio.playing:
		frame = _frame_en(audio.get_playback_position())
	elif not boton_back.visible:
		boton_back.aparecer()

func _frame_en(t: float) -> int:
	for paso in coreografia:
		if t >= paso[0] and t < paso[1]:
			if paso[2] == "fijo":
				return paso[3]
			var n := int((t - paso[0]) / paso[4])
			return paso[3] if n % 2 == 0 else NORMAL
	return NORMAL
