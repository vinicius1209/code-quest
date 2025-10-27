# User Management Scripts

Scripts para gerenciar usuários no CodeQuest, incluindo reset de progresso e deleção completa.

## 📋 Scripts Disponíveis

### 1. `016_reset_user_progress.sql` - Resetar Progresso do Usuário

**O que faz:**
- Deleta todo o progresso de exercícios
- Deleta todo o progresso de módulos
- Remove todas as conquistas desbloqueadas
- Reseta XP para 0 e nível para 1
- **Mantém a conta do usuário ativa**

**Quando usar:**
- Usuário quer recomeçar do zero
- Resetar conta de teste para novos testes
- Limpar progresso para testar novas features

**Como usar:**
```sql
-- 1. Abra o arquivo 016_reset_user_progress.sql
-- 2. Mude a linha 32:
v_user_email text := 'user@example.com'; -- Coloque o email do usuário

-- 3. Execute o script no Supabase SQL Editor
-- 4. Revise o output de PRE-RESET
-- 5. Se estiver correto, o script fará COMMIT automaticamente
-- 6. Para desfazer (antes do commit), rode: ROLLBACK;
```

**Saída esperada:**
```
====================================================================
PRE-RESET STATE
====================================================================
User ID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Username: johndoe
Email: user@example.com
Current XP: 235
Current Level: 3
--------------------------------------------------------------------
Completed Exercises: 7
Module Progress Records: 2
Unlocked Achievements: 2
====================================================================

Starting progress reset...

✓ Deleted 7 exercise progress records
✓ Deleted 2 module progress records
✓ Deleted 2 achievement records
✓ Reset user XP to 0 and level to 1

====================================================================
POST-RESET VERIFICATION
====================================================================
User ID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Username: johndoe
Current XP: 0
Current Level: 1
--------------------------------------------------------------------
Exercise Progress: 0
Module Progress: 0
Unlocked Achievements: 0
====================================================================
SUCCESS: User progress completely reset! ✓
====================================================================
```

---

### 2. `017_delete_user_completely.sql` - Deletar Usuário Completamente

**O que faz:**
- Deleta todo o progresso de exercícios
- Deleta todo o progresso de módulos
- Remove todas as conquistas desbloqueadas
- **Deleta o perfil do usuário (users table)**
- **Deleta a conta de autenticação (auth.users)**

**⚠️ ATENÇÃO:** Esta ação é permanente e irreversível!

**Quando usar:**
- Remover contas de teste
- Cumprir pedidos de deleção de usuários (GDPR/LGPD)
- Limpar banco de dados de desenvolvimento

**Como usar:**
```sql
-- 1. Abra o arquivo 017_delete_user_completely.sql
-- 2. Mude a linha 33:
v_user_email text := 'user@example.com'; -- Coloque o email do usuário

-- 3. Execute o script no Supabase SQL Editor
-- 4. Revise CUIDADOSAMENTE o output de PRE-DELETE
-- 5. Se estiver correto, comente o ROLLBACK (linha 157) e descomente o COMMIT (linha 153)
-- 6. Execute novamente para confirmar a deleção
```

**Por padrão, o script faz ROLLBACK** (não deleta de verdade) para evitar acidentes!

---

## 🔧 Opções Avançadas

### Reset por User ID (em vez de email)

Se você já sabe o UUID do usuário:

```sql
do $$
declare
  v_user_id uuid := 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx';
begin
  delete from user_exercise_progress where user_id = v_user_id;
  delete from user_progress where user_id = v_user_id;
  delete from user_achievements where user_id = v_user_id;
  update users set xp = 0, level = 1 where id = v_user_id;

  raise notice 'User % progress reset!', v_user_id;
end $$;
```

### Listar todos os usuários antes de deletar

