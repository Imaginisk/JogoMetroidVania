extends "res://Cenas/Atores/ator.gd"

@export var velocidade := 300.0
@export var impulso := 560.0
@export var aceleracao := 1900.0
@export var tolerancia := 0.105
@export var antecipacao := 0.135
signal pulso(acao: String)
@export var impulso_aereo := false
@export var gravidade_extra := 0.0
var disparou := false
var voo := 0.0
var coyote := 0.0
var buffer := 0.0
var recarga := 0.0
var martelo := false
var desbloqueado := false
var pedido := 0.0
var combo := 0.0
var baixo := false

func _physics_process(dt: float) -> void:
	if vida == 0:
		return
	atualizar(dt)
	var eixo := Input.get_axis("esquerda","direita")
	var chao := is_on_floor()
	if chao:
		disparou = false
	elif gravidade_extra > 0:
		velocity.y = minf(1300,velocity.y+gravidade_extra*dt)
	if impulso_aereo and not chao and not disparou and trava<=0 and Input.is_action_just_pressed("rolar"):
		disparou = true
		voo = 0.16
		pulso.emit("dash")
	if voo>0 and trava<=0:
		voo -= dt
		animar("run")
		velocity = Vector2(1010*lado,0)
		mover()
		velocity.x = velocidade*lado
		return
	coyote = tolerancia if chao else coyote - dt
	buffer = antecipacao if Input.is_action_just_pressed("pular") else buffer - dt
	recarga -= dt
	combo -= dt
	pedido = 0.14 if Input.is_action_just_pressed("golpe") else pedido - dt
	if Input.is_action_just_released("pular") and velocity.y < -235:
		velocity.y = -235
	if trava <= 0:
		if eixo:
			lado = int(signf(eixo))
		if desbloqueado and Input.is_action_just_pressed("arma"):
			martelo = not martelo
		if buffer > 0 and coyote > 0:
			velocity.y = -impulso
			pulso.emit("pulo")
			coyote = 0
			buffer = 0
		if Input.is_action_just_pressed("rolar") and recarga <= 0 and chao:
			sprite.speed_scale = 1
			animar("roll",0.36)
			pulso.emit("roll")
			recarga = 0.87
			invulneravel = maxf(invulneravel,0.33)
		elif pedido > 0:
			pedido = 0
			pulso.emit("golpe")
			animar("hammer" if martelo else "slash",0.67 if martelo else 0.45)

			sprite.speed_scale = 1.0 if martelo or combo <= 0 else 1.25
			if sprite.speed_scale > 1:
				trava = 0.36
			combo = 0.8
		else:
			sprite.speed_scale = 1
			var agacha := Input.is_action_pressed("baixo") and chao
			var nome := "idle"
			if not chao or velocity.y < 0:
				nome = "up" if velocity.y < 0 else "fall"
			elif agacha:
				nome = "crawl" if eixo else "low"
			elif eixo:
				nome = "run" if absf(velocity.x)>205 else "walk"
			animar(nome)
			velocity.x = move_toward(velocity.x,eixo*(90 if agacha else velocidade),aceleracao*dt)
	if trava > 0:
		if estado == "roll":
			velocity.x = lado*velocidade*1.4
		else:
			velocity.x = move_toward(velocity.x,0,950*dt)
			if estado in ["slash","hammer"] and sprite.frame in [3,4,5]:
				atingir(3 if martelo else 1)
	var curto := estado in ["roll","low","crawl"]
	if curto != baixo:
		baixo = curto
		for forma in [$Forma,$Alvo/Forma]:
			forma.shape.size.y = 48 if baixo else 78
			forma.position.y = -forma.shape.size.y/2
	mover()
	if not chao and is_on_floor() and trava <= 0 and buffer <= 0:
		animar("land",0.065)
