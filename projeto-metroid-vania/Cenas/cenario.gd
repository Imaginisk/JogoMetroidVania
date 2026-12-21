@tool
extends Node2D

func bloco(x, y, w, h, cor):
	draw_rect(Rect2(x, y, w, h), Color(cor))

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 93
	for y in range(0, 648, 4):
		draw_rect(Rect2(0,y,1152,4), Color("161731").lerp(Color("bf7999"), y / 560.0))
	for i in 145:
		bloco(rng.randi_range(0,1152),rng.randi_range(0,310),2,2,"dacdeb")
	for r in range(155,65,-5):
		draw_circle(Vector2(576,190),r,Color(1,0.8,0.6,0.025))
	draw_circle(Vector2(576,190),65,Color("ffe4bc"))
	for layer in 3:
		var tinta := Color(["604575","403562","282346"][layer])
		for x in range(-30,1180,42):
			var y := rng.randi_range(300,410) + layer * 62
			draw_rect(Rect2(x,y,44,600-y),tinta)
			if rng.randf() < 0.45:
				draw_colored_polygon(PackedVector2Array([Vector2(x-4,y),Vector2(x+21,y-84),Vector2(x+46,y)]),tinta)
			for j in 3:
				if rng.randf() < 0.4:
					bloco(x+8+j*10,y+14,3,8,"edac86")
	for x in [0,360,792,1152]:
		bloco(x-30,0,60,560,"16152e")
		bloco(x-17,0,6,560,"302744")
		bloco(x+20,0,4,560,"493556")
		for y in [120,144,492,524]:
			bloco(x-42,y,84,22,"211c38")
			bloco(x-42,y,84,3,"534062")
		for y in range(120):
			var w := 30 + int(160 * pow(1.0-y/120.0, 2))
			bloco(x-w,y,w*2,1,"16152e")
		for r in range(68,8,-4):
			draw_circle(Vector2(x,300),r,Color(1,0.38,0.12,0.035))
		bloco(x-12,310,24,10,"a26358")
		bloco(x-5,320,10,24,"62384a")
		draw_colored_polygon(PackedVector2Array([Vector2(x,268),Vector2(x+10,302),Vector2(x,313),Vector2(x-10,302)]),Color("ff9955"))
		draw_circle(Vector2(x,303),6,Color("fff3b0"))
	for stone in $"../Pedras".get_children():
		var size: Vector2 = stone.shape.size
		var p: Vector2 = stone.position - size / 2
		bloco(p.x,p.y,size.x,size.y,"110f24")
		for x in range(0,int(size.x),58):
			bloco(p.x+x,p.y,min(56,size.x-x),22,"483956")
			bloco(p.x+x,p.y,min(56,size.x-x),5,"d29184")
			bloco(p.x+x,p.y+6,min(56,size.x-x),4,"825571")
			bloco(p.x+x+5,p.y+23,min(46,size.x-x-5),4,"30253e")
