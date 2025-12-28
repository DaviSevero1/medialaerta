# 🔥 Guia Completo de Configuração do Firebase

Este guia vai te ajudar a configurar o Firebase no projeto MediAlerta passo a passo.

## 📋 Pré-requisitos

- Conta Google (Gmail)
- Acesso à internet
- Projeto Flutter configurado

## 🚀 Passo 1: Criar Projeto no Firebase Console

1. **Acesse o Firebase Console**
   - Vá para: https://console.firebase.google.com/
   - Faça login com sua conta Google

2. **Criar Novo Projeto**
   - Clique em **"Adicionar projeto"** ou **"Create a project"**
   - Digite o nome: `MediAlerta` (ou outro nome de sua preferência)
   - Clique em **"Continuar"** ou **"Continue"**

3. **Configurar Google Analytics (Opcional)**
   - Você pode desabilitar o Google Analytics se não quiser usar
   - Ou deixar habilitado (recomendado)
   - Clique em **"Criar projeto"** ou **"Create project"**

4. **Aguarde a criação**
   - O Firebase vai criar o projeto (pode levar alguns segundos)
   - Clique em **"Continuar"** quando estiver pronto

## 📱 Passo 2: Adicionar App Android

1. **No painel do projeto Firebase**
   - Você verá ícones para adicionar apps (Android, iOS, Web)
   - Clique no ícone do **Android** (robô verde)

2. **Registrar App Android**
   - **Nome do pacote Android**: `com.example.medialerta`
     - ⚠️ **IMPORTANTE**: Este é o package name do seu app
     - Você pode verificar em: `android/app/build.gradle.kts` na linha `applicationId`
   - **Apelido do app** (opcional): `MediAlerta Android`
   - **Certificado de depuração SHA-1** (opcional para desenvolvimento)
   - Clique em **"Registrar app"**

3. **Baixar google-services.json**
   - Clique no botão **"Baixar google-services.json"**
   - Salve o arquivo em um local seguro

4. **Mover arquivo para o projeto**
   - Copie o arquivo `google-services.json
   - Cole em: `android/app/google-services.json`
   - ⚠️ **IMPORTANTE**: O arquivo deve estar em `android/app/` (não em `android/`)

5. **Próximos passos no Firebase**
   - Você pode pular as instruções de "Adicionar SDK" (já está no código)
   - Clique em **"Próximo"** até finalizar

## 🍎 Passo 3: Adicionar App iOS (Opcional - se for usar iOS)

1. **No painel do projeto Firebase**
   - Clique no ícone do **iOS** (maçã)

2. **Registrar App iOS**
   - **ID do pacote iOS**: Você precisa verificar no Xcode
   - **Apelido do app** (opcional): `MediAlerta iOS`
   - Clique em **"Registrar app"**

3. **Baixar GoogleService-Info.plist**
   - Clique no botão **"Baixar GoogleService-Info.plist"**
   - Salve o arquivo

4. **Mover arquivo para o projeto**
   - Abra o projeto no Xcode
   - Arraste o arquivo `GoogleService-Info.plist` para a pasta `Runner`
   - Certifique-se de marcar "Copy items if needed"

## ⚙️ Passo 4: Habilitar Serviços do Firebase

### 4.1. Firestore Database

1. **No menu lateral do Firebase Console**
   - Clique em **"Firestore Database"** ou **"Build" > "Firestore Database"**

2. **Criar banco de dados**
   - Clique em **"Criar banco de dados"** ou **"Create database"**
   - Escolha **"Começar no modo de teste"** (para desenvolvimento)
   - Selecione a localização: **"us-central"** ou **"southamerica-east1"** (Brasil)
   - Clique em **"Ativar"** ou **"Enable"**

3. **Configurar regras de segurança (Modo de Desenvolvimento)**
   - Vá em **"Regras"** ou **"Rules"**
   - Cole este código temporário (⚠️ **NÃO USE EM PRODUÇÃO**):
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /{document=**} {
         allow read, write: if request.time < timestamp.date(2025, 12, 31);
       }
     }
   }
   ```
   - Clique em **"Publicar"** ou **"Publish"**

### 4.2. Authentication (Opcional - para login por telefone)

1. **No menu lateral**
   - Clique em **"Authentication"** ou **"Autenticação"**

