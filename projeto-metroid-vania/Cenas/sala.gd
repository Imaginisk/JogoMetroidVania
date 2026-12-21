extends Node2D

@onready var lyra: CharacterBody2D = $Lyra
@onready var guarda: Area2D = $Guarda
@onready var inicio := lyra.position
var sentido := -1
var tempo := 0.0

func _ready() -> void:
	guarda.body_entered.connect(_contato)

func _physics_process(delta: float) -> void:
	tempo += delta
	lyra.position.x = clampf(lyra.position.x, 42, 1110)
	var sprite: Sprite2D = $Lyra/Sprite
	if lyra.velocity.x:
		sprite.flip_h = lyra.velocity.x < 0
		sprite.frame = 8 + int(tempo * 12) % 8
	else:
		sprite.frame = int(tempo * 6) % 8
	if not lyra.is_on_floor():
		sprite.frame = 8 if lyra.velocity.y < 0 else 12
	if guarda.visible:
		guarda.position.x += sentido * 92 * delta
		if guarda.position.x <= 330 or guarda.position.x >= 820:
			sentido *= -1
		$Guarda/Sprite.flip_h = sentido < 0
		$Guarda/Sprite.frame = int(tempo * 9) % 8

func _contato(corpo: Node2D) -> void:
	if corpo != lyra:
		return
	if lyra.velocity.y > 0 and lyra.position.y <= guarda.position.y - 70:
		guarda.hide()
		$Objetivo.text = "Sala liberada!   •   R para jogar de novo"
		guarda.set_deferred("monitoring", false)
		lyra.velocity.y = -380
	else:
		lyra.position = inicio
		lyra.velocity = Vector2.ZERO

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		get_tree().reload_current_scene()
