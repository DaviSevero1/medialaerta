# Solução do Erro de Build

## Problema Identificado

O erro de build do Gradle estava ocorrendo porque:

1. **Plugin do Google Services estava ativo** no `build.gradle.kts`
2. **Arquivo `google-services.json` não existe** (Firebase não configurado)
3. O plugin do Google Services **requer** o arquivo `google-services.json` para funcionar

## Solução Aplicada

### 1. Removido o plugin do Google Services (temporariamente)

**Arquivo: `android/app/build.gradle.kts`**
- Comentado o plugin `com.google.gms.google-services`
- O app agora pode compilar sem o Firebase configurado

**Arquivo: `android/settings.gradle.kts`**
- Comentado a declaração do plugin no settings

### 2. Firebase inicialização opcional

**Arquivo: `lib/main.dart`**
- O código já tinha try-catch para inicialização do Firebase
- Agora mostra mensagens claras quando o Firebase não está configurado
- O app funciona mesmo sem Firebase (mas sem sincronização em tempo real)

## Como Compilar Agora

```bash
# Limpar build anterior
flutter clean

# Instalar dependências
flutter pub get

# Compilar e executar
flutter run
```

## Para Habilitar Firebase (Opcional)

Quando quiser usar Firebase:

1. **Criar projeto no Firebase Console**
   - Acesse: https://console.firebase.google.com/
   - Crie um novo projeto

2. **Adicionar apps Android/iOS**
   - Android: Package name: `com.example.medialerta`
   - iOS: Bundle ID (verificar no Xcode)

3. **Baixar arquivos de configuração**
   - Android: `google-services.json` → colocar em `android/app/`
   - iOS: `GoogleService-Info.plist` → colocar em `ios/Runner/`

4. **Habilitar plugin do Google Services**
   
   **Arquivo: `android/settings.gradle.kts`**
   ```kotlin
   plugins {
       // ... outros plugins
       id("com.google.gms.google-services") version "4.4.2" apply false
   }
   ```
   
   **Arquivo: `android/app/build.gradle.kts`**
   ```kotlin
   plugins {
       // ... outros plugins
       id("com.google.gms.google-services")
   }
   ```

5. **Configurar Firestore**
   - No Firebase Console, ative o Firestore Database
   - Configure as regras de segurança (modo de desenvolvimento inicial)

6. **Recompilar**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

## Status Atual

✅ **App compila sem Firebase**
✅ **Notificações locais funcionam** (não dependem do Firebase)
✅ **Interface completa implementada**
⚠️ **Sincronização em tempo real** só funciona com Firebase configurado

## Testando sem Firebase

O app pode ser testado sem Firebase, mas:
- ❌ Não haverá sincronização entre dispositivos
- ❌ Dados não serão salvos no Firestore
- ✅ Notificações locais funcionam normalmente
- ✅ Interface completa disponível

Para testar completamente, configure o Firebase seguindo os passos acima.

