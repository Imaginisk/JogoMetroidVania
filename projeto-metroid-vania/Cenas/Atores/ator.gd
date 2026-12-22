extends CharacterBody2D

signal morreu
signal impacto(ponto: Vector2)
@export var vida_max: int = 3
@onready var vida := vida_max
@onready var sprite: AnimatedSprite2D = $Sprite
var largura_sala := 1152.0
var lado := 1
var invulneravel := 0.0
var trava := 0.0
var acertou := false
var estado := "idle"

func animar(nome: String, duracao := 0.0) -> void:
	if duracao > 0:
		trava = duracao
		acertou = false
		sprite.stop()
	estado = nome
	sprite.play(nome)
	sprite.flip_h = lado < 0
	$Ataque.position = Vector2(53 * lado, -40)

func atingir(forca: int) -> void:
	if acertou:
		return
	for area in $Ataque.get_overlapping_areas():
		if area.get_parent().dano(forca, lado):
			acertou = true
			break

func dano(valor: int, direcao: int) -> bool:
	if invulneravel > 0 or vida <= 0:
		return false
	vida = maxi(0, vida - valor)
	velocity.x = direcao * 245
	invulneravel = 0.32 if sprite.sprite_frames.has_animation("hurt") else 1.1
	impacto.emit(global_position + Vector2.UP * 45)
	if vida == 0:
		morreu.emit()
	elif sprite.sprite_frames.has_animation("hurt"):
		animar("hurt", 0.23)
	else:
		animar("land", 0.16)
	return true

func atualizar(dt: float) -> void:
	trava = maxf(0, trava - dt)
	invulneravel = maxf(0, invulneravel - dt)
	sprite.modulate = Color(2,0.45,0.5) if invulneravel > 0 and estado != "roll" and int(invulneravel*14)%2 else Color.WHITE
	if not is_on_floor():
		velocity += get_gravity()*dt

func mover() -> void:
	move_and_slide()
	position.x = clampf(position.x, 32, largura_sala - 32)
