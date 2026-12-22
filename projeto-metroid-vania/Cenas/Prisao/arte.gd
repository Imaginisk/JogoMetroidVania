extends Node2D

const PL = preload("planta.gd")
const ROCHA = preload("res://assets/terrain_blue.png")
const ELEV = preload("res://assets/props/elevator.png")
const POSTO = preload("res://assets/props/guard_post.png")
const FERRO = preload("res://assets/atlas/drow_prison.png")
const FUNDOS = [preload("res://assets/abismo/fosso.png"), preload("res://assets/abismo/galerias.png"), preload("res://assets/abismo/quartos.png")]
const PISOS_FOSSO = preload("Fosso/revestimento.tscn")
var sala := 0
var revestimento: Node2D

func _unhandled_key_input(event: InputEvent) -> void:
	if revestimento and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		revestimento.visible = not revestimento.visible
		queue_redraw()

func _ready() -> void:
	var fundo := Sprite2D.new()
	fundo.texture = FUNDOS[sala]
	fundo.scale = Vector2(PL.TAM[sala])/fundo.texture.get_size()
	fundo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fundo.z_index = -5
	fundo.centered = false
	add_child(fundo)
	if sala == 0:
		revestimento = PISOS_FOSSO.instantiate()
		add_child(revestimento)
	var po := CPUParticles2D.new()
	po.position = Vector2(PL.TAM[sala])*0.5
	po.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	po.emission_rect_extents = po.position
	po.amount = 510
	po.lifetime = 6
	po.preprocess = 6
	po.gravity = Vector2(3,-5)
	po.scale_amount_min = 1.5
	po.scale_amount_max = 3
	po.color = Color("b4f8ff88")
	add_child(po)
	neblina()

func _draw() -> void:
	if sala==0:
		for lado in [-1,1]:
			var x: float = PL.CABINE.x + lado*98
			for y in range(0,PL.TAM[0].y,66):
				draw_texture_rect_region(ELEV,Rect2(x-7,y,14,67),Rect2(143,420,67,247),Color("908887"))
		if revestimento.visible:
			return
		for r in PL.APOIOS:
			draw_texture_rect_region(ELEV,Rect2(r[0],r[1]-4,r[2],22),Rect2(1342,293,242,79),Color("a0998b"))

func neblina() -> void:
	var nevoa := GradientTexture2D.new()
	nevoa.gradient = Gradient.new()
	nevoa.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	nevoa.fill = GradientTexture2D.FILL_RADIAL
	nevoa.fill_from = Vector2(0.5,0.5)
	nevoa.fill_to = Vector2(1,0.5)
	nevoa.width = 256
	nevoa.height = 128
	var plano := Parallax2D.new()
	plano.repeat_size = Vector2(1800,860)
	plano.scroll_scale = Vector2(1.24,1.09)
	plano.autoscroll = Vector2(15,0)
	plano.repeat_times = 1
	plano.z_index = 4
	add_child(plano)
	for i in 8:
		var nuvem := Sprite2D.new()
		nuvem.texture = nevoa
		nuvem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		nuvem.modulate = Color(0.65,0.85,1.0,0.085)
		nuvem.scale = Vector2(3.6,1.2)
		nuvem.position = Vector2(i*232,420+sin(i*2.8)*342)
		plano.add_child(nuvem)
