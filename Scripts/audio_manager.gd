extends Node2D

var music_player: AudioStreamPlayer
var sfx_scale: float 
var base_sfx_scale: float

@onready var bgm:Array = [
	preload("res://Audio/BGM/Funni thing.mp3")
]
@onready var sound_effect: Array = [
	preload("res://Audio/Sound Effects/Pickup.wav"),
	preload("res://Audio/Sound Effects/Click.wav"),
	preload("res://Audio/Sound Effects/Rotate.wav"),
	preload("res://Audio/Sound Effects/Score Up.wav")
]

enum SFX {
	PICKUP,
	CLICK,
	ROTATE,
	SCORE
}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	base_sfx_scale = music_player.pitch_scale

func play_sfx(stream: SFX) -> void:
	var player = AudioStreamPlayer.new()

	player.stream = sound_effect[stream] 
	var base_pitch = player.pitch_scale
	if stream == SFX.SCORE:
		player.pitch_scale = sfx_scale
	else:
		player.pitch_scale = randf_range(base_pitch - 0.5, base_pitch + 0.5)
	player.volume_db = 0.0
	player.bus = "SFX"

	add_child(player)

	player.finished.connect(player.queue_free)
	player.play()
