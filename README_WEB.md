# Versão Web (Chrome / Android) — como publicar

Usa Godot 4.3 com o renderizador Compatibility (WebGL 2) e exportação Web sem threads,
que funciona em hospedagem simples como o GitHub Pages.

1. Crie um repositório público no GitHub e envie todos os arquivos deste projeto (mantendo as pastas).
2. Repositório > Settings > Pages > Source: **GitHub Actions**.
3. Aba Actions > "Publicar versão Web" > Run workflow (também roda a cada envio na branch main).
4. Ao terminar, o endereço aparece no passo "deploy":
   https://SEU-USUARIO.github.io/NOME-DO-REPOSITORIO/
5. Abra no Chrome do celular. Toque em TELA para tela cheia.

Observações
- O salvamento (user://save.json) fica no armazenamento do navegador.
- Se o jogo não carregar, confira se o Chrome está atualizado e com WebGL 2 ativo (chrome://gpu).
- O mesmo projeto gera o APK pelo workflow "Gerar APK Android".
