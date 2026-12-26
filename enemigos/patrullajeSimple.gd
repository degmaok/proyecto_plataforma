extends Node2D

var velocidad = 60

var direccion = 1

@onready var ray_cast_derecha = $RayCastDerecha
@onready var ray_cast_izquierda = $RayCastIzquierda

func _process(delta: float) -> void:
	if ray_cast_derecha.is_colliding():
		var target = ray_cast_derecha.get_collider()
		if target is Personaje:
			velocidad = 300
			if direccion == -1:
				direccion = 1
		else:
			direccion = -1
	if ray_cast_izquierda.is_colliding():
		var target = ray_cast_izquierda.get_collider()
		if target is Personaje:
			velocidad = 300
			if direccion == 1:
				direccion = -1
		else:
			direccion = 1
		
	position.x += direccion * velocidad * delta