2. **Habilitar método de login**
   - Clique em **"Começar"** ou **"Get started"**
   - Vá em **"Sign-in method"** ou **"Método de login"**
   - Clique em **"Phone"** ou **"Telefone"**
   - Ative o toggle
   - Clique em **"Salvar"** ou **"Save"**

   ⚠️ **NOTA**: O app atual funciona sem Authentication, usando apenas Firestore. Você pode pular este passo se quiser.

## 🔧 Passo 5: Configurar o Projeto Flutter

### 5.1. Habilitar Plugin do Google Services

1. **Editar `android/settings.gradle.kts`**
   - Abra o arquivo: `android/settings.gradle.kts`
   - Encontre a seção `plugins` e **descomente** a linha:
   ```kotlin
   id("com.google.gms.google-services") version "4.4.2" apply false
   ```

2. **Editar `android/app/build.gradle.kts`**
   - Abra o arquivo: `android/app/build.gradle.kts`
   - Encontre a seção `plugins` e **descomente** a linha:
   ```kotlin
   id("com.google.gms.google-services")
   ```

### 5.2. Verificar se o arquivo está no lugar certo

- Verifique se `google-services.json` está em: `android/app/google-services.json`
- O arquivo deve ter este conteúdo (exemplo):
  ```json
  {
    "project_info": {
      "project_id": "seu-projeto-id",
      ...
    },
    ...
  }
  ```

## ✅ Passo 6: Testar a Configuração

1. **Limpar o projeto**
   ```bash
   flutter clean
   ```

2. **Instalar dependências**
   ```bash
   flutter pub get
   ```

3. **Executar o app**
   ```bash
   flutter run
   ```

4. **Verificar logs**
   - No console, você deve ver: `Firebase inicializado com sucesso`
   - Se aparecer erro, verifique os passos anteriores

## 🐛 Solução de Problemas

### Erro: "google-services.json não encontrado"
- ✅ Verifique se o arquivo está em `android/app/google-services.json`
- ✅ Verifique se o nome do arquivo está correto (com hífen, não underscore)

### Erro: "Plugin do Google Services não aplicado"
- ✅ Verifique se descomentou as linhas nos arquivos `build.gradle.kts`
- ✅ Execute `flutter clean` e `flutter pub get` novamente

### Erro: "Package name não corresponde"
- ✅ Verifique se o package name no Firebase é: `com.example.medialerta`
- ✅ Verifique se está igual em `android/app/build.gradle.kts` na linha `applicationId`

### Erro: "Firestore não inicializado"
- ✅ Verifique se criou o banco de dados no Firebase Console
- ✅ Verifique se as regras de segurança estão configuradas

### Erro: "Permissão negada"
- ✅ Verifique as regras do Firestore
- ✅ Certifique-se de que está usando as regras de desenvolvimento (temporárias)

## 📝 Estrutura Final Esperada

```
medialerta/
├── android/
│   ├── app/
│   │   ├── google-services.json  ← DEVE ESTAR AQUI
│   │   └── build.gradle.kts      ← Plugin descomentado
│   └── settings.gradle.kts       ← Plugin descomentado
├── ios/
│   └── Runner/
│       └── GoogleService-Info.plist  ← Se usar iOS
└── lib/
    └── main.dart                  ← Firebase.initializeApp() já está
```

## 🎯 Checklist Final

Antes de testar, verifique:

- [ ] Projeto criado no Firebase Console
- [ ] App Android adicionado no Firebase
- [ ] Arquivo `google-services.json` em `android/app/`
- [ ] Plugin do Google Services descomentado em `android/settings.gradle.kts`
- [ ] Plugin do Google Services descomentado em `android/app/build.gradle.kts`
- [ ] Firestore Database criado e ativado
- [ ] Regras do Firestore configuradas (modo de desenvolvimento)
- [ ] Executado `flutter clean` e `flutter pub get`

## 🚀 Próximos Passos

Após configurar o Firebase:

1. O app vai sincronizar dados em tempo real
2. Cuidadores podem criar pacientes e remédios
3. Pacientes recebem atualizações automaticamente
4. Histórico de tomadas é salvo no Firestore

## 📚 Recursos Adicionais

- [Documentação do Firebase](https://firebase.google.com/docs)
- [Documentação do FlutterFire](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)

---

**Dúvidas?** Verifique os logs do console quando executar `flutter run` para ver mensagens de erro específicas.

