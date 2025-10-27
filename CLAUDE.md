# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

CodeQuest is a gamified programming learning platform built with Next.js 16, React 19, and Supabase. Users learn Python programming through interactive coding challenges with an in-browser Python interpreter (Pyodide), earning XP and unlocking achievements as they progress.

## Development Commands

```bash
# Development
pnpm dev              # Start development server

# Build & Production
pnpm build            # Build for production
pnpm start            # Start production server

# Code Quality
pnpm lint             # Run ESLint
```

## Architecture

### Authentication & Data Flow

The app uses Supabase Auth with Server-Side Rendering (SSR):
- **Server Components**: Use `createClient()` from `lib/supabase/server.ts` (async)
- **Client Components**: Use `createClient()` from `lib/supabase/client.ts` (sync)
- **Middleware**: `middleware.ts` uses `updateSession()` from `lib/supabase/middleware.ts` to refresh auth sessions on every request

### Database Schema

Seven main tables with Row Level Security (RLS) enabled:

1. **users** - Extends `auth.users` with `username`, `xp`, `level`
2. **modules** - Learning modules with optional `learning_content` (JSONB) containing theory, examples, tips, and key points
3. **module_exercises** - Individual coding exercises within modules (2-3 per module), with `difficulty_level`, `xp_reward`, `hints`
4. **user_exercise_progress** - Tracks individual exercise completion with attempts counter
5. **user_progress** - Tracks overall module completion per user (unique constraint on `user_id`, `module_id`)
6. **achievements** - Unlockable achievements based on XP thresholds
7. **user_achievements** - Tracks unlocked achievements per user

All tables have RLS policies ensuring users can only access/modify their own data. Modules, exercises, and achievements are readable by all authenticated users.

#### Learning Content Structure

Modules can include educational content in `learning_content` field (JSONB) with the following structure:
```json
{
  "theory": "Detailed explanation of the concept",
  "examples": ["Code example 1", "Code example 2"],
  "tips": ["Tip 1", "Tip 2"],
  "keyPoints": ["Key point 1", "Key point 2"]
}
```

### Module and Exercise Progression System

#### Module-Level Progression
Modules are accessed via `/modules/[id]` and enforce sequential completion:
- Users must complete module N before accessing module N+1
- Access check in `app/modules/[id]/page.tsx` queries previous module's completion status
- First module (index 0) is always accessible
- Module is marked complete only when ALL exercises are completed

**Current Modules (6 total):**
1. Olá, Mundo! - Level 1 - 50 XP
2. Variáveis e Números - Level 1 - 75 XP
3. Condições: if e else - Level 2 - 100 XP
4. Loops: for - Level 2 - 125 XP
5. Listas - Level 3 - 175 XP (updated)
6. Funções e Métodos - Level 3 - 175 XP (new)

#### Exercise-Level Progression
Each module contains 2-3 progressive exercises with sequential unlocking:
- Exercises are ordered by `order_index` within the module
- First exercise is always available
- Exercise N+1 unlocks only after completing exercise N
- Each exercise has independent `difficulty_level` (1=Easy, 2=Medium, 3=Hard)
- XP is awarded per exercise, not per module
- Optional `hints` array provides progressive guidance
- `user_exercise_progress` tracks completion and attempts per exercise

### Code Execution

Python code runs entirely in the browser using Pyodide:
- `lib/pyodide-loader.ts` manages singleton Pyodide instance loading
- `components/code-editor.tsx` executes code via `runPythonCode()` and compares output to `expected_output`
- Pyodide script loaded from CDN: `https://cdn.jsdelivr.net/pyodide/v0.24.1/full/`
- Success triggers XP award, module completion, and achievement checks

### Gamification Logic

XP and achievement system in `lib/gamification.ts`:
- `checkAndUnlockAchievements(userId)` - Server-side function to check/unlock achievements
- Level calculation: `level = floor(xp / 100) + 1`
  - Level 1: 0-99 XP
  - Level 2: 100-199 XP (unlocks at 100 XP)
  - Level 3: 200-299 XP (unlocks at 200 XP)
  - Level 4: 300-399 XP (unlocks at 300 XP)
  - Level 5: 400-499 XP (unlocks at 400 XP)
  - Level N: (N-1)×100 to N×100-1 XP
- Achievements unlock automatically when user's XP reaches `xp_required` threshold
- Achievement checks happen both server-side (gamification.ts) and client-side (exercise-list.tsx)
- **Important**: Achievement XP requirements must align with level thresholds (e.g., "Reach Level 5" = 400 XP, not 500)

### Key UI Components

- `code-editor.tsx` - Monaco-like editor with Python execution, output validation
- `learning-section.tsx` - Interactive tabbed component displaying educational content (Theory, Examples, Tips, Key Points)
- `exercise-card.tsx` - Collapsible card for individual exercises with hints, lock state, and completion status
- `exercise-list.tsx` - Manages multiple exercises within a module, handles progression, XP awards, and completion tracking
- `user-avatar.tsx` - Compact user info display showing level, username, and XP progress bar with auto-refresh
- `navbar.tsx` - Navigation bar with user avatar, displayed on all authenticated pages
- `xp-bar.tsx` - Visual XP progress indicator
- `achievement-card.tsx` - Achievement display cards
- `stats-card.tsx` - User statistics display

