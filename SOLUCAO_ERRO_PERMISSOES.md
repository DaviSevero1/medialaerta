# 🔒 Solução: Erro "Missing or insufficient permissions"

## ❌ Problema

Você está vendo este erro:
```
Missing or insufficient permissions
DEVELOPER_ERROR
```

Isso significa que as **regras de segurança do Firestore** estão bloqueando o acesso.

## ✅ Solução Rápida

### Passo 1: Acessar as Regras do Firestore

1. **Abra o Firebase Console**
   - Vá para: https://console.firebase.google.com/
   - Selecione seu projeto `MediAlerta`

2. **Acessar Firestore Database**
   - No menu lateral, clique em **"Firestore Database"**
   - Ou vá em **"Build" > "Firestore Database"**

3. **Abrir a aba "Regras"**
   - Clique na aba **"Regras"** ou **"Rules"** (no topo da página)

### Passo 2: Configurar Regras Temporárias (Desenvolvimento)

**⚠️ ATENÇÃO**: Estas regras são apenas para desenvolvimento. NÃO use em produção!

Cole este código nas regras:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Permitir leitura e escrita para todas as collections durante desenvolvimento
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**OU** use regras com data de expiração (mais seguro):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      // Permitir acesso até 31 de dezembro de 2025
      allow read, write: if request.time < timestamp.date(2025, 12, 31);
    }
  }
}
```

### Passo 3: Publicar as Regras

1. Clique no botão **"Publicar"** ou **"Publish"**
2. Aguarde alguns segundos para as regras serem aplicadas
3. Você verá uma mensagem de confirmação

### Passo 4: Testar Novamente

1. Volte ao app
2. Tente fazer login novamente
3. O erro deve desaparecer

## 🔍 Verificar se o Firestore está Criado

Se você ainda não criou o banco de dados:

1. **No Firebase Console**
   - Vá em **"Firestore Database"**
   - Se aparecer **"Criar banco de dados"**, clique nele

2. **Configurar o banco**
   - Escolha **"Começar no modo de teste"**
   - Selecione a localização: **"southamerica-east1"** (Brasil) ou **"us-central"**
   - Clique em **"Ativar"**

3. **Configurar as regras** (siga o Passo 2 acima)

## 🛡️ Regras de Segurança para Produção (Futuro)

Quando for para produção, você deve usar regras mais restritivas. Exemplo:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Patients collection
    match /patients/{patientId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        resource.data.caregiverId == request.auth.uid;
    }
    
    // Medicines collection
    match /medicines/{medicineId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    // Medication records
    match /medication_records/{recordId} {
      allow read, write: if request.auth != null;
    }
    
    // Link codes
    match /link_codes/{codeId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 📋 Checklist de Verificação

Antes de testar, verifique:

- [ ] Firestore Database foi criado no Firebase Console
- [ ] Regras de segurança foram configuradas (modo de teste)
- [ ] Regras foram publicadas
- [ ] Arquivo `google-services.json` está em `android/app/`
- [ ] Plugin do Google Services está habilitado no `build.gradle.kts`
- [ ] Executou `flutter clean` e `flutter pub get`

## 🐛 Outros Problemas Possíveis

### Erro: "Firestore não inicializado"
- ✅ Verifique se o banco de dados foi criado
- ✅ Verifique se as regras foram publicadas

### Erro: "Package name não corresponde"
- ✅ Verifique se o package name no Firebase é: `com.example.medialerta`
- ✅ Verifique se está igual em `android/app/build.gradle.kts`

### Erro: "google-services.json não encontrado"
- ✅ Verifique se o arquivo está em `android/app/google-services.json`
- ✅ Execute `flutter clean` e `flutter pub get`

## 🎯 Próximos Passos

Após corrigir as regras:

1. ✅ O app vai conseguir ler e escrever no Firestore
2. ✅ Login vai funcionar
3. ✅ Criação de pacientes vai funcionar
4. ✅ Cadastro de remédios vai funcionar

---

**Dica**: Se ainda não funcionar, verifique os logs do console quando executar `flutter run` para ver mensagens de erro mais específicas.

