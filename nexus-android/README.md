# WYZEN NEXUS — Android nativo

Aplicação Android nativa em Kotlin, Jetpack Compose e Gradle. Sem Expo, React Native ou Metro.

## Requisitos
- JDK 17
- Android SDK 36
- Gradle 8.13+
- Android Studio (recomendado)

## Compilar
Na pasta `nexus-android`:
```bash
gradle --no-daemon assembleDebug
```
O APK deverá ser criado em `app/build/outputs/apk/debug/app-debug.apk`.

## Testes
```bash
gradle --no-daemon testDebugUnitTest
```

## Estado real — versão de desenvolvimento 0.3.1
- Interface Android nativa e planeador determinístico local.
- Memória local opt-in, com adicionar, editar, apagar notas e desligar apagando tudo.
- Diagnóstico de RAM, memória disponível e armazenamento livre.
- Perfil experimental selecionado: SmolLM2-135M-Instruct Q4_K_M (cerca de 105 MB).
- A interface identifica claramente que o modelo ainda não está instalado e que não existe runtime de inferência integrado.
- Ainda não inclui IA generativa funcional, agentes executores, sincronização remota ou APK de release validado.
- A memória local fica em SharedPreferences privadas; não cifra as notas contra um dispositivo comprometido e não deve guardar segredos.
