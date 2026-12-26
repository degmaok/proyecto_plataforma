class_name Humanoide
extends CharacterBody2D

@export var speed: float = 150.0
@export var gravity: float = 1200.0

@export var salud_maxima: int = 10
@export var salud_actual: int
@export var danio: int = 5
@export var ataque_inicio: float = 0.08
@export var ataque_activo: float = 0.10
@export var ataque_recuperacion: float = 0.15
@export var ataque_cooldown: float = 0.10
@export var ataque_movimiento: float = 0.3
@export var hitbox_offset: float = 30.0

var _facing: float = 1.0
var _esta_muerto: bool = false

enum Fase { NINGUNA, INICIO, ACTIVA, RECUPERACION }

var _hitbox: Area2D
var _fase: Fase = Fase.NINGUNA
var _fase_timer: float = 0.0
var _ataque_cooldown_timer: float = 0.0
var _golpeados: Array[Node] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	# ToDo: animacion muerte, reemplazar este código
	if _esta_muerto:
		var dead_velocity: Vector2 = velocity
		dead_velocity.y += gravity * delta
		velocity = dead_velocity
		move_and_slide()
		return

	var vel: Vector2 = velocity
	_ataque_cooldown_timer -= delta



	velocity = vel
	move_and_slide()
