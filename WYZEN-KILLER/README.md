# WYZEN KILLER

Jogo de ação 2D lateral, offline, com Android como plataforma prioritária. Construído em Godot 4 / GDScript, sem serviços online e sem IA dentro do jogo.

## Conteúdo de campanha
- 20 níveis em 3 secções: Sobrevivência (1–7), Guerra (8–14) e Destruição (15–20).
- Chefes nos níveis 7, 14 e 20.
- Missões e objetivos definidos por nível em `data/campaign_levels.json`.
- Dificuldade escalada com vida e velocidade dos inimigos.

## Sistemas de jogo
- 20 munições disponíveis desde o nível 1.
- Três vidas por nível, checkpoints e invulnerabilidade temporária após dano.
- Moedas infinitas.
- Códigos de combinação offline.
- Armadilhas com temporização, projéteis com efeitos, partículas e chefes.
- Progresso gravado localmente em `user://wyzen_killer_save.json`.
- Música ambiente sintetizada e efeitos sonoros gerados localmente.
- Arte vetorial SVG original para protagonista, inimigo, chefe, ícone e ecrã inicial.

## Controlos
| Ação | Teclado | Ecrã tátil |
|---|---|---|
| Mover | A/D ou setas | ◀ / ▶ |
| Saltar | Espaço / W | SALTO |
| Disparar | J | FOGO |
| Esquiva | K | ESQ |
| Munição anterior/seguinte | Q / E | − / + |
| Continuar ou repetir | Enter / R | — |

## Códigos secretos
- Poder WYZEN: esquerda, direita, esquerda, direita, fogo.
- Recuperação total: cima, cima, baixo, baixo, salto.
- Velocidade extrema: direita, direita, esquerda, esquerda, esquiva.
- Mestre das munições: fogo, salto, fogo, salto, cima.
- Finalizador: baixo, direita, baixo, direita, fogo.

## Abrir o projeto
1. Instala Godot 4.3 ou compatível.
2. Abre a pasta do repositório no Godot.
3. Executa `scenes/main.tscn`.

## Testes
O GitHub Actions valida o JSON da campanha, importa o projeto e executa testes de lógica:
`godot --headless --path . --script tests/test_campaign.gd`.

## Arte do protagonista
O protagonista usa uma ilustração vetorial original de corpo inteiro, com armadura azul, visor luminoso e arma futurista. Esta arte substitui o desenho provisório anterior; não representa ainda uma reprodução fiel de uma fotografia pessoal.

## APKs Android Release
O `codemagic.yaml` na raiz do repositório prepara dois APKs Android Release separados no mesmo build:
- `WYZEN-KILLER-Release.apk` — jogo completo, com a campanha de 20 níveis.
- `WYZEN-CYBER-OPS-Release.apk` — aplicação autónoma que abre diretamente a consola Cyber Ops.

Liga o repositório GitHub ao Codemagic, usa o ficheiro de configuração `codemagic.yaml` da raiz e inicia o workflow `wyzen-killer-android-release`. Os dois APKs ficam nos artefactos do mesmo build. A chave de assinatura é temporária: cada compilação recebe uma chave diferente, por isso uma versão futura pode exigir desinstalar a anterior antes de instalar a nova. Para atualizações instaláveis por cima da versão anterior, será necessário configurar uma keystore permanente e guardar os segredos no Codemagic.
