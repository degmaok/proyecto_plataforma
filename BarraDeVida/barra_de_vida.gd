class_name BarraDeVida
extends CanvasLayer

@export var personaje_path: NodePath
@export var texture_progress_bar_path: NodePath

var _personaje: Personaje
var _barra_de_vida: TextureProgressBar


func _ready() -> void:
	if not texture_progress_bar_path.is_empty():
		_barra_de_vida = get_node_or_null(texture_progress_bar_path) as TextureProgressBar

	if not personaje_path.is_empty():
		_personaje = get_node_or_null(personaje_path) as Personaje

	if _barra_de_vida == null:
		push_warning("BarraDeVida: texture_progress_bar_path is not assigned or invalid.")
		return

	if _personaje == null:
		push_warning("BarraDeVida: personaje_path is not assigned or invalid.")
		return

	_personaje.cambio_salud.connect(_en_cambio_salud)
	_personaje.murio.connect(_en_muerte_personaje)

	_en_cambio_salud(_personaje.salud_actual, _personaje.salud_maxima)


func _exit_tree() -> void:
	if is_instance_valid(_personaje):
		if _personaje.cambio_salud.is_connected(_en_cambio_salud):
			_personaje.cambio_salud.disconnect(_en_cambio_salud)
		if _personaje.murio.is_connected(_en_muerte_personaje):
			_personaje.murio.disconnect(_en_muerte_personaje)


func _en_cambio_salud(salud_actual: int, salud_maxima: int) -> void:
	print("EnCambioSalud: %d/%d" % [salud_actual, salud_maxima])
	_barra_de_vida.min_value = 0
	_barra_de_vida.max_value = salud_maxima
	_barra_de_vida.value = salud_actual


func _en_muerte_personaje() -> void:
	_barra_de_vida.value = 0