All UI components use shadcn/ui with custom "pixel-shadow" styling for retro aesthetic.

#### Learning Section Component

Displays educational content before the code editor to help users understand concepts:
- **Theory Tab**: Detailed explanation of programming concepts
- **Examples Tab**: Code examples with expected outputs
- **Tips Tab**: Practical advice and common pitfalls
- **Key Points Tab**: Numbered summary of main concepts

The component follows the Pixel Learning UI styleguide with accent colors (#FFD84D, #FFFBEA) and pixel shadows.

#### Exercise System Components

**ExerciseCard** (`exercise-card.tsx`):
- Collapsible card showing exercise title, description, difficulty badge, and XP reward
- Three states: locked (gray), active (white), completed (green)
- Locked exercises show lock icon and require previous exercise completion
- Optional hints system with expandable tips
- Integrated code editor appears when unlocked
- Color-coded difficulty: Green (Easy), Orange (Medium), Red (Hard)

**ExerciseList** (`exercise-list.tsx`):
- Displays progress bar showing X of Y exercises completed
- Manages sequential unlocking logic
- Handles XP awarding and user_exercise_progress updates
- Automatically marks module complete when all exercises are done
- Triggers achievement checks after each exercise completion
- Shows trophy notification when module is fully completed

**UserAvatar** (`user-avatar.tsx`):
- Compact card showing user level, username, and XP progress
- Circle avatar with level number and trending-up icon badge
- Horizontal XP progress bar showing current progress toward next level (0-100)
- Auto-refreshes every 3 seconds to show real-time XP gains
- Clickable to navigate to user profile
- Follows Pixel Learning UI: pixel shadows, #FFD84D colors, 2px borders
- Responsive: shows full info on desktop, compact on mobile

## Important Configuration

### Next.js Config
- TypeScript build errors ignored (`ignoreBuildErrors: true`)
- Image optimization disabled (`unoptimized: true`)

### Environment Variables
Required in `.env`:
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`

### Database Setup
SQL migration scripts in `/scripts/` directory (run in order):
1. `001_create_tables.sql` - Core table creation with RLS policies
2. `002_create_profile_trigger.sql` - Auto-create user profile on signup
3. `003_seed_modules.sql` - Initial module data (5 modules)
4. `004_seed_achievements.sql` - Initial achievements (**deprecated**, use 010 instead)
5. `005_add_learning_content.sql` - Add learning_content JSONB field to modules
6. `006_update_modules_learning_content.sql` - Populate educational content for all modules
7. `007_create_module_exercises.sql` - Create module_exercises and user_exercise_progress tables
8. `008_seed_module_exercises.sql` - Create 3 progressive exercises per module (15 total)
9. `009_fix_achievement_xp_requirements.sql` - Fix achievement XP alignment (patch for existing DBs)
10. `010_create_better_achievements.sql` - **Recommended**: Properly aligned achievement system with level thresholds
11. `011_add_functions_module.sql` - Add Module 6: Functions and Methods (difficulty 3, 200 XP)
12. `012_add_functions_exercises.sql` - Add 3 exercises for Functions module (50+60+90 XP = 200 total)
13. `013_fix_loops_listas_xp.sql` - Fix XP mismatches in Loops (115→125) and Listas (130→175) modules
14. `014_add_functions_achievement.sql` - Add "Arquiteto de Código" achievement (700 XP, Level 8)
15. `015_add_variaveis_exercises.sql` - Add 4 new exercises to Variáveis module (75→185 XP total)

### User Management Scripts
Utility scripts for managing user data (see `scripts/USER_MANAGEMENT.md` for detailed docs):

**016_reset_user_progress.sql** - Reset user progress while keeping account:
- Deletes all exercise/module progress
- Removes all unlocked achievements
- Resets XP to 0 and level to 1
- Keeps user account active
- Use for: testing, user restart requests

**017_delete_user_completely.sql** - Permanently delete user and all data:
- ⚠️ Irreversible deletion of user account
- Removes all progress, achievements, profile, and auth record
- Use for: GDPR/LGPD compliance, test account cleanup
- **Defaults to ROLLBACK for safety**

## Type System

All core types defined in `lib/types.ts`:
- `Module`, `LearningContent` - Module structure with optional educational content
- `ModuleExercise`, `UserExerciseProgress` - Individual exercises and their progress tracking
- `UserProgress`, `User` - User data and module-level progress
- `Achievement`, `UserAchievement` - Gamification achievements

Import from `@/lib/types` when referencing these interfaces.

Key structures:
- `LearningContent`: `{ theory: string, examples: string[], tips: string[], keyPoints: string[] }`
- `ModuleExercise`: Includes `hints?: string[]` for optional guidance
- `UserExerciseProgress`: Tracks `attempts` counter in addition to completion

## Styling

- Uses Tailwind CSS v4 with custom configuration
- Custom utility classes: `pixel-shadow`, `pixel-shadow-sm`
- IBM Plex Mono font for monospace aesthetic
- Theme system via `next-themes` with `theme-provider.tsx`
