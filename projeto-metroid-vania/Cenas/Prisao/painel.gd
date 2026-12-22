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
		draw_rect(Rect2(0,0,1152,648),ESCURO)
		frase("U M B R A T E R R A     /     "+titulo,576,56,23,OURO)
		var escala := minf(1010.0/PL.TAM[s].x,422.0/PL.TAM[s].y)
		var pos := Vector2(576,311)-Vector2(PL.TAM[s])*escala/2
		for p in PL.PISOS[s]:
			var a := pos+Vector2(p[0],p[1])*escala
			draw_line(a,a+Vector2(p[2]*escala,0),GELO,4)
		for n in PL.NOMES[s]:
			frase(n[2],pos.x+n[0]*escala,pos.y+n[1]*escala,14)
		draw_circle(pos+l.position*escala,7,OURO)
		frase("Ponto dourado  •  Lyra          M  /  voltar",576,562,16,OURO)
		frase("Fosso das celas    /    Elevador    /    Galerias    /    Aposentos",576,601,17)
		return
	draw_rect(Rect2(0,0,1152,66),Color("070b17b0"))
	for i in l.vida_max:
		var c := Vector2(42+i*28,33)
		var pts := PackedVector2Array([c+Vector2.UP*12,c+Vector2.RIGHT*9,c+Vector2.DOWN*12,c+Vector2.LEFT*9])
		draw_colored_polygon(pts,Color("e78788") if i<l.vida else Color("3e3447"))
		draw_polyline(pts+PackedVector2Array([pts[0]]),OURO,1.5)
	frase(titulo,576,41,21,OURO)
	frase("M   Mapa     /     P   Pausa",1015,39,16)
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
