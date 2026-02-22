extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var forca_empurrao: float = 0.001

@onready var camera = $Camera3D

@export var forca_vertical: float = 8.0
@export var forca_horizontal: float = 0.2
@export var forca_rotacional: float = 0.2
@export var alcance_tiro: float = 50.0

@export var cooldown_tiro: float = 1.3  # segundos entre cada tiro
var pode_atirar: bool = true

var dinheiro: int = 0

var combo: int = 0
var maxcombo: int = 0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

	for i in get_slide_collision_count():
		var colisao = get_slide_collision(i)
		var objeto = colisao.get_collider()
		if objeto is RigidBody3D:
			var direcao_empurrao = -colisao.get_normal()
			direcao_empurrao.y = 0.0
			objeto.apply_impulse(direcao_empurrao * forca_empurrao)

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and pode_atirar:
			atirar()

func atirar():
	pode_atirar = false
	
	var espaco = get_world_3d().direct_space_state
	
	var origem = camera.global_position
	var direcao = -camera.global_basis.z
	var destino = origem + direcao * alcance_tiro
	
	var query = PhysicsRayQueryParameters3D.create(origem, destino)
	query.exclude = [self]
	
	var resultado = espaco.intersect_ray(query)
	
	if not resultado.is_empty():
		var objeto_atingido = resultado.collider
		
		if objeto_atingido.is_in_group("atingivel"):
			var ponto_impacto = resultado.position
			var centro_objeto = objeto_atingido.global_position
	
			var desvio_horizontal = ponto_impacto - centro_objeto
			desvio_horizontal.y = 0.0
	
			var direcao_horizontal = Vector3.ZERO
			if desvio_horizontal.length() > 0.001:
				direcao_horizontal = desvio_horizontal.normalized()
	
			objeto_atingido.receber_tiro(forca_vertical, forca_horizontal, forca_rotacional, direcao_horizontal)
			
			var impulso = Vector3.ZERO
			impulso += Vector3.UP * forca_vertical
			impulso += direcao_horizontal * forca_horizontal
			
			objeto_atingido.apply_impulse(impulso)
			
			var torque = Vector3(
				randf_range(-1.0, 1.0),
				randf_range(-1.0, 1.0),
				randf_range(-1.0, 1.0)
			).normalized() * forca_rotacional
			
			objeto_atingido.apply_torque_impulse(torque)

			Global.adicionar_dinheiro(1)
			print("Dinheiro: $", Global.dinheiro)
	
	# Inicia o cooldown independente de ter acertado ou não
	await get_tree().create_timer(cooldown_tiro).timeout
	pode_atirar = true
