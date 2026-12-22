extends Node2D

const PL = preload("planta.gd")
const ART = preload("arte.gd")
const HUD = preload("painel.gd")
const GUARDA = preload("res://Cenas/Atores/Guarda.tscn")
const SAVE := "user://umbraterra_v2.cfg"
@onready var lyra := $Lyra
var sala := 0
var local: Node2D
var camera := Camera2D.new()
var hud := HUD.new()
var rotas := {}
var caixa: Sprite2D
var cabine: Sprite2D
var chefe: CharacterBody2D
var local_itens := {}
var flags := {}
var guia := ""
var aviso := ""
var perto := ""
var tempo := 0.0
var viajando := false
var fim := false
var ponto := PL.INICIO
var ativo := ""
var retorno := 0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	lyra.process_mode = PROCESS_MODE_PAUSABLE
	lyra.add_child(camera)
	camera.position = Vector2(0,-52)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8
	camera.limit_left = 0
	camera.limit_top = 0
	var camada := CanvasLayer.new()
	add_child(camada)
	camada.add_child(hud)
	hud.jogo = self
	camera.zoom = Vector2.ONE * 0.85
	lyra.z_index = 3
	lyra.impacto.connect(faisca)
	lyra.morreu.connect(func(): get_tree().paused = true)
	var cfg := ConfigFile.new()
	if cfg.load(SAVE)==OK:
		flags = cfg.get_value("prisao","itens",{})
		retorno = clampi(cfg.get_value("prisao","area",0),0,2)
		ponto = cfg.get_value("prisao","ponto",ponto)
	entrar(retorno,ponto)

func salvar(pos: Vector2) -> void:
	ponto = pos
	retorno = sala
	var cfg := ConfigFile.new()
	cfg.set_value("prisao","itens",flags)
	cfg.set_value("prisao","area",sala)
	cfg.set_value("prisao","ponto",ponto)
	cfg.save(SAVE)

