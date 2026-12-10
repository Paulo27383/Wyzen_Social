# WYZEN KILLER — arquitetura técnica

## Direção do produto
Jogo 2D de ação com vista lateral, inspirado em jogos de ação e exploração, sem copiar personagens, mapas, história, música ou assets de GTA/Killer Bean. A referência a San Andreas significa variedade de atividades, missões, zonas exploráveis, vida/armadura, veículos como possibilidade futura e progressão — adaptada ao formato lateral 2D.

## Regras inegociáveis
- Jogabilidade offline; sem login, servidor, anúncios, compras online ou chamadas de rede.
- Sem IA generativa ou modelos de IA no jogo. Inimigos usam máquinas de estados e padrões determinísticos/programados.
- Três secções e 20 níveis.
- 20 munições, uma desbloqueada por nível concluído.
- Guardar progresso localmente no dispositivo.
- Android como plataforma prioritária; controlos táteis e desempenho em aparelhos modestos.

## Sistemas e scripts
| Ficheiro | Responsabilidade |
|---|---|
| scripts/main.gd | Cena principal, coordenação e HUD |
| scripts/player_health.gd | Vida, dano, cura, armadura e morte |
| scripts/trap.gd | Armadilhas com dano e tempo de ativação |
| scripts/ammo_catalog.gd | Catálogo de 20 munições e desbloqueios |
| scripts/progression.gd | 20 níveis, 3 secções e dificuldade |
| scripts/save_manager.gd | Gravação local com ConfigFile |
| scripts/enemy_brain.gd | Estados simples programados para inimigos |

## Vida e combate
Vida inicial: 100. Armadura inicial: 0. Energia inicial: 100. Dano de armadilhas e inimigos é configurável. Kits médicos restauram vida sem ultrapassar 100. Armadura absorve primeiro parte do dano. Ao chegar a zero, o jogador morre e pode reiniciar no checkpoint.

## Armadilhas planeadas
- Espinhos no chão: dano ao contacto.
- Mina de proximidade fictícia: ativa por distância e explode após aviso visual.
- Laser: feixe temporizado que alterna entre seguro e perigoso.
- Barril explosivo: explode quando atingido.
- Plataforma que cai: dá aviso antes de ceder.
- Torreta automática: dispara em intervalos programados (não usa IA).

## Estrutura de progressão
Secção 1: níveis 1–7; chefe no 7.
Secção 2: níveis 8–14; chefe no 14.
Secção 3: níveis 15–20; chefe final no 20.

## Estado real
O repositório contém um protótipo inicial. Os scripts desta arquitetura são módulos-base e ainda precisam de integração nas cenas, testes de execução no Godot e exportação APK. Não declarar o jogo pronto antes dessas etapas.
