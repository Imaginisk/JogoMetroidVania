extends Node2D

var tempo := 0.0
var luzes: Array[PointLight2D] = []
var sala := 0
var efeitos := true

func _ready() -> void:
	var brilho := GradientTexture2D.new()
	brilho.gradient = Gradient.new()
	brilho.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	brilho.fill = GradientTexture2D.FILL_RADIAL
	brilho.fill_from = Vector2(0.5,0.5)
	brilho.fill_to = Vector2(1,0.5)
	brilho.width = 256
	brilho.height = 256
	for x in [360,792]:
		var luz := PointLight2D.new()
		luz.texture = brilho
		luz.position = Vector2(x,293)
		luz.color = Color("ff9755")
		add_child(luz)
		luzes.append(luz)
		var faiscas := CPUParticles2D.new()
		faiscas.position = luz.position
		faiscas.amount = 12
		faiscas.gravity = Vector2(0,-100)
		faiscas.initial_velocity_max = 24
		faiscas.scale_amount_min = 2
		faiscas.color = Color("ffca74")
		luz.add_child(faiscas)
	var nevoa := Parallax2D.new()
	nevoa.scroll_scale = Vector2(0.35,0.5)
	nevoa.repeat_size.x = 1152
	nevoa.autoscroll.x = 9
	add_child(nevoa)
	for i in 9:
		var faixa := Sprite2D.new()
		faixa.texture = brilho
		faixa.position = Vector2(i*135,450+sin(i*2)*57)
		faixa.scale = Vector2(2,0.28)
		faixa.modulate = Color(0.8,0.68,1,0.09)
		nevoa.add_child(faixa)

func piso(pedras: Node) -> void:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(8,8)
	var fonte := TileSetAtlasSource.new()
	var img := Image.create(32,8,false,Image.FORMAT_RGBA8)
	for i in 4:
		img.fill_rect(Rect2i(i*8,0,8,8),Color("342746").lightened(i*0.018))
		img.fill_rect(Rect2i(i*8,0,8,1),Color("544061"))
		img.fill_rect(Rect2i(i*8,1,1,7),Color("231833"))
	fonte.texture = ImageTexture.create_from_image(img)
	fonte.texture_region_size = tiles.tile_size
	tiles.add_source(fonte,0)
	for i in 4:
		fonte.create_tile(Vector2i(i,0))
	for p in pedras.get_children():
		var largura := int(p.shape.size.x/8)
		var inicio: Vector2 = p.position-p.shape.size/2
		var mapa := TileMapLayer.new()
		mapa.tile_set = tiles
		mapa.position = inicio+Vector2(0,8)
		mapa.scale = Vector2(1,1)
		add_child(mapa)
		for x in largura:
			for y in int(p.shape.size.y/8)-1:
				mapa.set_cell(Vector2i(x,y),0,Vector2i((x*7+y*3)%4,0))

func _process(dt: float) -> void:
	if efeitos:
		tempo += dt
	for luz in luzes:
		luz.energy = 0.68+0.17*sin(tempo*14+luz.position.x)
		luz.get_child(0).emitting = efeitos
	queue_redraw()

func _draw() -> void:
	for x in [360,792]:
		draw_colored_polygon(PackedVector2Array([Vector2(x-6,302),Vector2(x+sin(tempo*9)*5,278+sin(tempo*17)*6),Vector2(x+6,302)]),Color("ffeb91"))
	for x in [72,1080]:
		if x == 72 and sala == 0:
			continue
		var cor := Color("80eee8") if x == 72 else Color("ffc483")
		draw_rect(Rect2(x-31,490,62,70),Color("140e29"))
		draw_circle(Vector2(x,490),31,Color("140e29"))
		draw_arc(Vector2(x,490),31,PI,TAU,24,cor,3)
		for d in [-1,1]:
			draw_line(Vector2(x+d*31,490),Vector2(x+d*31,559),cor,3)
		draw_string(ThemeDB.fallback_font,Vector2(x-7,517),"E",-1,-1,21,cor)
