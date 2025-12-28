# 📱 Testando Notificações no Emulador Android

## ✅ Sim, Pode Testar!

Você pode testar alarmes e notificações no emulador Android usando `flutter run`, mas há algumas considerações importantes.

## 🔧 Configurações do Emulador

### 1. Criar/Configurar Emulador

1. **Abrir Android Studio**
2. **Tools > Device Manager**
3. **Criar Virtual Device** (ou usar um existente)
4. **Recomendações:**
   - Use Android 8.0+ (API 26+) para suportar canais de notificação
   - Use Android 12+ (API 31+) para testar permissões de alarme exato
   - Ative "Enable hardware acceleration" para melhor performance

### 2. Configurações Importantes do Emulador

Antes de testar, configure no emulador:

1. **Horário do Sistema**
   - Vá em Configurações > Data e Hora
   - Verifique se está correto
   - ⚠️ Notificações agendadas usam o horário do sistema

2. **Permissões de Notificação**
   - Vá em Configurações > Apps > MediAlerta > Notificações
   - Ative todas as notificações
   - Verifique se o canal existe

3. **Bateria (simulado)**
   - O emulador simula otimização de bateria
   - Vá em Configurações > Bateria > Otimização de bateria
   - Selecione "MediAlerta" > "Não otimizar"

## 🧪 Como Testar

### Método 1: Teste com Horário Próximo (Recomendado)

1. **Abra o emulador e note a hora atual**
   - Exemplo: 14:30

2. **Configure um remédio para 2-3 minutos no futuro**
   - Exemplo: 14:32 ou 14:33

3. **Execute o app:**
   ```bash
   flutter run
   ```

4. **Faça login como paciente**

5. **Feche o app completamente** (não apenas minimizar)

6. **Aguarde até o horário configurado**

7. **O alarme deve tocar**

### Método 2: Teste Imediato (Notificação Instantânea)

Para testar rapidamente se as notificações funcionam, você pode criar um botão de teste temporário.

Adicione este código na `patient_home_screen.dart` temporariamente:

```dart
// Botão de teste temporário (remover depois)
ElevatedButton(
  onPressed: () async {
    final notificationService = NotificationService();
    await notificationService.showImmediateNotification(
      title: 'Teste de Alarme! 💊',
      body: 'Esta é uma notificação de teste',
    );
  },
  child: Text('Testar Notificação'),
)
```

Isso mostra uma notificação imediatamente, sem aguardar horário.

### Método 3: Ajustar Horário do Emulador

⚠️ **Cuidado**: Isso pode causar problemas. Não é recomendado.

1. Vá em Configurações > Data e Hora
2. Desative "Definir automaticamente"
3. Ajuste o horário manualmente
4. ⚠️ Isso pode causar problemas com agendamentos

## 📊 Verificar se Funcionou

### Logs no Console

Quando executar `flutter run`, você verá:

```
📅 Agendando notificações para: Nome do Remédio
⏰ Agendando: 2026-01-XX 14:32:00 - Nome do Remédio
✅ Total de notificações agendadas: 1
  - ID: 12345, Título: Hora do Remédio! 💊
```

### Ver Notificações Agendadas

No emulador:
1. **Puxe a barra de notificações** de cima para baixo
2. **Deve mostrar a notificação** no horário agendado

### Verificar Permissões no Emulador

1. **Configurações > Apps > MediAlerta > Notificações**
   - Deve estar habilitado
   - Canal deve existir

2. **Configurações > Apps > MediAlerta > Permissões**
   - Notificações: Permitido
   - Alarme exato: Permitido (Android 12+)

## ⚠️ Limitações no Emulador

### 1. Som Pode Não Funcionar
- Emuladores às vezes não reproduzem som corretamente
- A notificação aparece, mas pode não tocar som
- **Solução**: Teste em dispositivo físico para som

### 2. Vibração Não Funciona
- Emuladores não vibram
- A notificação aparece, mas não vibra
- **Solução**: Teste em dispositivo físico para vibração

### 3. Full Screen Intent
- Full screen (tela cheia quando bloqueado) pode não funcionar bem
- **Solução**: Teste em dispositivo físico

### 4. Performance
- Emuladores podem ser mais lentos
- Agendamentos podem ter atraso pequeno
- **Solução**: Use dispositivo físico para testes finais

## ✅ O Que Funciona no Emulador

- ✅ Notificações aparecem
- ✅ Texto e ícone aparecem
- ✅ Categoria de alarme é respeitada
- ✅ Permissões podem ser testadas
- ✅ Agendamento funciona
- ✅ Cancelamento funciona

## 🎯 Teste Recomendado

### Passo 1: Teste Básico no Emulador
1. Execute `flutter run`
2. Configure remédio para 2-3 minutos
3. Feche o app
4. Aguarde o horário
5. Verifique se a notificação aparece

### Passo 2: Teste Completo em Dispositivo Físico
1. Gere APK: `flutter build apk`
2. Instale no dispositivo
3. Configure remédio
4. Teste som e vibração
5. Teste com tela bloqueada

## 🔍 Debugging

### Ver Notificações Pendentes

Adicione este código temporário para ver notificações agendadas:

```dart
// No patient_home_screen.dart após agendar
final pending = await notificationService.getPendingNotifications();
print('📋 Notificações pendentes:');
for (var notif in pending) {
  print('  ID: ${notif.id}');
  print('  Título: ${notif.title}');
  print('  Corpo: ${notif.body}');
  print('  Payload: ${notif.payload}');
}
```

### Verificar Canal de Notificação

No emulador:
1. Configurações > Apps > MediAlerta > Notificações
2. Deve aparecer o canal "Lembretes de Medicamentos"
3. Verifique se está configurado corretamente

## 📝 Checklist para Teste no Emulador

Antes de testar:

- [ ] Emulador Android 8.0+ (recomendado 12+)
- [ ] Horário do sistema correto
- [ ] Permissões de notificação habilitadas
- [ ] Remédio cadastrado com horário futuro (2-3 min)
- [ ] App executado com `flutter run`
- [ ] Logs mostram notificações agendadas
- [ ] App fechado completamente
- [ ] Aguardou até o horário

## 🚀 Comandos Úteis

```bash
# Executar no emulador
flutter run

# Ver logs em tempo real
flutter run --verbose

# Listar dispositivos disponíveis
flutter devices

# Executar em dispositivo específico
flutter run -d <device-id>
```

## 💡 Dica

Para testar rapidamente, configure o remédio para **2-3 minutos no futuro** e deixe o emulador aberto. A notificação deve aparecer no horário correto, mesmo com o app fechado.

---

**Resumo**: Sim, pode testar no emulador! As notificações aparecem, mas para testar som e vibração, use um dispositivo físico.

