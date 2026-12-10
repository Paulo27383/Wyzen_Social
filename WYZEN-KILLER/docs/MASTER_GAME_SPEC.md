# WYZEN KILLER — documento mestre do jogo

Este documento reúne os requisitos confirmados pelo criador. Nenhum requisito abaixo deve ser removido sem autorização explícita.

## 1. Identidade e plataforma
- Nome: WYZEN KILLER.
- Jogo original de ação e exploração 2D, vista lateral.
- Inspirado no ritmo de ação e na variedade de atividades de jogos como Killer Bean e GTA: San Andreas, sem copiar personagens, mapas, história, marcas, música ou recursos protegidos.
- Protagonista: WYZEN, personagem original baseado na fotografia fornecida pelo criador: jovem de pele castanha, gorro cinzento com detalhes alaranjados, casaco azul-escuro, camisola branca, calças de ganga e bolsa vermelha transversal. Criar sprite próprio com animações.
- Android prioritário, otimizado para telemóveis modestos (incluindo 4 GB RAM).
- Jogo integralmente offline após instalação. Sem login, multiplayer, servidores, anúncios, telemetria, compras reais ou dependência de internet.
- Sem inteligência artificial integrada: inimigos, chefes, patrulhas e armadilhas usam lógica local programada, máquinas de estados e padrões determinísticos.

## 2. Campanha e progressão obrigatórias
- Exatamente 3 secções e 20 níveis.
- Secção 1: Sobrevivência, níveis 1–7; chefe no nível 7.
- Secção 2: Guerra, níveis 8–14; chefe no nível 14.
- Secção 3: Destruição, níveis 15–20; chefe final no nível 20.
- Dificuldade crescente a cada nível: resistência, velocidade, quantidade e frequência de ataque dos inimigos, complexidade das armadilhas e desenho dos percursos.
- Decisão confirmada pelo criador: todas as 20 munições ficam desbloqueadas e disponíveis desde o nível 1. Nenhuma munição fica bloqueada por progressão.
- Checkpoints e possibilidade de repetir níveis desbloqueados.
- Missões principais, objetivos secundários, colecionáveis e zonas secretas.

## 3. As 20 munições
1 Normal; 2 Rápida; 3 Pesada; 4 Perfurante; 5 Explosiva; 6 Incendiária; 7 Congelante; 8 Elétrica; 9 Ricochete; 10 Tripla; 11 Plasma; 12 Tóxica; 13 Fragmentação; 14 Laser; 15 Magnética; 16 Perseguidora; 17 Tempestade; 18 Nuclear fictícia; 19 Antimatéria fictícia; 20 Suprema.
Cada tipo deve ter comportamento visual e mecânico distinto, efeitos e equilíbrio próprios. As 20 estão disponíveis desde o início; a campanha pode desbloquear melhorias, skins, efeitos e desafios de domínio, mas nunca bloquear o acesso às munições.

## 4. Vida, defesa e sobrevivência
- Cada nível começa com exatamente 3 vidas/tentativas. O contador de vidas aparece no HUD; ao perder uma vida, o jogador reaparece no checkpoint com saúde restaurada. Ao perder as 3 vidas, surge Game Over e opção de reiniciar o nível.
- Cada vida tem 100 pontos de saúde, apresentados numericamente e por barra no HUD.
- Dano recebido de tiros, inimigos, quedas e armadilhas.
- Armadura separada da vida; absorve dano primeiro.
- Energia para corrida e habilidades; a energia é ilimitada conforme a decisão do criador, sem impedir movimentos por falta de energia.
- Kits médicos e pontos de recuperação.
- Animações e feedback de dano; invulnerabilidade curta após ser atingido para evitar dano contínuo injusto.
- Ao chegar a zero de vida, morte, ecrã de fim de jogo e reinício no checkpoint.

