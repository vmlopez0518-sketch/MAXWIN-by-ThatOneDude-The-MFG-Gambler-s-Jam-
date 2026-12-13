extends Area2D

@onready var tv = $"../Node/Mano"

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.name == "PLAYER":
		tv.ganar()
