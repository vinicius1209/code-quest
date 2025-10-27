-- Seed initial achievements
insert into public.achievements (name, description, icon, xp_required) values
(
  'Primeiro Código Rodando!',
  'Execute seu primeiro código Python com sucesso',
  '🐍',
  50
),
(
  'Pensador Lógico',
  'Complete o módulo de condicionais',
  '💡',
  150
),
(
  'Loop Master',
  'Domine os loops e complete o módulo',
  '🔁',
  275
),
(
  'Colecionador de Dados',
  'Aprenda a trabalhar com listas',
  '📦',
  425
),
(
  'Iniciante Dedicado',
  'Alcance o nível 5',
  '⭐',
  500
);
