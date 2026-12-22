extends Node
const FX = {"sino":preload("res://assets/audio/sino.wav"),"aco":preload("res://assets/audio/aco.wav"),"vento":preload("res://assets/audio/vento.wav")}
var musica := AudioStreamPlayer.new()

func _ready() -> void:
	musica.stream = preload("res://assets/audio/abismo.wav")
	musica.volume_db = -5
	add_child(musica)
	musica.finished.connect(musica.play)
	if DisplayServer.get_name() != "headless":
		musica.play()

func tocar(nome: String, tom := 1.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var voz := AudioStreamPlayer.new()
	voz.stream = FX[nome]
	voz.pitch_scale = tom
	voz.volume_db = -9
	add_child(voz)
	voz.finished.connect(voz.queue_free)
	voz.play()