```sql
select
  u.id,
  u.username,
  au.email,
  u.xp,
  u.level,
  u.created_at,
  (select count(*) from user_exercise_progress where user_id = u.id) as exercises,
  (select count(*) from user_progress where user_id = u.id) as modules,
  (select count(*) from user_achievements where user_id = u.id) as achievements
from users u
join auth.users au on au.id = u.id
order by u.created_at desc;
```

### Reset em massa de usuários de teste

**⚠️ APENAS EM DESENVOLVIMENTO!**

Reseta todos os usuários com email contendo "test" ou começando com "demo":

```sql
-- Esta query está comentada nos scripts por segurança
-- Descomente APENAS em ambiente de desenvolvimento
```

---

## 🛡️ Segurança e Boas Práticas

### ✅ Checklist antes de executar:

1. **Verifique o ambiente:**
   - [ ] Estou em desenvolvimento/teste?
   - [ ] Estou em produção? (requer autorização!)

2. **Verifique o usuário:**
   - [ ] Revisei o email/ID do usuário?
   - [ ] Confirmei que é o usuário correto?
   - [ ] Li o output de PRE-RESET/PRE-DELETE?

3. **Verifique as consequências:**
   - [ ] Entendo que será permanente após COMMIT?
   - [ ] Tenho backup se necessário?
   - [ ] Tenho autorização para esta ação?

### 🔒 Recomendações de segurança:

- **Sempre rode com ROLLBACK primeiro** para testar
- **Nunca rode scripts de bulk delete em produção**
- **Documente todas as deleções** para compliance
- **Faça backup** antes de operações em massa
- **Teste em staging** antes de rodar em produção

---

## 🆘 Troubleshooting

### Erro: "User not found with email"
**Causa:** Email digitado incorretamente ou usuário não existe
**Solução:**
1. Liste todos os usuários com a query de verificação
2. Confirme o email exato (case-sensitive)
3. Verifique se o usuário está na tabela `auth.users`

### Erro: "permission denied for table auth.users"
**Causa:** Falta de permissão para acessar tabela de autenticação
**Solução:**
1. Execute via Supabase SQL Editor (tem permissões de admin)
2. Ou execute via usuário `postgres` com permissões elevadas

### Erro: "foreign key constraint violation"
**Causa:** Ordem incorreta de deleção das tabelas
**Solução:** Os scripts já tratam isso deletando na ordem correta:
1. user_exercise_progress
2. user_progress
3. user_achievements
4. users
5. auth.users

---

## 📊 Queries Úteis de Verificação

### Ver progresso atual de um usuário:
```sql
select
  u.username,
  u.xp,
  u.level,
  count(distinct uep.exercise_id) as exercises_completed,
  count(distinct up.module_id) as modules_with_progress,
  count(distinct ua.achievement_id) as achievements_unlocked
from users u
left join user_exercise_progress uep on uep.user_id = u.id and uep.completed = true
left join user_progress up on up.user_id = u.id
left join user_achievements ua on ua.user_id = u.id
join auth.users au on au.id = u.id
where au.email = 'user@example.com'
group by u.id, u.username, u.xp, u.level;
```

### Ver exercícios completados por um usuário:
```sql
select
  m.title as module,
  me.title as exercise,
  me.xp_reward,
  uep.completed_at
from user_exercise_progress uep
join module_exercises me on me.id = uep.exercise_id
join modules m on m.id = me.module_id
join auth.users au on au.id = uep.user_id
where au.email = 'user@example.com'
  and uep.completed = true
order by uep.completed_at;
```

### Ver conquistas desbloqueadas:
```sql
select
  a.name,
  a.description,
  a.icon,
  a.xp_required,
  ua.unlocked_at
from user_achievements ua
join achievements a on a.id = ua.achievement_id
join auth.users au on au.id = ua.user_id
where au.email = 'user@example.com'
order by ua.unlocked_at;
```

---

## 📝 Changelog

- **Script 016:** Reset de progresso do usuário
- **Script 017:** Deleção completa do usuário
- **Este README:** Documentação e guias de uso
