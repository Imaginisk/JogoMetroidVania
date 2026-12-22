# Lyra • Prisão da Umbraterra

A cena principal `Cenas/Prisao/prisao.tscn` carrega três áreas contínuas. Use F5 na pasta `projeto-metroid-vania`. A Sala da Lua permanece em `Cenas/sala.tscn` e pode ser aberta com F6.

- A/D ou setas para andar, Espaço para saltar, J para atacar, K para rolar no chão ou avançar uma vez por salto, E para interagir, L para alternar de arma após abrir o arsenal.
- M ou Tab abre a planta do nível com a posição da Lyra. O liga ou desliga o áudio, P pausa e R retorna ao último ponto. Depois de concluir a área, R inicia uma partida nova.
- O progresso da prisão fica em `user://umbraterra_v3.cfg`, separado do progresso da Sala da Lua. A entrada em outra área e os descansos registram o ponto de retorno.

## Teste do Fosso das Celas

Abra `Cenas/Prisao/Fosso/teste.tscn` com F6 para jogar só a primeira sala. Pressione T durante a partida para mostrar ou ocultar os tiles. Nesse teste, o elevador retorna ao início após a subida e o progresso da campanha fica isolado. O jogo normal mantém a transição às galerias.

Edite os 11 pisos em `Cenas/Prisao/Fosso/revestimento.tscn` com a paleta compartilhada `paleta.tres`. A cabine continua móvel e separada. As colisões são definidas na planta da prisão. Ao alterar um piso, confira sua largura e posição com o teste abaixo em Linux, após importar o projeto.

```sh
LYRA_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 30 godot --headless --fixed-fps 60 --script Testes/revestimento.gd
```

## Abismo

O fosso mede 3000 × 1689, o complexo 6000 × 3378 e os aposentos 3750 × 2112. A câmera antecipa o movimento e permite olhar para baixo segurando S. A trilha e os efeitos em `assets/audio` foram sintetizados para o jogo. Na Web, clique no jogo para ativar o áudio. A versão anterior mantém seu próprio arquivo de progresso.

## Percurso

1. No fosso, o selo na cela superior à esquerda abre um atalho entre o corredor e o armazém. Para prosseguir, avance pela direita e salte até a cabine central. Se cair, chame a cabine com E sob as correntes. O elevador é a única saída da primeira área.
2. Nas galerias, a grade final fica junto ao elevador. Siga para a direita. Use E junto aos pontos dourados para atravessar as passagens. A última passagem à direita no corredor leva ao armazém e ao carcereiro com a chave. O posto de guarda contém o martelo que rompe a rocha na galeria inferior. A passagem para a guarita leva à entrada dos aposentos.
3. Nos aposentos, suba do dormitório até a biblioteca, examine a passagem do duto e busque a relíquia do comandante. A capela recupera vida. Pelo depósito há um atalho para a cozinha. Volte à grade com a chave para concluir.

## Manutenção

`planta.gd` define dimensões, limites dos patamares, legendas e pontos de patrulha. `arte.gd` combina a pintura de cada área com objetos dos atlas e partículas. `painel.gd` desenha o mapa e o HUD. `prisao.gd` organiza encontros, itens, viagens e salvamento. As três áreas compartilham o controlador e são carregadas uma por vez.

Os atlas, o terreno, a paralaxe e os objetos de `assets/` vieram de [Imaginisk/Lyria-Metroidvania](https://github.com/Imaginisk/Lyria-Metroidvania/tree/069b175/assets). As três pinturas contínuas em `assets/abismo` (fosso, galerias e quartos) foram geradas para acompanhar a composição dos mapas de referência. Os pisos e os limites físicos ficam em coordenadas de mundo na planta. Os sprites dos atores permanecem em `Cenas/sprites`.

Depois da importação, execute na pasta do projeto com dados isolados.

```sh
LYRA_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 30 godot --headless --fixed-fps 60 --script Testes/fosso.gd
```

O teste usa comandos de movimento até embarcar na cabine e posiciona Lyra em pontos específicos para verificar os demais eventos. A derrota do chefe é simulada com dano direto.

---

# Lyra • Sala da Lua

Abra `projeto-metroid-vania/project.godot` e pressione F5. Espaço inicia ou retoma o último checkpoint. Os dados ficam em `user://lua.cfg` e dependem do armazenamento local do navegador na Web.

| Ação | Teclado | Controle padrão Xbox |
|---|---|---|
| Andar e correr | Setas ou A/D | Direcional ou analógico esquerdo |
| Agachar | Baixo ou S | Direcional para baixo |
| Pular | Espaço | A |
| Golpear | J | X |
| Rolar | K ou Shift | B |
| Trocar de arma | L | Botão superior direito |
| Entrar | E | Y |
| Pausar | P ou Esc | Start |
| Reduzir efeitos | O | Botão superior esquerdo |
| Repetir sala | R | Back |

Pule sobre o Guarda ou ataque de frente. Golpes de espada em sequência aceleram. O contato lateral causa dano. Ao liberar a Sala da Lua, use L para equipar o martelo. Entre pela porta à direita no piso inferior com E. Na Torre das Cinzas, derrote o Guarda e golpeie o selo da direita com o martelo para acessar a Cripta. Vença ali para ganhar um ponto de vida permanente. As portas da esquerda permitem voltar.

## Organização

A cena principal continua em `Cenas/sala.tscn`. As três áreas usam essa composição com diferentes plataformas, cores e dificuldade. `Cenas/Atores` contém as cenas independentes, regras de movimento, combate e recursos SpriteFrames. `ambiente.gd` adiciona os efeitos e o revestimento dos pisos ao cenário original. As cenas antigas e o controlador inicial continuam no projeto.

## Regressão no Linux

Após importar os recursos, execute na pasta do projeto com dados temporários para proteger seu progresso.

```sh
LYRA_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 30 godot --headless --fixed-fps 60 --script Testes/regressao.gd
```

## Teste no navegador

A exportação foi testada com Godot 4.7.2 e os modelos de exportação da mesma versão. O projeto original declara a versão 4.8. Na raiz do repositório, execute os comandos abaixo com Godot instalado e disponível no terminal.

```sh
mkdir -p build
godot --headless --path projeto-metroid-vania --import
godot --headless --path projeto-metroid-vania --export-release Web ../build/index.html
python3 -m http.server 3000 --directory build --bind 127.0.0.1
```

Abra http://127.0.0.1:3000 em um navegador com WebGL 2. O perfil Web usa uma única thread.
