extends Node2D

const PL = preload("planta.gd")
const ROCHA = preload("res://assets/terrain_blue.png")
const ELEV = preload("res://assets/props/elevator.png")
const POSTO = preload("res://assets/props/guard_post.png")
const FERRO = preload("res://assets/atlas/drow_prison.png")
const FUNDOS = [preload("res://assets/backgrounds/fosso.png"), preload("res://assets/backgrounds/galerias.png"), preload("res://assets/backgrounds/quartos.png")]
var sala := 0

func _ready() -> void:
	var fundo := Sprite2D.new()
	fundo.texture = FUNDOS[sala]
	fundo.scale = Vector2(PL.TAM[sala])/fundo.texture.get_size()
	fundo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fundo.z_index = -5
	fundo.centered = false
	add_child(fundo)
	var po := CPUParticles2D.new()
	po.position = Vector2(PL.TAM[sala])*0.5
	po.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	po.emission_rect_extents = po.position
	po.amount = 140
	po.lifetime = 6
	po.preprocess = 6
	po.gravity = Vector2(1,-3)
	po.scale_amount_min = 1.5
	po.scale_amount_max = 3
	po.color = Color("ffde9470")
	add_child(po)

func _draw() -> void:
	if sala==0:
		for lado in [-1,1]:
			var x: float = PL.CABINE.x + lado*69
			for y in range(0,PL.TAM[0].y,66):
				draw_texture_rect_region(ELEV,Rect2(x-7,y,14,67),Rect2(143,420,67,247),Color("908887"))
		for r in PL.APOIOS:
			draw_texture_rect_region(ELEV,Rect2(r[0],r[1]-4,r[2],22),Rect2(1342,293,242,79),Color("a0998b"))
