extends RigidBody3D

@export var mult_dinheiro: float = 0.5
@export var mult_forca_vertical: float = 1.0
@export var mult_forca_horizontal: float = 1.0
@export var mult_forca_rotacional: float = 1.0

var combo_local: int = 0
var tocando_chao: bool = false

func _ready():
	add_to_group("atingivel")
	body_entered.connect(_ao_colidir)
	body_exited.connect(_ao_sair)

func _ao_colidir(corpo):
	if corpo.is_in_group("chao"):
		if not tocando_chao:
			tocando_chao = true
			combo_local = 0
			Global.resetar_combo_display(self)

func _ao_sair(corpo):
	if corpo.is_in_group("chao"):
		tocando_chao = false

func receber_tiro(forca_vertical_base: float, forca_horizontal_base: float, forca_rotacional_base: float, direcao_horizontal: Vector3):
	tocando_chao = false
	combo_local += 1
	Global.ultimo_objeto_atingido = self
	Global.atualizar_combo_display(combo_local)
	
	var mult = 1.0 + (combo_local - 1) * mult_dinheiro
	var dinheiro_ganho = int(ceil(mult))
	Global.adicionar_dinheiro(dinheiro_ganho)
	
	var fator_forca = 1.0 + (combo_local - 1) * 0.15
	var fv = forca_vertical_base * fator_forca * mult_forca_vertical
	var fh = forca_horizontal_base * fator_forca * mult_forca_horizontal
	var fr = forca_rotacional_base * fator_forca * mult_forca_rotacional
	
	var impulso = Vector3.UP * fv + direcao_horizontal * fh
	apply_impulse(impulso)
	
	var torque = Vector3(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0)
	).normalized() * fr
	apply_torque_impulse(torque)
