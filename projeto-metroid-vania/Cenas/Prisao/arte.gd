extends Node2D

const PL = preload("planta.gd")
const ROCHA = preload("res://assets/terrain_blue.png")
const ARCO = preload("res://assets/atlas/drow_architecture.png")
const FERRO = preload("res://assets/atlas/drow_prison.png")
const MADEIRA = preload("res://assets/atlas/wooden_structures.png")
const ELEV = preload("res://assets/props/elevator.png")
const MAGIA = preload("res://assets/props/textiles_and_magic.png")
const COZ = preload("res://assets/props/kitchen.png")
const POSTO = preload("res://assets/props/guard_post.png")
var sala := 0
var rng := RandomNumberGenerator.new()
var luz := GradientTexture2D.new()

func _ready() -> void:
	luz.gradient = Gradient.new()
	luz.gradient.offsets = PackedFloat32Array([0,0.24,1])
	luz.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.39),Color(1,1,1,0)])
	luz.fill = GradientTexture2D.FILL_RADIAL
	luz.fill_from = Vector2(0.5,0.5)
	luz.fill_to = Vector2(1,0.5)
	luz.width = 256
	luz.height = 256

func item(tex: Texture2D, r: Rect2, x: float, y: float, w: float, tint := Color.WHITE) -> void:
	var h := w*r.size.y/r.size.x
	draw_texture_rect_region(tex,Rect2(x-w/2,y-h,w,h),r,tint)

func halo(x: float,y: float,raio: float,cor: Color) -> void:
	draw_texture_rect(luz,Rect2(x-raio,y-raio,raio*2,raio*2),false,cor)

func luzinha(x: float,y: float,fria := false) -> void:
	var cor := Color("72eaff") if fria else Color("ffaf58")
	item(FERRO,Rect2(1202,973,113,167),x,y,39,cor)
	halo(x,y-20,156,Color(cor,0.26))
	halo(x,y-20,43,Color(cor,0.85))
	draw_circle(Vector2(x-2,y-21),5,Color("fff4ce"))

func caverna(x: float,y: float,w: float,h: float) -> void:
	var borda := PackedVector2Array()
	for i in 25:
		var ang := PI*i/24.0
		borda.append(Vector2(x-cos(ang)*w*0.5,y-h*pow(sin(ang),0.53)*rng.randf_range(0.94,1.04)))
	for k in 4:
		var pontos := PackedVector2Array()
		for p in borda:
			pontos.append(Vector2(x,y)+(p-Vector2(x,y))*(1.2-0.07*k))
		draw_colored_polygon(pontos,[Color("111726"),Color("253349"),Color("162235"),Color("090f1c")][k])
	halo(x,y-70,w*0.44,Color("37497270"))

func piso(x: int,y: int,w: int,base: bool) -> void:
	var pedra := sala != 2 and (sala == 0 or y>=1200 or w<300)
	var folha := ROCHA if pedra else ARCO
	var esp := 168 if base else (78 if w>320 else 43)
	draw_rect(Rect2(x,y,w,esp),Color("0a101e"))
	# Recortes internos sobrepostos, com a última faixa aparada no limite da colisão.
	var px := 0
	while px < w:
		var largura := mini(w-px,rng.randi_range(79,134))
		var src := [265,719,950,1168][rng.randi_range(0,3)] as int
		var corte := Rect2(src,104,largura*1.26,74)
		draw_texture_rect_region(folha,Rect2(x+px,y,largura+1,44),corte,Color("c2cedf"))
		if px>0:
			draw_texture_rect_region(folha,Rect2(x+px-7,y+2,15,13),Rect2(310,106,24,21),Color("c2cedf"))
		px += largura
	draw_line(Vector2(x,y+1),Vector2(x+w,y+1),Color("9abbce"),3)
	if pedra:
		if sala==0 and x==0 and y==960:
			draw_colored_polygon(PackedVector2Array([Vector2(0,996),Vector2(540,996),Vector2(474,1050),Vector2(336,1078),Vector2(218,1104),Vector2(160,1164),Vector2(0,1198)]),Color("101728"))
		for i in range(x+13,x+w-14,31):
			var d := rng.randi_range(44,esp+12)
			draw_colored_polygon(PackedVector2Array([Vector2(i-14,y+37),Vector2(i+23,y+34),Vector2(i,y+d)]),Color("101728"))
		if not base and w<320 and sala==0 and y!=844:
			for i in [x+35,x+w-35]:
				item(MADEIRA,Rect2(1165,488,195,192),i,y+94,60,Color("85829b"))
	else:
		for i in range(x+46,x+w,155):
			item(ARCO,Rect2(275,970,150,155),i,y+95,65,Color("9094a8"))

