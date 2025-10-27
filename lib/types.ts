export interface LearningContent {
  theory: string
  examples: string[]
  tips: string[]
  keyPoints: string[]
}

export interface Module {
  id: string
  title: string
  description: string
  difficulty_level: number
  xp_reward: number
  code_template: string
  expected_output: string
  order_index: number
  learning_content?: LearningContent
}

export interface UserProgress {
  id: string
  user_id: string
  module_id: string
  completed: boolean
  last_submission: string | null
  completed_at: string | null
}

export interface User {
  id: string
  username: string
  xp: number
  level: number
  created_at: string
}

export interface Achievement {
  id: string
  name: string
  description: string
  icon: string
  xp_required: number
}

export interface UserAchievement {
  id: string
  user_id: string
  achievement_id: string
  unlocked_at: string
}

export type ValidationType = 'exact_match' | 'regex' | 'contains'

export interface ModuleExercise {
  id: string
  module_id: string
  title: string
  description: string
  difficulty_level: number
  xp_reward: number
  code_template: string
  expected_output: string
  order_index: number
  hints?: string[]
  validation_type?: ValidationType
  validation_pattern?: string | null
  code_must_contain?: string[] | null
  code_must_not_contain?: string[] | null
}

export interface UserExerciseProgress {
  id: string
  user_id: string
  exercise_id: string
  completed: boolean
  attempts: number
  last_submission: string | null
  completed_at: string | null
}
