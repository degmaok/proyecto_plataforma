extends Node2D

const VELOCIDAD = 60

var direccion = 1

@onready var ray_cast_derecha = $RayCastDerecha
@onready var ray_cast_izquierda = $RayCastIzquierda

func _process(delta: float) -> void:
	if ray_cast_derecha.is_colliding():
		direccion = -1
	if ray_cast_izquierda.is_colliding():
		direccion = 1
		
	position.x += direccion * VELOCIDAD * delta