func faisca(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.z_index = 5
	p.amount = 16
	p.one_shot = true
	p.explosiveness = 1
	p.lifetime = 0.32
	p.spread = 180
	p.initial_velocity_min = 60
	p.initial_velocity_max = 220
	p.color = Color("ffcf83")
	p.scale_amount_min = 3
	local.add_child(p)
	p.finished.connect(p.queue_free)

func objeto(tex: Texture2D,r: Rect2,x: float,y: float,w: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.region_enabled = true
	s.region_rect = r
	s.scale = Vector2.ONE*w/r.size.x
	s.offset.y = -r.size.y/2
	s.position = Vector2(x,y)
	local.add_child(s)
	return s

func entrar(id: int,pos: Vector2) -> void:
	if local:
		remove_child(local)
		local.queue_free()
	sala = id
	viajando = false
	lyra.set_physics_process(true)
	lyra.largura_sala = PL.TAM[sala].x
	lyra.position = pos
	lyra.velocity = Vector2.ZERO
	lyra.trava = 0
	lyra.vida_max = 5 if flags.has("reliquia") else 4
	lyra.vida = lyra.vida_max
	lyra.desbloqueado = flags.has("arma")
	lyra.martelo = lyra.desbloqueado
	lyra.animar("idle")
	camera.limit_right = PL.TAM[sala].x
	camera.limit_bottom = PL.TAM[sala].y
	camera.reset_smoothing()
	local = ART.new()
	local.sala = sala
	local.process_mode = PROCESS_MODE_PAUSABLE
	add_child(local)
	lyra.impulso = 680.0 if sala==0 else 500.0
	camera.force_update_scroll()
	var chao := StaticBody2D.new()
	local.add_child(chao)
	for p in PL.PISOS[sala]:
		var forma := CollisionShape2D.new()
		forma.shape = RectangleShape2D.new()
		forma.shape.size = Vector2(p[2],26)
		forma.position = Vector2(p[0]+p[2]*0.5,p[1]+13)
		forma.one_way_collision = sala==0
		chao.add_child(forma)
		if sala>0:
			for lado in [0,1]:
				var parede := CollisionShape2D.new()
				parede.shape = RectangleShape2D.new()
				parede.shape.size = Vector2(22,p[3])
				parede.position = Vector2(p[0]+(p[2]+22)*lado-11,p[1]-p[3]*0.5)
				chao.add_child(parede)
			var teto := CollisionShape2D.new()
			teto.shape = forma.shape
			teto.position = forma.position - Vector2(0,p[3]+26)
			chao.add_child(teto)
	for p in PL.GUARDAS[sala]:
		var boss: bool = sala==1 and p[0]==3450
		if boss and flags.has("chave"):
			continue
		var g := GUARDA.instantiate()
		g.largura_sala = PL.TAM[sala].x
		g.position = Vector2(p[0],p[1])
		g.limites = Vector2(p[0]-125,p[0]+125)
		g.alvo = lyra
		g.impacto.connect(faisca)
		if boss:
			g.chefe = true
			g.vida_max = 7
			g.modulate = Color("ffada4")
			g.scale = Vector2.ONE*1.24
			chefe = g
			g.morreu.connect(chave)
		local.add_child(g)
	local_itens.clear()
	tempo = 0.0
	if sala==0:
		cabine = objeto(ART.ELEV,Rect2(378,6,278,371),1104,728,165)
		local_itens = {"Usar elevador":PL.CABINE,"Chamar elevador":Vector2(1104,1040),"Ouvir o prisioneiro":Vector2(670,709),"Examinar túnel":Vector2(1850,708)}
	elif sala==1:
		local_itens = {"Voltar às celas":Vector2(640,1139),"Abrir saída":Vector2(141,307),"Entrar nos aposentos":Vector2(3390,1162),"Descansar":Vector2(3360,1717)}
		if not flags.has("arma"):
			objeto(ART.POSTO,Rect2(1048,799,212,184),1800,1714,90)
			local_itens["Abrir arsenal"] = Vector2(1800,1714)
		if not flags.has("segredo"):
			caixa = objeto(ART.ROCHA,Rect2(1161,745,195,170),3560,2149,164)
			local_itens["Romper a rocha"] = Vector2(3560,2149)
	else:
		local_itens = {"Voltar às galerias":Vector2(145,923),"Ler o arquivo":Vector2(1430,430),"Descansar":Vector2(2200,923),"Atalho para a cozinha":Vector2(2020,1280)}
		if not flags.has("reliquia"):
			local_itens["Abrir baú"] = Vector2(2380,430)
	rotas.clear()
	for r in PL.ROTAS[sala]:
		local_itens[r[0]] = r[1]
		local_itens[r[2]] = r[3]
		rotas[r[0]] = r[3]
		rotas[r[2]] = r[1]
	salvar(pos)
	camera.reset_smoothing()

func chave() -> void:
	flags.chave = true
	salvar(ponto)
	informar("Chave do carcereiro obtida  •  Volte ao elevador")

func informar(txt: String) -> void:
	aviso = txt
	tempo = 3.3

func subir(baixo: bool) -> void:
	viajando = true
	lyra.set_physics_process(false)
	lyra.animar("idle")
	if baixo:
		cabine.position.y = 1040
	lyra.position = cabine.position
	var t := create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(cabine,"position:y",162.0,2.6)
	t.parallel().tween_property(lyra,"position:y",162.0,2.6)
	await t.finished
	entrar(1,Vector2(215,1139))

func usar() -> void:
	if rotas.has(ativo):
		var alvo: Vector2 = rotas[ativo]
		lyra.velocity = Vector2.ZERO
		if alvo.x == local_itens[ativo].x and alvo.x in [215.0,1520.0,3165.0,708.0,1595.0]:
			viajando = true
			lyra.set_physics_process(false)
			lyra.animar("idle")
			lyra.position = local_itens[ativo]
			await create_tween().tween_property(lyra,"position",alvo,0.85).finished
			lyra.set_physics_process(true)
			viajando = false
		else:
			lyra.position = alvo
			camera.reset_smoothing()
		if ativo=="Examinar passagem":
			lyra.vida = lyra.vida_max
			informar("Passagem secreta  •  Vida recuperada")
		return
	match ativo:
		"Usar elevador","Chamar elevador": subir(ativo=="Chamar elevador")
		"Voltar às celas": entrar(0,PL.CABINE)
		"Entrar nos aposentos": entrar(2,Vector2(145,923))
		"Voltar às galerias": entrar(1,Vector2(3390,1162))
		"Atalho para a cozinha": entrar(1,Vector2(2900,1717))
		"Ouvir o prisioneiro": informar("A cabine sobe sem chave. A última grade obedece ao carcereiro.")
		"Examinar túnel": informar("Desabamento. A única saída é a cabine.")
		"Ler o arquivo": informar("A chave está no armazém. O comandante esconde uma relíquia a leste.")
		"Descansar":
			lyra.vida = lyra.vida_max
			salvar(local_itens[ativo])
			informar("Vida restaurada  •  Progresso salvo")
		"Abrir arsenal":
			flags.arma = true
			lyra.desbloqueado = true
			lyra.martelo = true
			informar("Martelo equipado  •  L alterna as armas")
			local_itens.erase(ativo)
			salvar(ponto)
		"Romper a rocha":
			if not lyra.martelo:
				informar("Procure o martelo no posto de guarda")
			else:
				flags.segredo = true
				faisca(caixa.position-Vector2(0,65))
				caixa.queue_free()
				local_itens.erase(ativo)
				lyra.vida = lyra.vida_max
				salvar(ponto)
				informar("Fonte oculta  •  Vida recuperada")
		"Abrir baú":
			flags.reliquia = true
			lyra.vida_max = 5
			lyra.vida = 5
			local_itens.erase(ativo)
			salvar(ponto)
			informar("Relíquia do comandante  •  +1 de vida")
		"Abrir saída":
			if flags.has("chave"):
				fim = true
				get_tree().paused = true
			else:
				informar("Trancada  •  Encontre o carcereiro no armazém")

func _process(dt: float) -> void:
	if sala==0 and lyra.position.y>1150:
		lyra.velocity = Vector2.ZERO
		lyra.position = Vector2(1104,1040)
		informar("E   •   Chamar elevador")
	hud.queue_redraw()
	if viajando:
		guia = "Subindo para as galerias" if sala==0 else "Em trânsito"
		perto = ""
		return
	if Input.is_action_just_pressed("reiniciar"):
		if fim:
			flags.clear()
			retorno = 0
			ponto = PL.INICIO
		fim = false
		hud.mapa = false
		hud.pausa = false
		get_tree().paused = false
		entrar(retorno,ponto)
		return
	if fim or lyra.vida==0:
		return
	if Input.is_action_just_pressed("mapa"):
		hud.mapa = not hud.mapa
		hud.pausa = false
	elif Input.is_action_just_pressed("pausa"):
		hud.pausa = not hud.pausa and not hud.mapa
		hud.mapa = false
	get_tree().paused = hud.mapa or hud.pausa
	if get_tree().paused:
		return
	tempo -= dt
	ativo = ""
	var distancia := 99.0
	for k in local_itens:
		var d: float = lyra.position.distance_to(local_itens[k])
		if d < distancia:
			distancia = d
			ativo = k
	perto = "E   •   "+ativo if ativo else ""
	guia = ["Salte até a cabine central  •  Segure Espaço para saltar mais longe","Siga pelo corredor à direita para chegar ao armazém","Explore a biblioteca e o quarto do comandante"][sala]
	if sala==1:
		if flags.has("chave"):
			guia = "Volte ao corredor e suba à saída no lado esquerdo"
		elif is_instance_valid(chefe) and chefe.position.distance_to(lyra.position)<580:
			guia = "Carcereiro   /   %d de 7"%chefe.vida
	if sala==0 and lyra.position.y>993 and not ativo:
		guia = "Chame a cabine sob as correntes no centro do poço"
	if sala==2 and lyra.position.y<450:
		guia = "Biblioteca  •  Há uma passagem atrás da estante oeste"
	if ativo and Input.is_action_just_pressed("usar"):
		usar()
