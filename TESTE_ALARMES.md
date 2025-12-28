# 🔔 Guia de Teste de Alarmes

## 📋 Problemas Identificados e Correções

### 1. ✅ Tela não atualiza após "TOMEI"
**Correção aplicada:**
- Agora recarrega os remédios após marcar como tomado
- Força atualização da UI com `setState()`
- Cancela a notificação do remédio tomado

### 2. 🔍 Alarme não toca
**Possíveis causas:**
- Permissões não concedidas
- Otimização de bateria bloqueando
- Canal de notificação não configurado
- Horário já passou ao agendar

## 🧪 Como Testar

### Passo 1: Recompilar
```bash
flutter clean
flutter pub get
flutter build apk
```

### Passo 2: Instalar e Configurar Permissões
1. Instale o APK
2. **Ao abrir o app, CONCEDA TODAS as permissões:**
   - ✅ Notificações
   - ✅ Alarme exato (Android 12+)
   - ✅ Ignorar otimização de bateria

### Passo 3: Teste Rápido (2-3 minutos)
1. **Como cuidador:** Crie um paciente
2. **Cadastre um remédio** com horário de **2-3 minutos no futuro**
   - Exemplo: Se são 21:30, cadastre para 21:32 ou 21:33
3. **Como paciente:** Faça login com o código
4. **Verifique os logs** - deve mostrar:
   ```
   📅 Agendando notificações para: Nome do Remédio
   ⏰ Agendando: 2026-01-XX 21:32:00 - Nome do Remédio
   ✅ Total de notificações agendadas: 1
   ```
5. **Feche o app completamente** (não apenas minimizar)
6. **Aguarde** até o horário
7. **O alarme deve tocar**

### Passo 4: Testar "TOMEI"
1. **Abra o app** (se ainda estiver testando)
2. **Clique em "TOMEI"**
3. **A tela deve atualizar** mostrando:
   - Próximo remédio (se houver)
   - Ou "Nenhum remédio agendado - Você está em dia!"

## 🔍 Verificar Configurações do Android

### Configurações Básicas
1. **Configurações > Apps > MediAlerta > Notificações**
   - ✅ Deve estar **HABILITADO**
   - ✅ Canal "Lembretes de Medicamentos" deve existir
   - ✅ Som deve estar habilitado

2. **Configurações > Apps > MediAlerta > Permissões**
   - ✅ Notificações: **Permitido**
   - ✅ Alarme exato: **Permitido** (Android 12+)

3. **Configurações > Bateria > Otimização de bateria**
   - ✅ Selecionar "MediAlerta"
   - ✅ Escolher "**Não otimizar**"

### Configurações Específicas por Fabricante

#### Xiaomi/MIUI
1. Configurações > Apps > MediAlerta > Outras permissões
   - ✅ Ativar "Exibir sobre outros apps"
   - ✅ Ativar "Inicialização automática"

#### Huawei/EMUI
1. Configurações > Apps > MediAlerta
   - ✅ Ativar "Inicialização automática"
   - ✅ Adicionar à lista de apps protegidos

#### Samsung
1. Configurações > Apps > MediAlerta > Bateria
   - ✅ Desativar "Colocar app em suspensão"
   - ✅ Ativar "Não otimizar"

## 📊 Verificar Logs

Quando executar `flutter run`, você deve ver:

### Ao agendar notificação:
```
📅 Agendando notificações para: Nome do Remédio
⏰ Agendando: 2026-01-XX 21:32:00.000 - Nome do Remédio
✅ Total de notificações agendadas: 1
  - ID: 12345, Título: Hora do Remédio! 💊
```

### Ao marcar como tomado:
```
✅ Remédio registrado como tomado!
✅ Tela atualizada
```

## 🐛 Problemas Comuns

### Alarme não toca mesmo com permissões

**Soluções:**
1. **Verificar volume do celular**
   - Volume de notificação deve estar ligado
   - Modo silencioso deve estar desativado

2. **Verificar modo "Não perturbe"**
   - Desative temporariamente
   - Ou configure exceção para MediAlerta

3. **Verificar se o horário já passou**
   - Se agendar para horário que já passou, será para amanhã
   - Teste com horário futuro (2-3 minutos)

4. **Verificar logs**
   - Execute `flutter run` e veja se há erros
   - Verifique se as notificações foram agendadas

### Tela não atualiza após "TOMEI"

**Já corrigido**, mas se ainda acontecer:
1. Verifique os logs para erros
2. Certifique-se de que o Firebase está funcionando
3. Verifique se os remédios estão sendo recarregados

### Notificação aparece mas não toca som

**Soluções:**
1. Verifique o volume de notificação
2. Verifique se o modo silencioso está ativo
3. Verifique as configurações do canal de notificação

## ✅ Checklist Final

Antes de testar:

- [ ] App recompilado com as correções
- [ ] Todas as permissões concedidas
- [ ] Otimização de bateria desativada
- [ ] Canal de notificação criado
- [ ] Remédio cadastrado com horário futuro (2-3 min)
- [ ] Logs mostram notificações agendadas
- [ ] App fechado completamente
- [ ] Volume ligado
- [ ] Modo "Não perturbe" desativado

## 🎯 Teste Recomendado

Para garantir que funciona:

1. **Teste com horário muito próximo** (2 minutos)
2. **Teste com o app fechado**
3. **Teste com a tela bloqueada**
4. **Verifique se toca som e vibra**
5. **Teste o botão "TOMEI"** - deve atualizar a tela

---

**Dica**: Se o alarme não tocar mesmo após todas as correções, pode ser uma configuração específica do seu fabricante. Verifique a seção "Configurações Específicas por Fabricante" acima.

