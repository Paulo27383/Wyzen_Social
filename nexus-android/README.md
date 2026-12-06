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
gradle assembleDebug
```
O APK de debug deverá ser criado em `app/build/outputs/apk/debug/app-debug.apk`.

## Estado real
A versão 0.1.0 contém uma interface nativa e um planeador determinístico local. Não inclui ainda modelo generativo, memória persistente, agentes executores, conectividade backend, nem build verificado. O próximo marco é adicionar testes e validar a compilação em CI antes de integrar um modelo no dispositivo.