## 5. Armadilhas obrigatórias
- Espinhos de chão.
- Minas fictícias de proximidade com aviso visual/sonoro e temporizador.
- Lasers que alternam entre ativo e inativo.
- Barris explosivos ativados por disparos.
- Plataformas que cedem após aviso.
- Torres automáticas com padrões de disparo programados.
- Armadilhas devem ter colisão, dano, feedback e regras previsíveis; dificuldade aumenta ao longo dos níveis.

## 6. Economia — decisão confirmada
- Moedas infinitas desde o início: saldo representado como ∞, nunca diminui e não tem limite.
- Compras dentro do jogo não podem cobrar dinheiro real.
- Loja local offline para roupas, armas visuais, melhorias, veículos e decoração.
- O saldo infinito deve continuar após fechar e reabrir o jogo; guardar apenas a preferência/estado, não simular um saldo finito.

## 7. Exploração e conteúdo extra
Elementos adicionais aprovados para enriquecer a experiência, sem retirar os requisitos acima:
- Cidade 2D dividida em bairros/zonas com entradas, becos, telhados e interiores selecionados.
- Veículos dirigíveis em segmentos próprios e garagens.
- Missões principais e secundárias, contratos, resgates fictícios, corridas e desafios de tiro.
- Casas/abrigos, lojas, oficina e garagem acessíveis offline.
- Personagens não jogáveis com diálogos escritos e rotinas programadas.
- Colecionáveis, baús, áreas secretas, conquistas locais e recordes pessoais.
- Personalização de roupa, cores, acessórios e aparência do protagonista.
- Arsenal selecionável e roda/menu rápido de armas.
- Música e efeitos originais ou licenciados, com opção de volume e silêncio.
- Modo treino, pausa, tutorial, mapa local e galeria de itens.
- Dificuldades selecionáveis apenas se não reduzirem a campanha obrigatória de 20 níveis.

## 8. Controlos Android
- Analógico/d-pad virtual esquerdo para mover.
- Botões de salto, corrida, disparo, esquiva, interação e troca de arma.
- Botões redimensionáveis e opção de reposicionar.
- Suporte a pausa e retoma.
- Interface adaptada a diferentes resoluções e orientação horizontal.

## 9. Guardar dados
- Gravação local no dispositivo: nível desbloqueado, nível atual, munições, pontuação, colecionáveis, opções e progresso de missões.
- Sem cloud save e sem sincronização online.
- A carteira de moedas é sempre infinita em todas as sessões.

## 10. Direção técnica
- Godot 4, GDScript e renderer Compatibility para maior compatibilidade Android.
- Scripts separados por responsabilidade: jogador, saúde, inimigos, armadilhas, munições, progressão, economia, missões, save local, veículos e HUD.
- Não usar recursos de rede ou plugins de IA dentro do jogo.
- Otimizar sprites, efeitos, colisões e memória para Android de entrada/intermédio.

## 11. Critérios de aceitação antes de chamar o jogo de concluído
- Os 20 níveis existem e podem ser concluídos.
- As 3 secções e 3 chefes funcionam.
- Todas as 20 munições estão disponíveis desde o nível 1 e têm diferenças reais; nenhuma é bloqueada pela progressão.
- Três vidas por nível, vida/armadura, dano, cura, morte e checkpoints foram testados.
- Códigos secretos e combos funcionam offline e são apresentados num guia desbloqueável.
- Todos os tipos de armadilha causam os efeitos esperados.
- Carteira apresenta ∞ e compras não reduzem o saldo.
- Progresso permanece depois de fechar e reabrir o jogo.
- O jogo funciona sem ligação à internet, inclusive no modo avião.
- Controlos táteis testados num Android real.
- APK de release exportado e instalado com sucesso.

## 12. Estado honesto do projeto
Este documento é a especificação completa e obrigatória. A presença de um requisito nesta lista não significa que esteja implementado. O protótipo atual é inicial; cada sistema deve ser codificado, integrado e testado antes de ser declarado concluído.
