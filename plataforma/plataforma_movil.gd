@tool
class_name PlataformaMovil
extends AnimatableBody2D

@export var size: Vector2 = Vector2(200, 32):
	set(value):
		size = value
		_actualizar()

@export var desplazamiento: Vector2 = Vector2(0, -200)
@export var duracion: float = 2.0
@export var pausa_extremos: float = 0.5
@export var en_bucle: bool = true

var _pos_inicial: Vector2
var _desplazada: bool = false
var _tween: Tween


func _ready() -> void:
	_actualizar()
	_pos_inicial = position

	# En el editor la plataforma no se mueve
	if Engine.is_editor_hint():
		return

	if en_bucle:
		_iniciar_bucle()


func _iniciar_bucle() -> void:
	var dur: float = maxf(duracion, 0.1)

	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.set_loops()

	# Va hacia el extremo
	_tween.tween_property(self, "position", _pos_inicial + desplazamiento, dur) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_IN_OUT)
	if pausa_extremos > 0:
		_tween.tween_interval(pausa_extremos)

	# Y vuelve al punto de partida
	_tween.tween_property(self, "position", _pos_inicial, dur) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_IN_OUT)
	if pausa_extremos > 0:
		_tween.tween_interval(pausa_extremos)


# Para usarla con una palanca (cuando en_bucle está apagado)
func alternar() -> void:
	if en_bucle:
		return

	_desplazada = not _desplazada
	var destino: Vector2 = _pos_inicial + desplazamiento if _desplazada else _pos_inicial

	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_property(self, "position", destino, maxf(duracion, 0.1)) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_IN_OUT)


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
