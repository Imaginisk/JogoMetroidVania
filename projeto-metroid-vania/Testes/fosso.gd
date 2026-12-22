extends SceneTree
var jogo
func _initialize() -> void:
	if OS.get_environment("LYRA_TEST")!="1":
		quit(2)
		return
	call_deferred("teste")

func esperar(n: int) -> void:
	for i in n:
		await physics_frame

func interagir(pos: Vector2) -> void:
	jogo.lyra.position = pos
	jogo.lyra.velocity = Vector2.ZERO
	await esperar(3)
	Input.action_press("usar")
	await esperar(2)
	Input.action_release("usar")
	await esperar(2)

func teste() -> void:
	jogo = load("res://Cenas/Prisao/prisao.tscn").instantiate()
	root.add_child(jogo)
	jogo.flags.clear()
	jogo.entrar(0,Vector2(232,960))
	await esperar(5)
	assert(jogo.lyra.is_on_floor())
	Input.action_press("direita")
	await esperar(54)
	Input.action_press("pular")
	await esperar(53)
	Input.action_release("pular")
	await esperar(14)
	assert(jogo.lyra.position.y < 965)
	Input.action_press("pular")
	await esperar(53)
	Input.action_release("pular")
	Input.action_release("direita")
	await esperar(20)
	print("Travessia ",jogo.lyra.position)
	assert(jogo.lyra.position.distance_to(Vector2(1100,960)) < 110)
	await interagir(Vector2(1100,960))
	await esperar(190)
	assert(jogo.sala==1)
	await interagir(Vector2(504,840))
	assert(not jogo.fim)
	await interagir(Vector2(3170,844))
	assert(jogo.sala==2)
	await interagir(Vector2(1840,390))
	assert(jogo.lyra.position.x < 1000)
	await interagir(Vector2(745,390))
	assert(jogo.lyra.position.x > 1700)
	await interagir(Vector2(3620,390))
	assert(jogo.lyra.vida_max==5)
	await interagir(Vector2(3550,1350))
	assert(jogo.sala==1)
	await interagir(Vector2(2170,1080))
	assert(jogo.lyra.martelo)
	await interagir(Vector2(4490,1320))
	assert(jogo.flags.has("segredo"))
	await interagir(Vector2(167,840))
	assert(jogo.sala==0)
	await interagir(Vector2(1100,1630))
	await esperar(190)
	assert(jogo.sala==1)
	jogo.chefe.dano(7,1)
	await interagir(Vector2(504,840))
	assert(jogo.fim)
	print("OK: elevador, grade, aposentos, atalho, arsenal, segredo, retorno e chave")
	quit()
