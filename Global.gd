extends Node

var dinheiro: int = 0
var combo: int = 0
var ultimo_objeto_atingido: RigidBody3D = null

func adicionar_dinheiro(valor: int):
	dinheiro += valor

func atualizar_combo_display(valor: int):
	combo = valor

func resetar_combo_display(objeto: RigidBody3D):
	if objeto == ultimo_objeto_atingido:
		combo = 0
