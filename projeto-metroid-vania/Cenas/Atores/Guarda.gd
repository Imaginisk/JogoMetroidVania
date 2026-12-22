extends "res://Cenas/Atores/ator.gd"

@export var limites := Vector2(330,820)
@export var alcance := 290.0
var alvo: CharacterBody2D
var chefe := false
var alerta := false
var espera := 0.0

func _ready() -> void:
	lado = -1
	morreu.connect(func():
		animar("death")
		$Alvo.set_deferred("monitorable",false)
		set_physics_process(false)
	)

func _physics_process(dt: float) -> void:
	atualizar(dt)
	espera -= dt
	var distancia := alvo.position-position if alvo else Vector2.INF
	if alvo and absf(distancia.x)<36 and distancia.y <= -64 and distancia.y >= -103 and alvo.velocity.y>0:
		invulneravel = 0
		dano(1 if chefe else vida,1)
		alvo.velocity.y = -380
		return
	if alvo and absf(distancia.x)<33 and absf(distancia.y)<62 and estado != "hurt":
		alvo.dano(1,1 if distancia.x > 0 else -1)
	if trava > 0:
		velocity.x = move_toward(velocity.x,0,880*dt)
		if estado == "slash" and sprite.frame in [3,4]:
			atingir(1)
	elif distancia.length() < alcance and absf(distancia.y)<110:
		lado = 1 if distancia.x>0 else -1
		velocity.x = 0
		if not alerta:
			alerta = true
			animar("alert",0.4)
		elif absf(distancia.x)>68:
			animar("run")
			velocity.x = lado*154
		elif espera <= 0:
			animar("slash",0.74)
			espera = 1.2
		else:
			animar("idle")
	else:
		alerta = false
		if position.x <= limites.x:
			lado = 1
		elif position.x >= limites.y:
			lado = -1
		animar("walk")
		velocity.x = lado*92
	var pe := global_position + Vector2(lado*24,-8)
	var raio := PhysicsRayQueryParameters2D.create(pe,pe+Vector2.DOWN*30,1)
	if is_on_floor() and (is_on_wall() or get_world_2d().direct_space_state.intersect_ray(raio).is_empty()):
		lado *= -1
		velocity.x = 0
	mover()

func _process(_dt: float) -> void:
	if sprite.animation == &"death" or sprite.animation == &"hurt":
		sprite.position.y = -38
	elif sprite.animation == &"alert" or sprite.animation == &"idle":
		sprite.position.y = -43
	else:
		sprite.position.y = -46
	var ajuste := -6 if sprite.frame == 4 else (6 if sprite.frame == 5 else 0)
	sprite.position.x = ajuste * lado if estado == "slash" else 0
