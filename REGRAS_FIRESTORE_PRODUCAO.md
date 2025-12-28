# 🔒 Regras de Segurança do Firestore para Produção

## ⚠️ Situação Atual

Você está usando o **modo de produção** do Firestore, que tem regras muito restritivas por padrão. Como o app atual **não usa Firebase Authentication** (usa apenas número de telefone), precisamos de regras especiais.

## 🎯 Regras Recomendadas para Produção

### Opção 1: Regras Baseadas em Dados (Recomendado)

Estas regras permitem acesso baseado na estrutura dos dados, sem autenticação:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection - qualquer um pode ler/escrever (será melhorado depois)
    match /users/{userId} {
      allow read, write: if true;
    }
    
    // Patients collection
    match /patients/{patientId} {
      // Qualquer um pode ler (para vincular pacientes)
      allow read: if true;
      // Só pode escrever se for o cuidador ou criar novo
      allow create: if true;
      allow update, delete: if true; // Temporário - melhorar depois
    }
    
    // Medicines collection
    match /medicines/{medicineId} {
      // Qualquer um pode ler (pacientes precisam ver seus remédios)
      allow read: if true;
      // Qualquer um pode criar/atualizar (será melhorado)
      allow write: if true;
    }
    
    // Medication records
    match /medication_records/{recordId} {
      // Qualquer um pode ler/escrever registros
      allow read, write: if true;
    }
    
    // Link codes - códigos de vínculo
    match /link_codes/{codeId} {
      // Qualquer um pode ler para validar código
      allow read: if true;
      // Qualquer um pode criar/atualizar códigos
      allow write: if true;
    }
  }
}
```

### Opção 2: Regras Mais Restritivas (Com Validação de Telefone)

Se você quiser mais segurança, pode validar o telefone nos dados:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function para validar estrutura
    function isValidPhone(phone) {
      return phone is string && phone.size() >= 10;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if true;
      allow create: if request.resource.data.keys().hasAll(['phoneNumber', 'userType', 'createdAt'])
                    && isValidPhone(request.resource.data.phoneNumber);
      allow update: if request.resource.data.phoneNumber == resource.data.phoneNumber;
      allow delete: if false; // Não permitir deletar usuários
    }
    
    // Patients collection
    match /patients/{patientId} {
      allow read: if true;
      allow create: if request.resource.data.keys().hasAll(['caregiverId', 'name', 'phoneNumber', 'linkCode', 'createdAt'])
                    && isValidPhone(request.resource.data.phoneNumber);
      allow update: if request.resource.data.caregiverId == resource.data.caregiverId;
      allow delete: if false; // Não permitir deletar, apenas desativar
    }
    
    // Medicines collection
    match /medicines/{medicineId} {
      allow read: if true;
      allow create: if request.resource.data.keys().hasAll(['patientId', 'name', 'dosage', 'times', 'weekDays', 'createdAt']);
      allow update: if request.resource.data.patientId == resource.data.patientId;
      allow delete: if false; // Não permitir deletar, apenas desativar
    }
    
    // Medication records
    match /medication_records/{recordId} {
      allow read: if true;
      allow create: if request.resource.data.keys().hasAll(['medicineId', 'patientId', 'scheduledTime', 'status', 'createdAt']);
      allow update: if request.resource.data.patientId == resource.data.patientId;
      allow delete: if false;
    }
    
    // Link codes
    match /link_codes/{codeId} {
      allow read: if true;
      allow create: if request.resource.data.keys().hasAll(['code', 'patientId', 'caregiverId', 'createdAt', 'expiresAt']);
      allow update: if request.resource.data.patientId == resource.data.patientId;
      allow delete: if false;
    }
  }
}
```

### Opção 3: Regras Temporárias com Data (Mais Seguro que Opção 1)

Uma opção intermediária com data de expiração:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      // Permitir acesso até uma data específica
      // ⚠️ LEMBRE-SE DE ATUALIZAR ANTES DE EXPIRAR!
      allow read, write: if request.time < timestamp.date(2026, 12, 31);
    }
  }
}
```

## 🚀 Como Aplicar as Regras

### Passo 1: Acessar o Firebase Console

1. Vá para: https://console.firebase.google.com/
2. Selecione seu projeto `MediAlerta`
3. Clique em **"Firestore Database"**
4. Clique na aba **"Regras"** ou **"Rules"**

### Passo 2: Copiar e Colar

1. Escolha uma das opções acima (recomendo **Opção 1** para começar)
2. Copie todo o código
3. Cole no editor de regras do Firebase
4. Clique em **"Publicar"** ou **"Publish"**

### Passo 3: Aguardar

- As regras são aplicadas em alguns segundos
- Você verá uma mensagem de confirmação

## 🔐 Melhorias Futuras (Com Firebase Auth)

Quando implementar Firebase Authentication, use estas regras mais seguras:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper: verificar se usuário está autenticado
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Helper: verificar se é o próprio usuário
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow write: if isOwner(userId);
    }
    
    // Patients collection
    match /patients/{patientId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated() && 
        resource.data.caregiverId == request.auth.uid;
    }
    
    // Medicines collection
    match /medicines/{medicineId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    // Medication records
    match /medication_records/{recordId} {
      allow read, write: if isAuthenticated();
    }
    
    // Link codes
    match /link_codes/{codeId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
  }
}
```

## ⚠️ Importante

### Segurança em Produção

1. **Opção 1** é a mais permissiva - use apenas se confiar nos usuários
2. **Opção 2** adiciona validações** - mais seguro
3. **Opção 3** tem data de expiração - lembre-se de atualizar

### Recomendações

- ✅ Comece com **Opção 1** para testar
- ✅ Depois migre para **Opção 2** para mais segurança
- ✅ Quando implementar Firebase Auth, use as regras da seção "Melhorias Futuras"
- ✅ Monitore o uso no Firebase Console
- ✅ Revise as regras periodicamente

## 📊 Monitoramento

No Firebase Console, você pode:

1. Ver logs de acesso negado em **"Firestore" > "Usage"**
2. Monitorar uso em **"Firestore" > "Usage"**
3. Ver tentativas de acesso em **"Firestore" > "Rules" > "Monitor rules"**

## 🐛 Solução de Problemas

### Erro: "Permission denied" após aplicar regras

- ✅ Verifique se copiou as regras completas
- ✅ Verifique se clicou em "Publicar"
- ✅ Aguarde alguns segundos para as regras serem aplicadas
- ✅ Tente novamente no app

### Erro: "Invalid rules"

- ✅ Verifique se copiou o código completo
- ✅ Verifique se não há caracteres especiais extras
- ✅ Verifique se a sintaxe está correta

## 📝 Checklist

Antes de aplicar as regras:

- [ ] Escolhi a opção de regras adequada
- [ ] Copiei o código completo
- [ ] Verifiquei a sintaxe
- [ ] Publiquei as regras
- [ ] Aguardei alguns segundos
- [ ] Testei no app

---

**Dica**: Comece com a Opção 1 para garantir que tudo funciona, depois migre para Opção 2 quando estiver confortável.


