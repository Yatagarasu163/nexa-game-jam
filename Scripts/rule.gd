extends Node2D


@export var label: Label
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameManager.rules_updated.connect(update_label)
	label.text = ""
	update_label()

func update_label() -> void:
	if not label:
		return
	label.text = ""
	label.text = "- "
	label.text += "\n- ".join(GameManager.generated_rules)


