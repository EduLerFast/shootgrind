extends CanvasLayer

@onready var label_dinheiro = $Label
@onready var label_combo = $LabelCombo  # ajusta o nome do teu label de combo

func _process(_delta):
	label_dinheiro.text = "$" + str(Global.dinheiro)
	if Global.combo > 0:
		label_combo.text = "x" + str(Global.combo)
	else:
		label_combo.text = ""
