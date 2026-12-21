@tool
class_name Plataforma
extends StaticBody2D

@export var size: Vector2 = Vector2(200, 32):
	set(value):
		size = value
		_actualizar()

@export var golpeable: bool = false

var _sensor: Area2D


func _ready() -> void:
	_actualizar()

	# Solo en el juego, y solo si esta plataforma es destructible
	if Engine.is_editor_hint() or not golpeable:
		return

	# Sensor un poco más grande que la plataforma (para el dash)
	_sensor = Area2D.new()
	var col := CollisionShape2D.new()
	var forma := RectangleShape2D.new()
	forma.size = size + Vector2(12, 12)
	col.shape = forma
	_sensor.add_child(col)
	add_child(_sensor)


func _physics_process(_delta: float) -> void:
	if _sensor == null:
		return

	for body in _sensor.get_overlapping_bodies():
		var p := body as Personaje
		if p != null and p.is_dashing:
			queue_free()
			return


# Se rompe con el ataque
func recibir_golpe(_danio: int, _direccion: float) -> void:
	if not golpeable:
		return
	queue_free()


func _actualizar() -> void:
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	var rect := get_node_or_null("ColorRect") as ColorRect
	if col == null or rect == null:
		return

	var forma := RectangleShape2D.new()
	forma.size = size
	col.shape = forma
	rect.size = size
	rect.position = -size / 2.0
