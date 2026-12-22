extends "res://Testes/fosso.gd"

func teste() -> void:
	jogo = load("res://Cenas/Prisao/Fosso/teste.tscn").instantiate()
	root.add_child(jogo)
	await esperar(5)
	assert(jogo.testar_fosso and jogo.sala==0)
	var pisos: Array = jogo.PL.PISOS[0]
	var camada: Node2D = jogo.local.revestimento
	for i in pisos.size():
		if i==2: # Cabine móvel
			continue
		var piso: TileMapLayer = camada.get_node("Piso%02d"%i)
		assert(piso.position == Vector2(pisos[i][0],pisos[i][1]))
		var largura := piso.get_used_rect().size.x*piso.tile_set.tile_size.x*piso.scale.x
		assert(absf(largura-pisos[i][2])<0.1 and not piso.collision_enabled)
	var tecla := InputEventKey.new()
	tecla.keycode = KEY_T
	tecla.pressed = true
	jogo.local._unhandled_key_input(tecla)
	assert(not camada.visible)
	jogo.local._unhandled_key_input(tecla)
	assert(camada.visible)
	assert(jogo.lyra.is_on_floor())
	Input.action_press("direita")
	await esperar(66)
	Input.action_press("pular")
	await esperar(9)
	Input.action_release("pular")
	await esperar(33)
	print("Primeira cela ",jogo.lyra.position)
	assert(jogo.lyra.is_on_floor() and jogo.lyra.position.y<1066)
	Input.action_press("pular")
	await esperar(80)
	Input.action_release("pular")
	Input.action_release("direita")
	await esperar(18)
	print("Cabine ",jogo.lyra.position)
	assert(jogo.lyra.position.distance_to(Vector2(1656,1092))<88)
	Input.action_press("usar")
	await esperar(3)
	Input.action_release("usar")
	await esperar(175)
	assert(jogo.sala==0 and jogo.lyra.position.distance_to(jogo.PL.INICIO)<2)
	assert(not FileAccess.file_exists(jogo.SAVE))
	print("OK: 11 pisos, comparação, saltos, elevador e retorno sem salvar")
	quit()
