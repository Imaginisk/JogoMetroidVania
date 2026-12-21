# Lyra • Sala da Lua

Abra `projeto-metroid-vania/project.godot` e pressione F5. Use as setas para andar, espaço para pular e R para reiniciar. Pule sobre o guarda para liberar a sala. Um toque lateral devolve Lyra à plataforma inicial.

A cena principal é `Cenas/sala.tscn`. As cenas iniciais continuam em `Cenas/game.tscn` e `Cenas/game2.tscn`.

## Teste no navegador

A exportação foi testada com Godot 4.7.2 e os modelos de exportação da mesma versão. O projeto original declara a versão 4.8. Na raiz do repositório, execute os comandos abaixo com Godot instalado e disponível no terminal.

```sh
mkdir -p build
godot --headless --path projeto-metroid-vania --import
godot --headless --path projeto-metroid-vania --export-release Web ../build/index.html
python3 -m http.server 3000 --directory build --bind 127.0.0.1
```

Abra http://127.0.0.1:3000 em um navegador com WebGL 2. O perfil Web usa uma única thread.
