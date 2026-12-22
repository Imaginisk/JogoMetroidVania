extends RefCounted

const TITULOS := ["Fosso das celas","Complexo dos drows","Aposentos dos drows"]
const TAM := [Vector2i(3000,1689),Vector2i(6000,3378),Vector2i(3750,2112)]
const INICIO := Vector2(340,1077)
const CABINE := Vector2(1656,1092)
const APOIOS := [[1404,1560,510]]
# Piso em coordenadas do cenário. O quarto valor limita a altura livre dos interiores.
const PISOS := [
	[[30,1077,795],[879,1064,249],[1524,1092,264],[2325,1060,249],[2640,1062,279],
	[1059,752,249],[876,459,249],[2157,750,244],[2334,458,261],[1050,1376,237],[2169,1376,240],[1404,1560,510]],
	[[90,460,477,372],[165,1708,3393,404],[3687,998,2217,519],[3915,1743,1912,423],[1898,2571,1785,555],[4125,2576,1491,518],[171,3224,5430,309]],
	[[82,1384,3585,555],[1215,645,2445,510],[951,1920,2242,460]]
]
const GUARDAS := [[],[[1425,1708],[2655,1708],[3150,2571],[5175,998]],[[762,1384],[1875,1920]]]
const NOMES := [
	[[398,1191,"01  Cela de Lyra"],[970,375,"02  Prisioneiros"],[1656,738,"03  Elevador"],[2685,1170,"Corredor"],[1656,1665,"Fundo do poço"]],
	[[327,556,"10  Saída"],[1905,1200,"04  Corredor subterrâneo"],[4740,348,"05  Armazém do carcereiro"],[4845,1214,"06  Aposentos"],[4845,1938,"07  Cozinha"],[2805,1875,"08  Posto de guarda"],[2910,2805,"09  Galeria subterrânea"]],
	[[378,720,"Guarita"],[1020,615,"Dormitório"],[2085,1116,"Refeitório"],[3292,1102,"Capela"],[2055,214,"Biblioteca"],[3270,202,"Comandante"],[1605,2050,"Arsenal"],[2790,2050,"Depósito"]]
]
# Passagens bidirecionais. Nome na origem, posição, nome no destino, posição.
const ROTAS := [
	[],
	[["Descer ao túnel",Vector2(322,1708),"Subir ao corredor",Vector2(322,3224)],
	["Subir à saída",Vector2(650,1708),"Descer ao corredor",Vector2(454,460)],
	["Ir ao posto",Vector2(1920,1708),"Voltar ao corredor",Vector2(2070,2571)],
	["Subir ao armazém",Vector2(3360,1708),"Voltar à patrulha",Vector2(3862,998)],
	["Seguir para a guarita",Vector2(3015,1708),"Retornar à patrulha",Vector2(4058,1743)],
	["Descer a escada",Vector2(2280,2571),"Subir ao posto",Vector2(2280,3224)],
	["Descer à galeria",Vector2(4748,2576),"Subir à cozinha",Vector2(4748,3224)],
	["Seguir à cozinha",Vector2(3525,2571),"Seguir ao arsenal",Vector2(4275,2576)]],
	[["Descer ao arsenal",Vector2(1062,1384),"Subir ao dormitório",Vector2(1062,1920)],
	["Descer ao depósito",Vector2(2392,1384),"Subir ao salão",Vector2(2392,1920)],
	["Examinar passagem",Vector2(1500,1384),"Voltar pelo duto",Vector2(1500,645)],
	["Subir à biblioteca",Vector2(2730,1384),"Voltar ao salão",Vector2(2730,645)]]
]
