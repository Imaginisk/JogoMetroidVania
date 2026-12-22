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
		frase("Ponto dourado  •  Lyra       Pontilhado  •  Passagens       M  /  voltar",576,625,16,OURO)
		return
	draw_rect(Rect2(0,0,1152,66),Color("070b17b0"))
	for i in l.vida_max:
		var c := Vector2(42+i*28,33)
		var pts := PackedVector2Array([c+Vector2.UP*12,c+Vector2.RIGHT*9,c+Vector2.DOWN*12,c+Vector2.LEFT*9])
		draw_colored_polygon(pts,Color("e78788") if i<l.vida else Color("3e3447"))
		draw_polyline(pts+PackedVector2Array([pts[0]]),OURO,1.5)
	frase(titulo,576,41,21,OURO)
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
	if jogo.guia != "":
		frase(jogo.guia,576,99,17)
	var msg: String = jogo.aviso if jogo.tempo>0 else jogo.perto
	if msg != "":
		frase(msg,576,555,20,OURO)
	draw_rect(Rect2(0,600,1152,48),Color("080c19ce"))
	frase("A D   mover       Espaço   pular       J   atacar       K   rolar       E   interagir       R   retornar",576,630,16)
	if pausa or jogo.fim or l.vida==0:
		draw_rect(Rect2(0,0,1152,648),Color("080d1ad9"))
		frase("A prisão ficou para trás" if jogo.fim else ("A queda de Lyra" if l.vida==0 else "Pausa"),576,303,36,OURO)
		frase("R   Jogar novamente" if jogo.fim else ("R   Voltar ao último ponto" if l.vida==0 else "P   Continuar"),576,369)
