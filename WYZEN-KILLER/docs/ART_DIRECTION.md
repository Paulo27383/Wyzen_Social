# WYZEN KILLER — direção artística e qualidade visual

## Objetivo visual obrigatório
O mundo deve parecer vivo, acolhedor, colorido e convincente — nunca uma cidade cinzenta, vazia, repetitiva ou visualmente pobre. A referência é uma cidade contemporânea com aparência realista estilizada, adaptada a um jogo 2D de vista lateral. Procurar qualidade de produção indie premium, com composição cuidada, iluminação, profundidade e animação fluida.

## Paleta e ambiente
- Céus com gradientes naturais e variações de hora do dia: manhã dourada, tarde clara, pôr do sol e noite com iluminação urbana.
- Vegetação verde com variações de tons, árvores, jardins, canteiros e vasos.
- Fachadas com cores harmoniosas e materiais distintos: vidro, concreto, tijolo, madeira e metal.
- Ruas limpas e detalhadas, passeios, passadeiras, sinalização, postes, candeeiros, montras e mobiliário urbano.
- Céu, nuvens, reflexos, sombras e luzes com moderação para criar profundidade.
- Bairros visualmente diferentes: centro moderno, zona residencial, mercado movimentado, zona industrial, parque e área costeira.

## Aparência de realidade
- Perspetiva lateral com camadas de parallax para edifícios distantes, ruas médias e objetos em primeiro plano.
- Materiais com textura subtil e escala coerente; evitar excesso de ruído visual.
- Iluminação coerente com a hora e o local; sombras suaves e reflexos simples.
- Animação ambiente: folhas ao vento, nuvens, luzes, água, letreiros, veículos e NPCs com rotinas programadas.
- Pessoas e veículos com proporções consistentes e movimentos naturais.
- Interiores com decoração e iluminação própria; não repetir a mesma sala em todos os edifícios.

## Direção de arte do protagonista
- Manter os elementos reconhecíveis da fotografia de referência: gorro cinzento, casaco azul-escuro, camisola branca, jeans e bolsa vermelha transversal.
- Criar sprites próprios em vista lateral, silhueta legível e expressões coerentes.
- Animações distintas e polidas: idle, andar, correr, salto, queda, aterrar, disparar, recarregar, esquivar, sofrer dano, vitória e morte.
- A bolsa vermelha deve continuar a ser um detalhe visual de assinatura, sem logótipos de marcas.

## Interface e HUD
- HUD moderno, limpo e legível em ecrãs Android pequenos.
- Vida e armadura com indicadores separados; valores numéricos claros.
- Moedas exibidas como ∞, sem saldo finito.
- Ícones consistentes, tipografia legível e contraste acessível.
- Menus com transições discretas, sem tapar a ação desnecessariamente.
- Controlos táteis grandes, personalizáveis e com feedback visual.

## Qualidade técnica e desempenho
- Orientação horizontal, resolução interna escalável e pixel density consistente.
- Arte em camadas e atlases otimizados; evitar imagens gigantes e memória excessiva.
- Alvo de 60 FPS quando possível, com modo de desempenho para telemóveis modestos.
- Efeitos de partículas e iluminação configuráveis; reduzir efeitos sem perder legibilidade.
- Transições sem ecrãs de carregamento longos; otimizar streaming local de cenas.
- Testar em Android real, em ecrãs e níveis de desempenho diferentes.

## Critérios visuais de aprovação
1. Cada bairro deve ter identidade cromática e arquitetura própria.
2. O cenário não pode parecer vazio: incluir detalhes ambientais funcionais sem poluir a leitura.
3. Personagem, inimigos, projéteis, perigos e fundo devem distinguir-se imediatamente.
4. Não usar uma paleta monocromática como estilo global.
5. A iluminação e as cores devem manter boa leitura durante combate e armadilhas.
6. A interface deve ser consistente e profissional.
7. Fazer capturas de cada secção e rever composição, contraste e repetição antes do lançamento.

## Honestidade sobre o estado
Esta é a direção artística aprovada, não prova de que os cenários finais já estejam produzidos. A arte, sprites, animações, efeitos e otimização precisam de ser criados e testados antes de declarar qualidade final.


## Plano de produção visual — implementação
- Produzir sprites e cenários em camadas, com origem 2.5D e iluminação baked/real-time leve.
- Protagonista: modelo/sprite lateral de alta definição, atlas de animação separado por ações e estados; não ampliar um sprite pequeno para simular detalhe.
- Cenários: tiles modulares e props individuais em resolução nativa adequada a ecrãs Full HD; parallax em pelo menos três planos.
- Materiais: mapas/texturas leves e consistentes, sem ruído excessivo; reflexos e emissivos usados seletivamente.
- Animação: transições suaves, antecipação e recuperação dos movimentos, partículas curtas e legíveis.
- Pipeline: criar assets, importar no Godot, configurar filtros e compressão, montar cena de teste, capturar imagem em resolução-alvo, medir FPS/memória e rever no Android.
- Não aprovar arte apenas por mockups ou referências externas: a aprovação exige captura do jogo executado.
