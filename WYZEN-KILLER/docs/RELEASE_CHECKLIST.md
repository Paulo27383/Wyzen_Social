# WYZEN KILLER — preparação de lançamento

## Sistemas implementados
- [x] Catálogo dos 20 níveis e três secções.
- [x] Missões, objetivos e chefes nos níveis 7, 14 e 20.
- [x] Cena principal integrada com progressão, gravação, arsenal e vidas.
- [x] 20 munições disponíveis desde o nível 1.
- [x] Moedas infinitas.
- [x] Códigos secretos e finalizador.
- [x] Armadilhas básicas e efeitos visuais.
- [x] Controlos de teclado e zonas táteis.
- [x] Áudio procedural offline.
- [x] Sprites SVG originais para herói, inimigo e chefe.
- [x] Ícone da aplicação e splash screen.
- [x] Testes automáticos de campanha, arsenal, vidas e carteira.
- [x] Workflow de validação Godot.
- [x] Workflow de exportação Android Release condicionado a keystore.

## Validação
- [ ] Revalidar no GitHub Actions: a execução #11 terminou como success, mas os logs continham erros de parser; esses erros foram corrigidos e o workflow agora verifica logs.
- [ ] Executar novamente validação automática e confirmar carregamento da cena principal após as correções.
- [ ] Testar 20 níveis de ponta a ponta e corrigir bugs de equilíbrio.
- [ ] Testar modo offline, áudio, gravação e controlos em Android físico.

## Qualidade e distribuição ainda pendentes
- [ ] Substituir os SVG de protótipo por arte final de produção e criar protagonista fiel à referência.
- [ ] Produzir animações e cenários finais exclusivos para os biomas.
- [ ] Implementar e equilibrar todos os efeitos individuais de munição.
- [ ] Adicionar ícone e splash screen finais.
- [ ] Configurar os segredos `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` e `ANDROID_KEY_ALIAS` nas definições do repositório.
- [ ] Executar o workflow manual `WYZEN KILLER - Android Release`.
- [ ] Instalar e validar o APK assinado num telefone Android.

## Aviso
O sucesso do workflow #11 é validação de projeto e testes de lógica no commit indicado; não é uma validação de todos os níveis, nem um APK Android. Não declarar o jogo pronto para lançamento até concluir os testes e a exportação assinada.
