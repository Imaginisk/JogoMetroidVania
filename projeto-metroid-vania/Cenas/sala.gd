extends Node2D

const GUARD = preload("res://Cenas/Atores/Guarda.tscn")
const SAVE := "user://lua.cfg"
const NOMES := ["Sala da Lua","Torre das Cinzas","Cripta secreta"]
@onready var lyra := $Lyra
@onready var guarda := $Guarda
@onready var ambiente := preload("res://Cenas/ambiente.gd").new()
var camera := Camera2D.new()
var painel := CanvasLayer.new()
var hud := Label.new()
var dica := Label.new()
var moldura := Panel.new()
var barra := ProgressBar.new()
var menu := Label.new()
var dados := ConfigFile.new()
var sala := 0
var vencidas := 0
var modo := "inicio"
var segredo := false
var efeito := true
var pausa_impacto := 0.0

func texto(label: Label,y: int,tamanho: int,cor: Color) -> void:
	painel.add_child(label)
	label.position = Vector2(0,y)
	label.size.x = 1152
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",tamanho)
	label.add_theme_color_override("font_color",cor)
	label.add_theme_constant_override("outline_size",6)
	label.add_theme_color_override("font_outline_color",Color("160d28"))

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for filho in get_children():
		filho.process_mode = PROCESS_MODE_PAUSABLE
	add_child(ambiente)
	move_child(ambiente,2)
	ambiente.process_mode = PROCESS_MODE_PAUSABLE
	lyra.add_child(camera)
	camera.zoom = Vector2.ONE*1.12
	camera.limit_left = 0
	camera.limit_right = 1152
	camera.limit_top = 0
	camera.limit_bottom = 648
	camera.position.y = -210
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7
	add_child(painel)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color("130f28eb")
	fundo.border_color = Color("be8c61")
	fundo.set_border_width_all(2)
	fundo.set_corner_radius_all(8)
	painel.add_child(moldura)
	moldura.position = Vector2(184,190)
	moldura.size = Vector2(784,168)
	moldura.add_theme_stylebox_override("panel",fundo)
	painel.add_child(barra)
	barra.position = Vector2(36,51)
	barra.size = Vector2(158,12)
	barra.show_percentage = false
	var sangue := StyleBoxFlat.new()
	sangue.bg_color = Color("ed5977")
	barra.add_theme_stylebox_override("fill",sangue)
	barra.add_theme_stylebox_override("background",fundo)
	texto(hud,13,19,Color("ffe1a4"))
	texto(dica,614,16,Color("fce4ce"))
	texto(menu,215,26,Color("ffdfad"))
	lyra.impacto.connect(impacto)
	lyra.morreu.connect(func(): tela("morte"))
	dados.load(SAVE)
	vencidas = dados.get_value("jogo","vencidas",0)
	segredo = dados.get_value("jogo","segredo",false)
	efeito = dados.get_value("jogo","efeito",true)
	entrar(clampi(dados.get_value("jogo","sala",0),0,2))
	tela("inicio")

func salvar() -> void:
	dados.set_value("jogo","sala",sala)
	dados.set_value("jogo","vencidas",vencidas)
	dados.set_value("jogo","segredo",segredo)
	dados.set_value("jogo","efeito",efeito)
	if dados.save(SAVE) != OK:
		push_warning("Falha ao salvar o checkpoint")

func entrar(numero: int,voltando := false) -> void:
	sala = numero
	ambiente.sala = sala
	ambiente.efeitos = efeito
	$Cenario.modulate = [Color.WHITE,Color("ffa696"),Color("78dee5")][sala]
	$Pedras/Esquerda.position.y = [446,462,430][sala]
	$Pedras/Direita.position.y = [446,410,458][sala]
	$Cenario.queue_redraw()
	for node in ambiente.get_children():
		if node is TileMapLayer:
			node.queue_free()
	ambiente.piso($Pedras)
	lyra.position = Vector2(1000,560) if voltando else $Pedras/Esquerda.position-Vector2(0,16)
	lyra.velocity = Vector2.ZERO
	lyra.vida_max = 4 if segredo else 3
	lyra.vida = lyra.vida_max
	lyra.desbloqueado = bool(vencidas & 1) or sala > 0 or segredo
	lyra.martelo = lyra.desbloqueado
	lyra.trava = 0
	lyra.pedido = 0
	lyra.recarga = 0
	lyra.sprite.speed_scale = 1
	lyra.invulneravel = 0
	lyra.animar("idle")
	camera.reset_smoothing()
	guarda.queue_free()
	guarda = GUARD.instantiate()
	guarda.process_mode = PROCESS_MODE_PAUSABLE
	guarda.position = Vector2(760,560)
	guarda.vida_max = 3+sala*2
	guarda.alvo = lyra
	add_child(guarda)
	guarda.impacto.connect(impacto)
	guarda.morreu.connect(vitoria)
	if vencidas & (1<<sala):
		guarda.hide()
		guarda.process_mode = PROCESS_MODE_DISABLED

