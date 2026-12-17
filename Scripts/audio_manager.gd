extends Node2D

var music_player: AudioStreamPlayer

@onready var bgm:Array = [
	preload("res://Audio/Sound Effects/Pickup.wav")
]
@onready var sound_effect: Array = [
	preload("res://Audio/Sound Effects/Pickup.wav"),
	preload("res://Audio/Sound Effects/Click.wav"),
	preload("res://Audio/Sound Effects/Rotate.wav")
]

enum SFX {
	PICKUP,
	CLICK,
	ROTATE
}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)

func play_sfx(stream: SFX) -> void:
	var player = AudioStreamPlayer.new()

	player.stream = sound_effect[stream] 
	var base_pitch = player.pitch_scale
	player.pitch_scale = randf_range(base_pitch - 0.5, base_pitch + 0.5)
	player.volume_db = 0.0
	player.bus = "SFX"

	add_child(player)

	player.finished.connect(player.queue_free)
	player.play()
