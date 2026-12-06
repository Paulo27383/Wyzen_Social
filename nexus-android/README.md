# WYZEN NEXUS — Android nativo

Aplicação Android nativa em Kotlin, Jetpack Compose e Gradle. Sem Expo, React Native ou Metro.

## Compilar
Na pasta `nexus-android`:
```bash
gradle --no-daemon testDebugUnitTest
gradle --no-daemon assembleDebug
```

## Estado de desenvolvimento 0.3.1
- Interface Android nativa e planeador determinístico local.
- Memória local opt-in para notas, com edição e eliminação.
- Diagnóstico de RAM e armazenamento.
- Perfil selecionado: SmolLM2-135M-Instruct Q4_K_M, ficheiro GGUF de 105 MB.
- Transferência opcional através do DownloadManager Android; funciona em rede móvel ou Wi-Fi, sem exigir Wi-Fi, com confirmação antes de iniciar.
- Verificação SHA-256 do ficheiro após a transferência; ficheiro inválido é apagado.
- O download não é iniciado automaticamente.

## Limitações atuais
- O runtime de inferência llama.cpp ainda não está integrado.
- A aplicação ainda não gera respostas com o modelo; descarregar o GGUF não equivale a ter a IA funcional.
- SmolLM2 foi treinado principalmente para inglês; a qualidade em português pode ser limitada.
- A compilação mais recente está a ser validada pelo GitHub Actions; não declarar APK pronto até o workflow terminar com sucesso.
- A memória local não tem cifragem própria e não deve guardar segredos.
