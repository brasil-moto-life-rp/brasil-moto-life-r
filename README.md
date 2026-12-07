# BRASIL MOTO LIFE RP — Etapa 1

Godot 4.2+ (GDScript). Nenhum modelo externo: tudo é gerado por código.

## Como abrir
1. Instale o Godot 4.2 ou mais novo.
2. Importe a pasta (arquivo `project.godot`).
3. Aguarde a importação e aperte F5 (rodar).

## Controles
- PC: WASD/setas = andar/acelerar/direção, ESPAÇO = freio, E = subir/descer, botão direito do mouse + arrastar = câmera.
- Celular: joystick à esquerda, FREIO e SUBIR/DESCER à direita, arraste o lado direito da tela para girar a câmera.

## O que testar
1. Ao abrir: personagem ao lado da moto, câmera atrás.
2. Joystick/WASD: personagem anda e balança braços/pernas.
3. Chegar perto da moto e tocar SUBIR: piloto aparece na moto.
4. Acelerar (joystick para cima), virar, frear. Moto inclina nas curvas.
5. Parar (menos de 7 km/h) e tocar DESCER.

## Gerar o APK (nuvem, pelo celular)
Veja `.github/workflows/android.yml`. Resumo: criar repositório no GitHub, enviar estes arquivos,
abrir Actions > "Gerar APK Android" > Run workflow, baixar o artefato `brasil-moto-life-rp-apk`
(zip com o .apk), instalar no Android permitindo "fontes desconhecidas".
