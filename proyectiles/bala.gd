class_name Bala
extends Area2D

@export var speed: float = 500.0
@export var danio: int = 1
var direction: float = 1.0

var _vida: float = 2.0


func _ready() -> void:
	# Por si la escena trae valores raros
	visible = true
	modulate = Color.WHITE
	self_modulate = Color.WHITE
	scale = Vector2.ONE
	rotation = 0
	z_as_relative = false
	z_index = 100

	queue_redraw()
	body_entered.connect(_on_body_entered)


func _draw() -> void:
	draw_rect(Rect2(-8, -4, 16, 8), Color.YELLOW)


func _physics_process(delta: float) -> void:
	position += Vector2(direction * speed * delta, 0)

	_vida -= delta
	if _vida <= 0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is Personaje:
		return

	if body.has_method("recibir_golpe"):
		body.recibir_golpe(danio, direction)

	queue_free()
