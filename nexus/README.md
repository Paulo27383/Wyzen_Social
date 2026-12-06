# Wyzen Nexus — primeira base

Wyzen Nexus é uma experiência Android experimental para transformar pedidos em planos de trabalho claros, com controlo humano antes de ações externas.

## Estado honesto do MVP

- Interface Android em React Native / Expo.
- Planeador local determinístico para demonstrar o fluxo de pedido → plano.
- Passos sensíveis assinalados para confirmação humana.
- Nenhum pedido é enviado para um servidor nesta versão.
- Ainda não existe modelo generativo, memória persistente, execução de ferramentas, autenticação ou integração com contas externas.

O planeador atual é uma base funcional de interface e fluxo, não deve ser apresentado como uma IA generativa.

## Executar

```bash
cd nexus
npm install
npm run typecheck
npm start
```

## Direção técnica

1. Definir uma interface de fornecedor de modelos substituível.
2. Integrar primeiro um modelo local pequeno, medindo RAM, latência e qualidade em português.
3. Criar memória opt-in com visualização, edição e eliminação pelo utilizador.
4. Implementar ferramentas isoladas com permissões mínimas e confirmação explícita.
5. Adicionar testes automatizados e pipeline Android antes de distribuir APK.

## Segurança

Nunca executar automaticamente pagamentos, compras, mensagens, publicações, eliminações ou alterações de conta. Exigir pré-visualização e confirmação explícita. Não guardar segredos no código ou no repositório.