# Parede contínua com contorno irregular e veios de pedra entre as celas.
func paredao(inicio: int,fim: int,altura: int) -> void:
	var anteriores := PackedVector2Array()
	for y in range(-200,altura+320,150):
		var pontos := PackedVector2Array()
		for i in 10:
			var x := lerpf(inicio,fim,i/9.0)+rng.randf_range(-43,43)
			pontos.append(Vector2(x,y+rng.randf_range(-39,39)))
		if not anteriores.is_empty():
			for i in 9:
				var a := anteriores[i]
				var b := anteriores[i+1]
				var c := pontos[i+1]
				var d := pontos[i]
				var cor := Color("1b283d").lightened(rng.randf_range(-0.055,0.045))
				draw_colored_polygon(PackedVector2Array([a,b,c]),cor)
				draw_colored_polygon(PackedVector2Array([a,c,d]),cor.darkened(rng.randf_range(0.05,0.28)))
				if rng.randf() < 0.42:
					draw_line(a,d,Color("0f1927"),rng.randf_range(1,4))
		anteriores = pontos

func interior(x: int,y: int,w: int) -> void:
	draw_rect(Rect2(x,y-278,w,278),Color("211825c9"))
	for i in range(0,270,30):
		for j in range(0,w-70,76):
			draw_rect(Rect2(x+j+((i/30)%2)*25,y-i-29,74,27),Color(0.26,0.21,0.25,rng.randf_range(0.18,0.45)))
	for j in range(x+40,x+w-40,310):
		draw_rect(Rect2(j-15,y-280,30,280),Color("17121f"))
		item(ARCO,Rect2(736,727,94,191),j,y,48,Color("9b8c99"))
		item(ARCO,Rect2(736,727,94,191),j,y-94,48,Color("9b8c99"))
		item(ARCO,Rect2(736,727,94,191),j,y-188,48,Color("9b8c99"))
		if j+300 < x+w:
			item(ARCO,Rect2(887,719,256,192),j+155,y-74,312,Color("816c82"))
	draw_rect(Rect2(x,y-292,w,24),Color("150f1a"))
	draw_line(Vector2(x,y-269),Vector2(x+w,y-269),Color("785648"),4)

