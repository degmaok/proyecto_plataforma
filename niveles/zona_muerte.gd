class_name ZonaMuerte
extends Area2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var p := body as Personaje
	if p != null:
		p.reaparecer()
