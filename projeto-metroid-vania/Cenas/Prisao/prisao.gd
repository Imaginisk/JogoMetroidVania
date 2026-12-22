extends Node2D

const PL = preload("planta.gd")
const ART = preload("arte.gd")
const HUD = preload("painel.gd")
const GUARDA = preload("res://Cenas/Atores/Guarda.tscn")
const SAVE := "user://fosso.cfg"
@onready var lyra := $Lyra
var sala := 0
var local: Node2D
var camera := Camera2D.new()
var hud := HUD.new()
var fundo := Sprite2D.new()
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
var ponto := Vector2(232,960)
var ativo := ""
var retorno := 0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	lyra.process_mode = PROCESS_MODE_PAUSABLE
	lyra.add_child(camera)
	camera.position = Vector2(0,-100)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8
	camera.limit_left = 0
	camera.limit_top = 0
	var camada := CanvasLayer.new()
	add_child(camada)
	camada.add_child(hud)
	hud.jogo = self
	add_child(fundo)
	fundo.z_index = -8
	fundo.centered = false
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
	fundo.texture = preload("res://assets/backgrounds/underdark_parallax.png") if sala==1 else preload("res://assets/backgrounds/arcadas.png")
	fundo.modulate = [Color("8699b0"),Color("e5ebf2"),Color("d194b0")][sala]
	fundo.scale = Vector2.ONE*maxf(1.3,1420.0/fundo.texture.get_width())
	var chao := StaticBody2D.new()
	local.add_child(chao)
	for p in PL.PISOS[sala]:
		var forma := CollisionShape2D.new()
		forma.shape = RectangleShape2D.new()
		forma.shape.size = Vector2(p[2],26)
		forma.position = Vector2(p[0]+p[2]*0.5,p[1]+13)
		forma.one_way_collision = p != PL.PISOS[sala][0]
		chao.add_child(forma)
	for p in PL.GUARDAS[sala]:
		var boss: bool = sala==1 and p[0]==4220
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
		cabine = objeto(ART.ELEV,Rect2(378,6,278,371),1100,960,197)
		local_itens = {"Usar elevador":Vector2(1100,960),"Chamar elevador":Vector2(1100,1630),"Descansar":Vector2(1350,1630),"Ouvir o prisioneiro":Vector2(765,960)}
	elif sala==1:
		local_itens = {"Voltar às celas":Vector2(167,840),"Abrir saída":Vector2(504,840),"Entrar nos aposentos":Vector2(3170,844),"Descansar":Vector2(4220,1080)}
		if not flags.has("arma"):
			objeto(ART.POSTO,Rect2(1048,799,212,184),2170,1080,90)
			local_itens["Abrir arsenal"] = Vector2(2170,1080)
		if not flags.has("segredo"):
			caixa = objeto(ART.ROCHA,Rect2(1161,745,195,170),4490,1320,164)
			local_itens["Romper a rocha"] = Vector2(4490,1320)
	else:
		local_itens = {"Examinar estante":Vector2(1840,390),"Voltar pelo duto":Vector2(745,390),"Voltar às galerias":Vector2(140,864),"Ler o arquivo":Vector2(2220,390),"Descansar":Vector2(3350,864),"Atalho para a cozinha":Vector2(3550,1350)}
		objeto(ART.FERRO,Rect2(938,9,193,269),3550,1350,130)
		if not flags.has("reliquia"):
			objeto(ART.POSTO,Rect2(1048,799,212,184),3620,390,98)
			local_itens["Abrir baú"] = Vector2(3620,390)
	salvar(pos)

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
		cabine.position.y = 1630
	lyra.position = cabine.position
	var t := create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(cabine,"position:y",200.0,3.0)
	t.parallel().tween_property(lyra,"position:y",200.0,3.0)
	await t.finished
	entrar(1,Vector2(167,840))

func usar() -> void:
	match ativo:
		"Usar elevador","Chamar elevador": subir(ativo=="Chamar elevador")
		"Voltar às celas": entrar(0,Vector2(1100,960))
		"Entrar nos aposentos": entrar(2,Vector2(140,864))
		"Voltar às galerias": entrar(1,Vector2(3170,844))
		"Atalho para a cozinha": entrar(1,Vector2(4470,1080))
		"Ouvir o prisioneiro": informar("A cabine sobe sem chave. A última grade obedece ao carcereiro.")
		"Examinar estante","Voltar pelo duto":
			lyra.position = Vector2(875 if ativo=="Examinar estante" else 1840,390)
			lyra.velocity = Vector2.ZERO
			camera.reset_smoothing()
			if ativo=="Examinar estante":
				informar("Duto secreto  •  A esfera restaura sua vida")
				lyra.vida = lyra.vida_max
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
	var limite := Vector2(PL.TAM[sala])-Vector2(1152,648)
	var canto := (camera.get_screen_center_position()-Vector2(576,324)).clamp(Vector2.ZERO,limite)
	fundo.position = canto-(fundo.texture.get_size()*fundo.scale-Vector2(1152,648))*canto/limite
	hud.queue_redraw()
	if viajando:
		guia = "Subindo para as galerias"
		perto = ""
		return
	if Input.is_action_just_pressed("reiniciar"):
		if fim:
			flags.clear()
			retorno = 0
			ponto = Vector2(232,960)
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
	var distancia := 110.0
	for k in local_itens:
		var d: float = lyra.position.distance_to(local_itens[k])
		if d < distancia:
			distancia = d
			ativo = k
	perto = "E   •   "+ativo if ativo else ""
	guia = ["Encontre a cabine no centro do fosso","Procure o carcereiro no armazém superior","Explore a biblioteca e o quarto do comandante"][sala]
	if sala==1:
		if flags.has("chave"):
			guia = "Use a chave na grade à esquerda, junto ao elevador"
		elif is_instance_valid(chefe) and chefe.position.distance_to(lyra.position)<580:
			guia = "Carcereiro   /   %d de 7"%chefe.vida
	if sala==0 and lyra.position.y>1510 and not ativo:
		guia = "Chame a cabine sob as correntes no centro do poço"
	if sala==2 and lyra.position.y<450:
		guia = "Biblioteca  •  Há uma passagem atrás da estante oeste"
	if ativo and Input.is_action_just_pressed("usar"):
		usar()