func vitoria() -> void:
	vencidas |= 1<<sala
	lyra.desbloqueado = true
	if sala == 2:
		segredo = true
		lyra.vida_max = 4
		lyra.vida = 4
	salvar()

func impacto(p: Vector2) -> void:
	if not efeito:
		return
	pausa_impacto = 0.052
	get_tree().paused = true
	var particulas := CPUParticles2D.new()
	particulas.position = p
	particulas.one_shot = true
	particulas.amount = 22
	particulas.explosiveness = 1
	particulas.lifetime = 0.38
	particulas.spread = 180
	particulas.initial_velocity_min = 70
	particulas.initial_velocity_max = 230
	particulas.scale_amount_min = 3
	particulas.color = Color("ffd78e")
	add_child(particulas)
	particulas.finished.connect(particulas.queue_free)

func tela(nome: String) -> void:
	modo = nome
	moldura.visible = modo != ""
	hud.visible = modo == ""
	barra.visible = modo == ""
	get_tree().paused = modo != ""
	menu.text = {"inicio":"L Y R A    •    SALA DA LUA\n\nEspaço   •   Jogar     /     O   •   Efeitos","pausa":"PAUSA\n\nP   •   Voltar      O   •   Efeitos      R   •   Repetir sala","morte":"A LUA SE APAGOU\n\nEspaço   •   Voltar ao checkpoint","fim":"A TORRE ESTÁ LIVRE\n\nEspaço   •   Continuar explorando","":""}[modo]

func _process(dt: float) -> void:
	if pausa_impacto > 0:
		pausa_impacto -= dt
		if pausa_impacto <= 0 and modo == "":
			get_tree().paused = false
	if Input.is_action_just_pressed("opcoes"):
		efeito = not efeito
		ambiente.efeitos = efeito
		salvar()
	if Input.is_action_just_pressed("reiniciar"):
		vencidas &= ~(1<<sala)
		entrar(sala)
		tela("")
		return
	if modo != "":
		dica.text = "Efeitos  •  "+("ativos" if efeito else "reduzidos")
		if modo == "pausa" and Input.is_action_just_pressed("pausa"):
			tela("")
		elif Input.is_action_just_pressed("pular"):
			if modo == "morte":
				entrar(sala)
			tela("")
		return
	if Input.is_action_just_pressed("pausa"):
		tela("pausa")
		return
	var livre := bool(vencidas & (1<<sala))
	var arma := "Martelo" if lyra.martelo else "Espada"
	var objetivo := "Guarda  "+str(guarda.vida)+"   •   Ataque ou pule sobre ele"
	if livre:
		objetivo = ["Sala liberada!   L troca de arma   >","Torre livre   •   Quebre o selo com o martelo >","Relíquia obtida   •   +1 vida   >"][sala]
	barra.max_value = lyra.vida_max
	barra.value = lyra.vida
	barra.position.x = 576 - hud.get_theme_font("font").get_string_size(hud.text,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x/2
	hud.text = "VIDA  "+str(lyra.vida)+"/"+str(lyra.vida_max)+"   "+arma+"      /      "+NOMES[sala]+"      /      "+objetivo
	dica.text = "Setas  mover      S  agachar      Espaço  pular      J  atacar      K  rolar      E  porta      P  pausa      R  repetir"
	if sala == 1 and livre and lyra.position.x>982 and lyra.martelo and lyra.estado=="hammer" and lyra.sprite.frame in [3,4,5] and lyra.lado>0:
		entrar(2)
		salvar()
	elif Input.is_action_just_pressed("usar") and lyra.position.y>500:
		if lyra.position.x < 133 and sala>0:
			entrar(sala-1,true)
			salvar()
		elif lyra.position.x>1010 and livre:
			if sala==0:
				entrar(1)
				salvar()
			else:
				tela("fim")
