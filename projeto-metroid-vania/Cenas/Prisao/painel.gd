extends Control

const PL = preload("planta.gd")
var jogo
var mapa := false
var pausa := false
const OURO = Color("fad498")
const GELO = Color("c3e6f2")
const ESCURO = Color("080f1cf5")

func frase(txt: String,x: float,y: float,tam := 18,cor := GELO,meio := true) -> void:
	var font := ThemeDB.fallback_font
	var pos := Vector2(x,y)
	if meio:
		pos.x -= font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x/2
	draw_string_outline(font,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,6,Color("080d19"))
	draw_string(font,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,cor)

func _draw() -> void:
	var s: int = jogo.sala
	var l = jogo.lyra
	var titulo: String = "%02d   /   "%(s+1)+PL.TITULOS[s]
	if mapa:
		draw_rect(Rect2(0,0,1152,648),Color("09101a"))
		var escala := minf(1120.0/PL.TAM[s].x,530.0/PL.TAM[s].y)
		var dimensoes := Vector2(PL.TAM[s])*escala
		var pos := Vector2(576,322)-dimensoes/2
		draw_texture_rect(jogo.ART.FUNDOS[s],Rect2(pos,dimensoes),false)
		draw_rect(Rect2(pos,dimensoes),Color("536275"),false,1)
		if s==0:
			var elev := pos+PL.CABINE*escala
			for i in [-1,1]:
				draw_line(Vector2(elev.x+24*i,pos.y),Vector2(elev.x+24*i,pos.y+dimensoes.y),Color("151926"),3)
			draw_texture_rect_region(jogo.ART.ELEV,Rect2(elev-Vector2(32,85),Vector2(64,85)),Rect2(378,6,278,371))
		for rota in PL.ROTAS[s]:
			var a: Vector2 = pos + rota[1]*escala - Vector2(0,12)
			var b: Vector2 = pos + rota[3]*escala - Vector2(0,12)
			var cor := Color("90ded5") if absf(a.x-b.x)<10 else OURO
			draw_dashed_line(a,b,Color(cor,0.75),1.5,5)
			for v in [a,b]:
				draw_circle(v,4,ESCURO)
				draw_circle(v,2.5,cor)
		for n in PL.NOMES[s]:
			frase(n[2],pos.x+n[0]*escala,pos.y+n[1]*escala,15)
		var onde: Vector2 = pos+l.position*escala
		draw_circle(onde,10,Color("172333"))
		draw_circle(onde,6,OURO)
		frase("U M B R A T E R R A     /     "+titulo,576,36,21,OURO)
		frase(jogo.guia,576,595,15,OURO)
		frase("Ponto dourado  •  Lyra       Pontilhado  •  Passagens       M  /  voltar",576,625,16,OURO)
		return
	for i in 32:
		draw_rect(Rect2(0,i*3,1152,3),Color(0.015,0.025,0.06,0.69*pow(1-i/32.0,2)))
		draw_rect(Rect2(0,645-i*3,1152,3),Color(0.015,0.025,0.06,0.55*pow(1-i/32.0,2)))
	for i in l.vida_max:
		var c := Vector2(42+i*28,33)
		var pts := PackedVector2Array([c+Vector2.UP*12,c+Vector2.RIGHT*9,c+Vector2.DOWN*12,c+Vector2.LEFT*9])
		draw_colored_polygon(pts,Color("bdf6ef") if i<l.vida else Color("3e3447"))
		draw_polyline(pts+PackedVector2Array([pts[0]]),OURO,1.5)
	if jogo.titulo>0 and not jogo.viajando:
		var tinta := Color(0.96,0.95,0.86,minf(jogo.titulo,1))
		frase(PL.TITULOS[s].to_upper(),576,61,23,tinta)
		for d in [-1,1]:
			draw_line(Vector2(576+9*d,76),Vector2(576+108*d,76),tinta)
		draw_circle(Vector2(576,76),3,tinta)
	if s == 0:
		frase("T   "+("Ver esboço" if jogo.local.revestimento.visible else "Ver tiles")+"     /     M   Mapa     /     P   Pausa",943,39,16)
	else:
		frase("M   Mapa     /     P   Pausa",1015,39,16)
	if not jogo.viajando:
		for chave in jogo.local_itens:
			var ponto: Vector2 = jogo.get_canvas_transform() * (jogo.local_itens[chave] - Vector2(0,104))
			if ponto.y > 118 and ponto.y < 550:
				if jogo.ativo == chave:
					frase("[ E ]",ponto.x,ponto.y,16,OURO)
				else:
					draw_circle(ponto,5,Color("111923"))
					draw_circle(ponto,3,OURO)
	if jogo.guia.begins_with("Carcereiro"):
		frase(jogo.guia,576,106,18,OURO)
	var msg: String = jogo.aviso if jogo.tempo>0 else jogo.perto
	if msg != "":
		frase(msg,576,555,20,OURO)
	if s==0 and l.position.x<700 and not jogo.viajando:
		frase("A D   Mover      •      Espaço   Saltar      •      K   Impulso no ar      •      E   Interagir",576,616,16)
	if pausa or jogo.fim or l.vida==0:
		draw_rect(Rect2(0,0,1152,648),Color("080d1ad9"))
		frase("A prisão ficou para trás" if jogo.fim else ("A queda de Lyra" if l.vida==0 else "Pausa"),576,303,36,OURO)
		frase("R   Jogar novamente" if jogo.fim else ("R   Voltar ao último ponto" if l.vida==0 else "P   Continuar"),576,369)
		if pausa:
			frase("J  Atacar     K  Rolar ou avançar no ar     L  Trocar arma     E  Interagir",576,418,17)
			frase("R  Ponto de retorno      O  Som      M  Mapa",576,452,17,OURO)
