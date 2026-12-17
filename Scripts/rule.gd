extends Node2D


@export var label: Label
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameManager.rules_updated.connect(update_label)
	update_label()

func update_label() -> void:
	if not label:
		return
	label.text = "\n".join(GameManager.generated_rules)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
