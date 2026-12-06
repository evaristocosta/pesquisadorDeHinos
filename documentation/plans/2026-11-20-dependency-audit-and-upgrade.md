# Dependency Audit & Upgrade — 2026-11-20

## Resultado

A atualização principal das dependências do Flutter/Dart e da ferramenta Android foi validada.

## Alterações aplicadas

- Atualizados `cupertino_icons`, `package_info_plus`, `firebase_core`, `firebase_analytics` e `firebase_messaging` no `pubspec.yaml`.
- Dependências já preparadas nas fases anteriores mantidas: `sqflite`, `path`, `url_launcher`, `tutorial_coach_mark`, `shared_preferences` e `flutter_lints`.
- Atualizado Kotlin para `2.3.20` em `android/settings.gradle.kts` para compatibilidade com os artefatos Kotlin 2.4 exigidos pelos plugins Firebase atuais.
- Mantidos Gradle 9.1.0 e AGP 8.11.1 temporariamente: AGP 9.0.1 ainda apresentou incompatibilidade de API entre sua extensão decorada e o Flutter Gradle Plugin nesta versão do SDK.
- Removidas as propriedades de Jetifier/deprecadas aplicadas anteriormente em `gradle.properties`.
- Android NDK mantido em `27.0.12077973`, por ser a versão instalada no ambiente; os plugins não exigiram compilação nativa incompatível.

## Validação

- `flutter pub get`: concluído com sucesso.
- `flutter test`: 1 teste, todos aprovados.
- `flutter analyze`: nenhum erro ou warning identificado; restam 108 avisos informativos de estilo legado (nomes de arquivos, `print`, `new`, tipos implícitos e outros lint rules).
- `flutter build appbundle --release`: concluído com sucesso.
- Artefato gerado em `build/app/outputs/bundle/release/app-release.aab` (aproximadamente 53,6 MB).

## Pendências futuras

- Migrar Gradle/AGP/Kotlin para AGP 9 quando o Flutter Gradle Plugin utilizado pela instalação estiver compatível com a nova DSL de AGP 9.
- Instalar o NDK 28.2.13676358 caso o SDK Manager passe a disponibilizá-lo no ambiente atual, e alinhar `ndkVersion` a essa versão.
- Reduzir gradualmente os 108 avisos informativos do analyzer sem alterar a arquitetura existente.
- Executar teste físico ou em emulador para Firebase, mensagens em foreground/background e exibição da versão do aplicativo.
