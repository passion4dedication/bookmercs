# Bookmercs — Project Context

## Project
Bookmercs is a social reading progress tracking app.

## Owner
Beginner developer. Explain technical changes clearly. Avoid unnecessary complexity.

## Technology
- Frontend: HTML, CSS and JavaScript in `index.html`.
- Hosting: GitHub Pages.
- Backend: Supabase.
- Authentication: Supabase Auth with username-based login through an Edge Function.
- Database: PostgreSQL with Supabase Row Level Security.

## Repository Layout (Trimmed)
- `index.html` — app entry point.
- `docs/database.sql` — baseline schema reference including Upgrades 2–5 (do not re-run on live DB).
- `PROJECT_CONTEXT.md` — AI collaboration instructions and project state.

## Development rules
- GitHub repository is the source of truth.
- Always inspect existing code before modifying it.
- Preserve existing functionality unless explicitly asked to change it.
- Never overwrite production database data.
- Never run initial database setup scripts against an existing database.
- Keep database changes in version-controlled migrations when adding new schema deltas.
- Make small, independent changes.
- Test changes before delivering files.
- Explain exactly which files changed.
- Never invent completed features or claim untested functionality works.

## Design direction
- High-quality Apple-inspired UI.
- Minimalist, polished and responsive.
- Consistent typography, spacing and interactions.
- Avoid generic dashboard styling.
- Prioritize usability on mobile and desktop.

## AI collaboration rules
- No dependency on a particular AI provider.
- Keep documentation understandable to any coding assistant.
- Record important architectural decisions.
- Maintain a clear outstanding tasks list.
- Provide concise handoffs when changing assistants.
- Never assume previous chat history is available.

## Current development priorities
- Private challenges and leaderboard privacy.
- UI/UX redesign.
- Testing and quality assurance.

## Current bugs
- Add confirmed bugs here.

## Completed work
- 2027-01-01: Pruned repo to core files; deployed latest functions and migrations (including Upgrade 5).

## Last updated
2027-01-01