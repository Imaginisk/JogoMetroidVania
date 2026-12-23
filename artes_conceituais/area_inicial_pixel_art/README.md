# Lyria — estudo de direção de arte pixel art 16×16 / 32×32

Uma proposta de conversão visual dos três mapas iniciais, preservando a história, a estrutura da prisão e a progressão até a floresta. As imagens são conceitos panorâmicos em PNG (2172 × 724 px), não tilesets recortados ou sprites finais. A aparência dos pixels é ilustrativa: a grade nativa e a paleta exata deverão ser validadas ao produzir os assets.

## Mapa 01 — Prisão antimagia e poço
![Prisão](pixel_mapa_01_prisao.png)

## Mapa 02 — Caverna inferior
![Caverna](pixel_mapa_02_caverna.png)

## Mapa 03 — Floresta subterrânea
![Floresta](pixel_mapa_03_floresta.png)

## Especificação pretendida para a produção

| Elemento | Dimensão nativa proposta |
|---|---|
| Tiles de terreno | 16 × 16 px |
| Conjuntos maiores de terreno e decoração | 32 × 32 px ou múltiplos de 16 |
| Lyria | quadro de 32 × 32 px; silhueta com aproximadamente 16–24 px de largura |
| Inimigos pequenos | 16 × 16 px |
| Inimigos comuns | 32 × 32 px |
| Chefes e cenários maiores | múltiplos de 16 px |
| Resolução lógica inicial da câmera | 320 × 180 px (16:9), ajustar em teste |

Paleta baseada em azul ardósia, ciano de iluminação, madeira desaturada e verde na floresta. Usar clusters consistentes de pixels, formas legíveis, sombreamento discreto e filtragem nearest-neighbor com escala inteira. Os fundos podem compor camadas separadas e parallax. As artes não têm colisões, sprites animados nem grade validada; a produção de assets nativos e testes de travessia serão etapas seguintes, após escolher a direção visual.

[Comparar com as artes ilustradas](../area_inicial/README.md)
