class_name Personaje
extends CharacterBody2D

signal cambio_salud(actual: int, maxima: int)
signal murio

@export var speed: float = 250.0
@export var jump_velocity: float = -450.0
@export var gravity: float = 1200.0
@export var max_jumps: int = 2
@export var bala_scene: PackedScene

@export var dash_speed: float = 600.0
@export var dash_time: float = 0.15
@export var dash_cooldown: float = 0.5

@export var salud_maxima: int = 100
@export var salud_actual: int
@export var danio: int = 1
@export var ataque_inicio: float = 0.08
@export var ataque_activo: float = 0.10
@export var ataque_recuperacion: float = 0.15
@export var ataque_cooldown: float = 0.10
@export var ataque_movimiento: float = 0.3
@export var hitbox_offset: float = 30.0

# Agacharse
@export var textura_agachado: Texture2D
@export var altura_agachado: float = 28.0
@export var velocidad_agachado: float = 0.4
@export var ajuste_sprite_agachado: float = 0.0

enum Fase { NINGUNA, INICIO, ACTIVA, RECUPERACION }

var _jumps_left: int = 0
var _facing: float = 1.0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0

var _hitbox: Area2D
var _fase: Fase = Fase.NINGUNA
var _fase_timer: float = 0.0
var _ataque_cooldown_timer: float = 0.0
var _golpeados: Array[Node] = []

# Agacharse
var _agachado: bool = false
var _col: CollisionShape2D
var _forma: RectangleShape2D
var _sprite: Sprite2D
var _textura_parado: Texture2D
var _techo: Area2D
var _altura_parado: float
var _col_y_parado: float
var _fondo_parado: float

# Reaparición
var punto_reaparicion: Vector2
var _esta_muerto: bool = false # Bloquea interacciones extra mientras cae

var is_dashing: bool:
	get:
		return _dash_timer > 0


func _ready() -> void:
	punto_reaparicion = global_position

	_hitbox = $Hitbox
	_hitbox.monitoring = false
	_hitbox.visible = false

	# Medidas de pie y sensor de techo
	_col = $CollisionShape2D
	_forma = _col.shape.duplicate() as RectangleShape2D
	_col.shape = _forma
	_altura_parado = _forma.size.y
	_col_y_parado = _col.position.y

	_sprite = $Sprite2D
	_textura_parado = _sprite.texture
	_fondo_parado = _sprite.position.y + _fondo_relativo(_textura_parado)

	var pies: float = _col_y_parado + _altura_parado / 2.0
	_techo = Area2D.new()
	_techo.collision_layer = 0
	var techo_col := CollisionShape2D.new()
	var techo_forma := RectangleShape2D.new()
	techo_forma.size = Vector2(_forma.size.x - 4, _altura_parado - altura_agachado)
	techo_col.shape = techo_forma
	techo_col.position = Vector2(0, pies - (_altura_parado + altura_agachado) / 2.0)
	_techo.add_child(techo_col)
	add_child(_techo)

	salud_actual = salud_maxima
	cambio_salud.emit(salud_actual, salud_maxima)


func _physics_process(delta: float) -> void:
	# Si el personaje está muriendo y esperando el respawn, solo aplicamos gravedad y anulamos el input
	if _esta_muerto:
		var dead_velocity: Vector2 = velocity
		dead_velocity.y += gravity * delta
		velocity = dead_velocity
		move_and_slide()
		return

	var vel: Vector2 = velocity
	_dash_cooldown_timer -= delta
	_ataque_cooldown_timer -= delta

	if is_on_floor():
		_jumps_left = max_jumps

	_actualizar_agachado()

	# Dirección (no cambia mientras atacás)
	var dir: float = Input.get_axis("move_left", "move_right")
	if dir != 0 and _fase == Fase.NINGUNA:
		_facing = signf(dir)

	_sprite.flip_h = _facing < 0

	# Iniciar ataque
	if Input.is_action_just_pressed("attack") and _fase == Fase.NINGUNA \
			and _dash_timer <= 0 and _ataque_cooldown_timer <= 0 and not _agachado:
		_iniciar_ataque()

	# Iniciar dash
	if Input.is_action_just_pressed("dash") and _fase == Fase.NINGUNA \
			and _dash_cooldown_timer <= 0 and _dash_timer <= 0 and not _agachado:
		_dash_timer = dash_time
		_dash_cooldown_timer = dash_cooldown

	if _dash_timer > 0:
		_dash_timer -= delta
		vel.x = _facing * dash_speed
		vel.y = 0
	else:
		if not is_on_floor():
			vel.y += gravity * delta

		if Input.is_action_just_pressed("jump") and _jumps_left > 0 and not _agachado:
			vel.y = jump_velocity
			_jumps_left -= 1

		var mult: float = 1.0 if _fase == Fase.NINGUNA else ataque_movimiento
		if _agachado:
			mult = velocidad_agachado
		vel.x = dir * speed * mult

	velocity = vel
	move_and_slide()

	_actualizar_ataque(delta)

	# Disparo
	if Input.is_action_just_pressed("shoot") and _dash_timer <= 0:
		_disparar()


