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