func _draw() -> void:
	rng.seed = 78+sala
	var tam: Vector2i = PL.TAM[sala]
	draw_rect(Rect2(Vector2.ZERO,tam),Color("0a0e2044"))
	for x in range(0,tam.x,100):
		item(ROCHA,Rect2(727,932,148,190),x,rng.randi_range(65,224),rng.randi_range(90,176),Color("454960"))
	if sala==0:
		paredao(-100,855,1770)
		paredao(1395,2310,1770)
		caverna(212,960,590,280)
		item(FERRO,Rect2(508,310,245,194),176,800,109)
		item(FERRO,Rect2(5,1034,241,99),100,959,126)
		item(FERRO,Rect2(938,9,193,269),455,962,134)
		luzinha(294,828)
		for p in PL.PISOS[0]:
			if p[2]>239 or p[1] in [844,606,612,1080,1410,488]:
				continue
			var cx: int = p[0]+p[2]/2
			caverna(cx,p[1],175,170)
			item(FERRO,Rect2(708,10,194,264),cx,p[1],124,Color("a5afc3"))
			luzinha(cx+79,p[1]-75)
		for x in [1010,1190]:
			for y in range(0,1760,84):
				draw_texture_rect_region(ELEV,Rect2(x-10,y,20,86),Rect2(142,418,70,249))
		item(FERRO,Rect2(257,1015,230,110),1350,1630,133)
		luzinha(1350,1520)
	elif sala==1:
		interior(2770,480,2070)
		interior(1800,1080,995)
		interior(3930,1080,910)
		for x in range(90,4800,470):
			item(ROCHA,Rect2(7,960,214,150),x,1320,188,Color("77778f"))
			item(COZ,Rect2(31,803,194,192),x+86,1320,54)
			halo(x+86,1290,92,Color("5299ff4f"))
		for x in [330,1450,2850,3590,4620]:
			item(ARCO,Rect2(19,700,227,226),x,840,238,Color("777e9a"))
			luzinha(x,690,true)
		for x in [1830,2740]:
			luzinha(x,998,true)
		for x in [1900,2460]:
			item(POSTO,Rect2(25,10,258,273),x,1080,122)
		for x in [3010,3240,3460,4560]:
			item(MADEIRA,Rect2(474,940,207,173),x,480,127)
			item(FERRO,Rect2(751,975,146,168),x+73,480,66)
		item(COZ,Rect2(548,43,231,274),4220,1080,174)
		item(COZ,Rect2(14,367,324,181),4480,1080,192)
		halo(4220,1030,260,Color("ff762466"))
		item(FERRO,Rect2(938,9,193,269),3170,844,138)
		item(ELEV,Rect2(707,6,251,371),167,840,159)
		item(FERRO,Rect2(1170,9,193,269),504,840,140)
	else:
		interior(0,864,1490)
		interior(1630,864,2120)
		interior(1730,390,2020)
		interior(550,390,555)
		item(FERRO,Rect2(10,287,228,229),745,390,133)
		item(MAGIA,Rect2(283,799,162,189),875,390,69)
		halo(875,345,112,Color("865aff88"))
		item(MAGIA,Rect2(1036,580,216,142),1840,390,112)
		interior(990,1350,2760)
		for x in range(180,3700,465):
			item(MAGIA,Rect2(840,25,175,226),x,718,108)
			luzinha(x,752)
		for x in [502,876,1250,3400]:
			var y := 390 if x==3400 else 864
			item(MAGIA,Rect2(785,267,240,226),x,y-45,224)
			for k in (1 if x==3400 else 2):
				var top: int = y-k*90
				draw_rect(Rect2(x-99,top-57,198,36),Color("564162"))
				draw_rect(Rect2(x-83,top-69,54,17),Color("c5bcb8"))
				item(MADEIRA,Rect2(246,67,206,94),x,top+24,212)
		for x in [1850,2010,2170,2330,2490]:
			item(MAGIA,Rect2(781,506,218,231),x,390,163)
		item(MAGIA,Rect2(1192,773,327,217),2220,390,157)
		item(COZ,Rect2(1034,111,239,205),2230,864,224)
		halo(2230,818,240,Color("ff8c404f"))
		for x in [1920,2500]:
			item(COZ,Rect2(14,367,324,181),x,864,200)
		for x in [3200,3500]:
			item(MAGIA,Rect2(52,760,151,230),x,864,88)
			halo(x,787,180,Color("27bdf954"))
		item(MAGIA,Rect2(951,769,209,220),3350,864,132)
		for x in range(1100,2280,255):
			item(POSTO,Rect2(324,44,218,239),x,1350,135)
		for x in range(2890,3670,135):
			item(MADEIRA,Rect2(474,940,207,173),x,1350,135)
		item(FERRO,Rect2(938,9,193,269),140,864,138)
	for p in PL.PISOS[sala]:
		piso(p[0],p[1],p[2],p==PL.PISOS[sala][0])
