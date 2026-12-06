# Wyzen Nexus — Android nativo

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

## Estado real — versão de desenvolvimento 0.2.0
- Interface Android nativa e planeador determinístico local.
- Memória local opt-in, com adicionar, editar, apagar notas e desligar apagando tudo.
- Memória armazenada em SharedPreferences privadas da aplicação; esta implementação não cifra as notas contra um dispositivo comprometido e não deve guardar segredos.
- Testes unitários do planeador adicionados.
- Não inclui ainda modelo generativo, agentes executores, sincronização remota ou APK validado.