# ---------- REAPARICIÓN ----------

func reaparecer() -> void:
	# Si ya está muerto, ignoramos múltiples choques con la zona de muerte
	if _esta_muerto:
		return

	_esta_muerto = true

	# Tiempo de espera para mejorar el Game Feel (1 segundo)
	await get_tree().create_timer(1.0).timeout

	# Pasó el tiempo, ejecutamos el respawn delegando al motor de físicas
	_ejecutar_reaparicion.call_deferred()


func _ejecutar_reaparicion() -> void:
	global_position = punto_reaparicion
	velocity = Vector2.ZERO
	_dash_timer = 0.0

	# Lo revivimos para devolverle el control
	_esta_muerto = false

	# Evita que la cámara intente interpolar el viaje desde el vacío hasta el spawn
	var camara := get_node_or_null("Camera2D") as Camera2D
	if camara != null:
		camara.reset_smoothing()


# ---------- AGACHARSE ----------

func _actualizar_agachado() -> void:
	var quiere: bool = Input.is_action_pressed("crouch") and is_on_floor() \
			and _dash_timer <= 0 and _fase == Fase.NINGUNA

	if quiere and not _agachado:
		_set_agachado(true)
	elif not quiere and _agachado and not _hay_techo():
		_set_agachado(false)


func _hay_techo() -> bool:
	for body in _techo.get_overlapping_bodies():
		if body != self:
			return true
	return false


func _set_agachado(valor: bool) -> void:
	_agachado = valor

	var h: float = altura_agachado if valor else _altura_parado
	var pies: float = _col_y_parado + _altura_parado / 2.0

	_forma.size = Vector2(_forma.size.x, h)
	_col.position = Vector2(_col.position.x, pies - h / 2.0)

	var tex: Texture2D = textura_agachado if (valor and textura_agachado != null) else _textura_parado
	_sprite.texture = tex

	var ajuste: float = ajuste_sprite_agachado if valor else 0.0
	_sprite.position = Vector2(_sprite.position.x, _fondo_parado - _fondo_relativo(tex) + ajuste)


func _fondo_relativo(tex: Texture2D) -> float:
	var h: float = tex.get_height()
	var centro: float = h / 2.0 if _sprite.centered else h
	return (_sprite.offset.y + centro) * _sprite.scale.y


# ---------- ATAQUE CUERPO A CUERPO ----------

func _iniciar_ataque() -> void:
	_fase = Fase.INICIO
	_fase_timer = ataque_inicio
	_golpeados.clear()
	_hitbox.position = Vector2(_facing * hitbox_offset, 0)


func _actualizar_ataque(delta: float) -> void:
	if _fase == Fase.NINGUNA:
		return
	_fase_timer -= delta

	match _fase:
		Fase.INICIO:
			if _fase_timer <= 0:
				_fase = Fase.ACTIVA
				_fase_timer = ataque_activo
				_hitbox.monitoring = true
				_hitbox.visible = true

		Fase.ACTIVA:
			_aplicar_golpes()
			if _fase_timer <= 0:
				_fase = Fase.RECUPERACION
				_fase_timer = ataque_recuperacion
				_hitbox.monitoring = false
				_hitbox.visible = false

		Fase.RECUPERACION:
			if _fase_timer <= 0:
				_fase = Fase.NINGUNA
				_ataque_cooldown_timer = ataque_cooldown


func _aplicar_golpes() -> void:
	for body in _hitbox.get_overlapping_bodies():
		_golpear(body)

	for area in _hitbox.get_overlapping_areas():
		_golpear(area)


func _golpear(objetivo: Node) -> void:
	if objetivo.has_method("recibir_golpe") and not _golpeados.has(objetivo):
		_golpeados.append(objetivo)
		objetivo.recibir_golpe(danio, _facing)


# ---------- DISPARO ----------

func _disparar() -> void:
	toma_danio(10)
	print("Disparar")
	if bala_scene == null:
		push_error("bala_scene está vacío")
		return

	var nodo: Node = bala_scene.instantiate()
	var bala := nodo as Bala
	if bala == null:
		push_error("La raíz de Bala.tscn no tiene el script bala.gd")
		nodo.queue_free()
		return

	get_parent().add_child(bala)
	bala.global_position = global_position + Vector2(_facing * 30, 6 if _agachado else -4)
	bala.direction = _facing


# ---------- VIDA ----------

func toma_danio(cantidad: int) -> void:
	print("TomaDanio")
	if cantidad <= 0 or salud_actual <= 0:
		return

	salud_actual = clampi(salud_actual - cantidad, 0, salud_maxima)
	cambio_salud.emit(salud_actual, salud_maxima)

	if salud_actual == 0:
		murio.emit()


func sanar(cantidad: int) -> void:
	if cantidad <= 0 or salud_actual <= 0:
		return

	salud_actual = clampi(salud_actual + cantidad, 0, salud_maxima)
	cambio_salud.emit(salud_actual, salud_maxima)
