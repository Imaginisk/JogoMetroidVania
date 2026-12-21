extends SceneTree
# Executar com diretório de dados isolado.
func _initialize() -> void:
	call_deferred("teste")

func esperar(n: int) -> void:
	for i in n:
		await physics_frame

func teste() -> void:
	if OS.get_environment("LYRA_TEST") != "1":
		quit(2)
		return
	var jogo = load("res://Cenas/sala.tscn").instantiate()
	root.add_child(jogo)
	jogo.tela("")
	jogo.efeito = false
	jogo.vencidas = 0
	jogo.entrar(0)
	await esperar(6)
	var l = jogo.lyra
	assert(l.is_on_floor())
	Input.action_press("pular")
	await esperar(5)
	assert(l.velocity.y < -300)
	Input.action_release("pular")
	await esperar(72)
	l.position = Vector2(500,560)
	jogo.guarda.position = Vector2(564,560)
	await esperar(4)
	for i in 3:
		Input.action_press("golpe")
		await esperar(2)
		Input.action_release("golpe")
		await esperar(29)
	assert(jogo.vencidas == 1 and l.desbloqueado)
	l.position = Vector2(1060,560)
	Input.action_press("usar")
	await esperar(3)
	Input.action_release("usar")
	assert(jogo.sala==1)
	l.position = jogo.guarda.position - Vector2(0,100)
	l.velocity.y = 170
	await esperar(5)
	assert(jogo.vencidas==3)
	l.position = Vector2(1050,560)
	l.velocity = Vector2.ZERO
	Input.action_press("golpe")
	await esperar(2)
	Input.action_release("golpe")
	await esperar(38)
	assert(jogo.sala==2)
	var cfg := ConfigFile.new()
	assert(cfg.load(jogo.SAVE)==OK and cfg.get_value("jogo","sala")==2)
	jogo.efeito = true
	assert(l.dano(1,1))
	assert(not l.dano(1,1))
	await esperar(9)
	assert(not paused)
	l.invulneravel = 0
	l.dano(10,1)
	assert(jogo.modo == "morte" and paused)
	jogo.queue_free()
	await process_frame
	var novo = load("res://Cenas/sala.tscn").instantiate()
	root.add_child(novo)
	assert(novo.sala == 2 and novo.lyra.desbloqueado and novo.lyra.vida > 0)
	print("OK: invulnerabilidade, impacto, morte, recarga do checkpoint")
	print("OK: pulo, espada, porta, salto sobre guarda, martelo, checkpoint")
	quit()
