extends Node2D

# Sombra sob os recortes transparentes e pequenos tufos nas juntas da rocha.
const PL = preload("../planta.gd")
const MUSGO := [Color("396058"),Color("597765"),Color("86a279"),Color("54715f")]

func _ready() -> void:
	var borda := Node2D.new()
	borda.draw.connect(vegetacao.bind(borda))
	add_child(borda)
	var halo := GradientTexture2D.new()
	halo.gradient = Gradient.new()
	halo.gradient.colors = PackedColorArray([Color("64eaff8a"),Color("309bdf00")])
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5,0.5)
	halo.fill_to = Vector2(1,0.5)
	halo.width = 192
	halo.height = 192
	var brilho := Sprite2D.new()
	brilho.texture = halo
	brilho.position = Vector2(654,873)
	brilho.z_index = 1
	add_child(brilho)
	var chama := brilho.create_tween().set_loops()
	chama.tween_property(brilho,"modulate:a",0.55,1.4).set_trans(Tween.TRANS_SINE)
	chama.tween_property(brilho,"modulate:a",0.94,1.8).set_trans(Tween.TRANS_SINE)

func _draw() -> void:
	for node in get_children():
		if node is Sprite2D and (node.name.begins_with("Grade") or node.name=="Saida" or node.name=="PortalSuperior"):
			var raio: float = node.region_rect.size.x * node.scale.x * 0.4
			var centro: Vector2 = node.position-Vector2(0,raio*1.9)
			draw_circle(centro,raio,Color("080f19"))
			draw_rect(Rect2(centro-Vector2(raio,0),Vector2(raio*2,raio*1.9)),Color("080f19"))
	# Unir as pontas do talude à base da cela.
	draw_colored_polygon(PackedVector2Array([Vector2(30,1100),Vector2(811,1100),Vector2(788,1142),Vector2(732,1154),Vector2(685,1141),Vector2(592,1175),Vector2(466,1149),Vector2(323,1195),Vector2(222,1148),Vector2(72,1160)]),Color("0b1b28"))

func vegetacao(alvo: Node2D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 607
	for i in [0,4]:
		var p: Array = PL.PISOS[0][i]
		for junta in (8 if i==0 else 3):
			var x: float = p[0]+junta*p[2]/(8.0 if i==0 else 3.0)
			var y: float = p[1]
			for k in 19:
				var folha := Vector2(x+rng.randf_range(-12,26),y+rng.randf_range(-1,6))
				alvo.draw_circle(folha,rng.randf_range(1,3),MUSGO[rng.randi_range(0,3)])
			if junta%3==1:
				for j in 3:
					var inicio := Vector2(x+7*j,y+4)
					for passo in rng.randi_range(4,11):
						var fim := inicio+Vector2(rng.randf_range(-2,2),6)
						alvo.draw_line(inicio,fim,MUSGO[0],2)
						alvo.draw_line(fim,fim+Vector2(4 if passo%2 else -4,4),MUSGO[1],2)
						inicio = fim
