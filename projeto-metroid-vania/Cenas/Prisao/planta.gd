extends RefCounted

const TITULOS := ["Fosso das celas","Complexo dos drows","Aposentos dos drows"]
const TAM := [Vector2i(2000,1126),Vector2i(4000,2252),Vector2i(2500,1408)]
const INICIO := Vector2(227,718)
const CABINE := Vector2(1104,728)
const APOIOS := [[936,1040,340]]
# Piso em coordenadas do cenário. O quarto valor limita a altura livre dos interiores.
const PISOS := [
	[[20,718,522],[586,709,166],[1016,728,176],[1550,707,166],[1760,708,186],
	[706,501,166],[584,306,166],[1438,500,163],[1556,305,174],[700,917,158],[1446,917,160],[936,1040,340]],
	[[60,307,318,248],[110,1139,2262,269],[2458,665,1478,346],[2610,1162,1275,282],[1265,1714,1190,370],[2750,1717,994,345],[114,2149,3620,206]],
	[[55,923,2390,370],[810,430,1630,340],[634,1280,1495,307]]
]
const GUARDAS := [[],[[950,1139],[1770,1139],[2100,1714],[3450,665]],[[508,923],[1250,1280]]]
const NOMES := [
	[[265,794,"01  Cela de Lyra"],[647,250,"02  Prisioneiros"],[1104,492,"03  Elevador"],[1790,780,"Corredor"],[1104,1110,"Checkpoint"]],
	[[218,371,"10  Saída"],[1270,800,"04  Corredor subterrâneo"],[3160,232,"05  Armazém do carcereiro"],[3230,809,"06  Aposentos"],[3230,1292,"07  Cozinha"],[1870,1250,"08  Posto de guarda"],[1940,1870,"09  Galeria subterrânea"]],
	[[252,480,"Guarita"],[680,410,"Dormitório"],[1390,744,"Refeitório"],[2195,735,"Capela"],[1370,143,"Biblioteca"],[2180,135,"Comandante"],[1070,1367,"Arsenal"],[1860,1367,"Depósito"]]
]
# Passagens bidirecionais. Nome na origem, posição, nome no destino, posição.
const ROTAS := [
	[],
	[["Descer ao túnel",Vector2(215,1139),"Subir ao corredor",Vector2(215,2149)],
	["Subir à saída",Vector2(433,1139),"Descer ao corredor",Vector2(303,307)],
	["Ir ao posto",Vector2(1280,1139),"Voltar ao corredor",Vector2(1380,1714)],
	["Subir ao armazém",Vector2(2240,1139),"Voltar à patrulha",Vector2(2575,665)],
	["Seguir para a guarita",Vector2(2010,1139),"Retornar à patrulha",Vector2(2705,1162)],
	["Descer a escada",Vector2(1520,1714),"Subir ao posto",Vector2(1520,2149)],
	["Descer à galeria",Vector2(3165,1717),"Subir à cozinha",Vector2(3165,2149)],
	["Seguir à cozinha",Vector2(2350,1714),"Seguir ao arsenal",Vector2(2850,1717)]],
	[["Descer ao arsenal",Vector2(708,923),"Subir ao dormitório",Vector2(708,1280)],
	["Descer ao depósito",Vector2(1595,923),"Subir ao salão",Vector2(1595,1280)],
	["Examinar passagem",Vector2(1000,923),"Voltar pelo duto",Vector2(1000,430)],
	["Subir à biblioteca",Vector2(1820,923),"Voltar ao salão",Vector2(1820,430)]]
]
