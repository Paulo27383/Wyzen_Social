# WYZEN FORM LAB

Aplicação Android e API para criar links de formulários de teste autorizados, com modelos genéricos inspirados em categorias de aplicações.

## Segurança
- Todas as páginas identificam claramente o ambiente de teste.
- Não imita páginas oficiais nem usa marcas para induzir visitantes em erro.
- Não recolhe, transmite ou armazena palavras-passe.
- Email, telefone e mensagens só são recebidos com consentimento explícito.
- Submissões temporárias expiram após 1 hora.

## Estrutura
- `android/`: aplicação Android Kotlin + Jetpack Compose.
- `server/`: API Node.js.
- `.github/workflows/android-release.yml`: testes e compilação release do APK.

O GitHub Actions compila o APK; a API precisa de alojamento HTTPS próprio para gerar links públicos acessíveis fora da rede local.
