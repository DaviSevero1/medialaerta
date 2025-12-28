# MediAlerta - Aplicativo de Lembrete de Medicamentos

Aplicativo Flutter para lembrete de medicamentos voltado para idosos, com perfis distintos para CUIDADOR/MÉDICO e PACIENTE.

## 🎯 Funcionalidades

### Perfil CUIDADOR/MÉDICO
- ✅ Cadastro e login por número de telefone
- ✅ Criar e gerenciar pacientes
- ✅ Gerar código de vínculo para cada paciente
- ✅ Cadastrar, editar e remover remédios
- ✅ Visualizar histórico de tomadas
- ✅ Receber atualizações em tempo real

### Perfil PACIENTE
- ✅ Login simples com telefone + código de vínculo
- ✅ Interface acessível (fontes e botões grandes)
- ✅ Visualizar próximo remédio
- ✅ Confirmar tomada ou adiar
- ✅ Alarmes fortes tipo despertador

## 🔔 Sistema de Alarmes

- Utiliza `flutter_local_notifications` com configuração de ALARME
- Prioridade máxima
- Som alto e contínuo
- Vibração
- Funciona com tela bloqueada e app fechado
- Permissões Android configuradas (alarme exato e ignorar otimização de bateria)

## 🏗️ Arquitetura

O projeto segue Clean Architecture com as seguintes camadas:

```
lib/
├── core/
│   └── constants/        # Constantes da aplicação
├── domain/
│   └── models/           # Modelos de dados
├── data/
│   ├── repositories/     # Repositórios (Firestore)
│   └── services/         # Serviços (Notificações)
└── presentation/
    ├── providers/        # Gerenciamento de estado (Provider)
    └── screens/          # Telas da aplicação
        ├── caregiver/    # Telas do cuidador
        └── patient/      # Telas do paciente
```

## 📦 Dependências Principais

- `firebase_core` - Firebase Core
- `firebase_auth` - Autenticação Firebase
- `cloud_firestore` - Firestore Database
- `provider` - Gerenciamento de estado
- `flutter_local_notifications` - Notificações locais
- `permission_handler` - Gerenciamento de permissões
- `timezone` - Timezone para agendamento
- `intl` - Internacionalização
- `uuid` - Geração de IDs únicos

## 🚀 Configuração

### 1. Firebase Setup

1. Crie um projeto no [Firebase Console](https://console.firebase.google.com/)
2. Ative os seguintes serviços:
   - **Authentication**: Habilite o método "Phone" (opcional, pode usar apenas Firestore)
   - **Firestore Database**: Crie um banco de dados em modo de produção ou teste
3. Adicione apps Android e iOS:
   - **Android**: Registre o package name (geralmente `com.example.medialerta`)
   - **iOS**: Registre o Bundle ID
4. Baixe os arquivos de configuração:
   - **Android**: `google-services.json` → coloque em `android/app/`
   - **iOS**: `GoogleService-Info.plist` → coloque em `ios/Runner/`
5. Configure as regras do Firestore (modo de desenvolvimento inicial):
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
   ⚠️ **IMPORTANTE**: Ajuste as regras de segurança para produção!

### 2. Permissões Android

As permissões já estão configuradas no `AndroidManifest.xml`:
- `RECEIVE_BOOT_COMPLETED`
- `VIBRATE`
- `USE_EXACT_ALARM`
- `SCHEDULE_EXACT_ALARM`
- `POST_NOTIFICATIONS`
- `WAKE_LOCK`
- `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`

### 3. Instalação

```bash
# Instalar dependências
flutter pub get

# Executar o app
flutter run
```

## 📱 Fluxo de Uso

### Para o CUIDADOR:
1. Fazer login com número de telefone
2. Criar pacientes informando nome e telefone
3. Copiar o código de vínculo gerado
4. Cadastrar remédios com horários e dias da semana
5. Visualizar histórico de tomadas

### Para o PACIENTE:
1. Fazer login com telefone + código de vínculo fornecido pelo cuidador
2. Visualizar próximo remédio na tela principal
3. Quando o alarme tocar, confirmar "TOMEI" ou "LEMBRAR DEPOIS"
4. O cuidador recebe atualização em tempo real

## 🔗 Vínculo entre Dispositivos

- O cuidador gera um código de 6 dígitos ao criar um paciente
- O código expira em 24 horas
- O paciente usa telefone + código para se vincular
- Após o vínculo, os remédios sincronizam automaticamente
- Os alarmes são agendados localmente no dispositivo do paciente

## ⚠️ Observações Importantes

1. **Firebase**: É necessário configurar o Firebase antes de executar o app. O código já está preparado para inicializar o Firebase automaticamente.
2. **Notificações**: Os alarmes funcionam mesmo sem internet após serem agendados localmente no dispositivo.
3. **Permissões**: O app solicita permissões necessárias na primeira execução (notificações, alarme exato, ignorar otimização de bateria).
4. **Timezone**: Configurado para `America/Sao_Paulo` no `notification_service.dart`. Ajuste se necessário.
5. **Autenticação**: Atualmente usa apenas número de telefone armazenado no Firestore. Para produção, considere implementar autenticação por SMS/OTP do Firebase Auth.
6. **Sincronização**: Os dados sincronizam em tempo real usando streams do Firestore. Mudanças feitas pelo cuidador aparecem automaticamente no dispositivo do paciente.

## 📝 Estrutura de Dados no Firestore

### Collections:
- `users` - Usuários (cuidadores e pacientes)
- `patients` - Pacientes cadastrados
- `medicines` - Remédios cadastrados
- `medication_records` - Registros de tomadas
- `link_codes` - Códigos de vínculo temporários

## 🎨 UI/UX

- Design simples e acessível
- Cores com bom contraste
- Fontes grandes (especialmente para pacientes)
- Botões grandes e fáceis de tocar
- Fluxo direto, sem menus complexos

## 🔮 Melhorias Futuras

- [ ] Autenticação por SMS/OTP
- [ ] Notificações push em tempo real
- [ ] Relatórios e estatísticas
- [ ] Múltiplos cuidadores por paciente
- [ ] Backup e sincronização offline
- [ ] Modo escuro
- [ ] Suporte a múltiplos idiomas

## 📄 Licença

Este projeto é privado e desenvolvido para uso específico.
