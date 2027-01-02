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

## Repository Layout
Keep the repo small. Add a file when it has a job. Do not add files just to organize.

- `index.html` — the app.
- `docs/database.sql` — schema reference, including upgrades. Do not re-run the whole file on the live database.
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
- Run Upgrade 6 in the Supabase SQL editor (bottom of `docs/database.sql` only).
- Testing on a phone: feed, streaks, notifications, log out.

## Current bugs
- Add confirmed bugs here.

## Decisions
- 2027-01-02: UI follows the dark mobile mockup. Bottom tab bar plus the top segmented control. Books with no cover get a colored title plate, not a blank box.
- Challenges are already private to the two people in them. There is no public leaderboard.
- Spoiler text for shared notes is enforced in Upgrade 6, not only in the browser. Matching is by exact book title, same as the app.

## Completed work
- 2027-01-01: Pruned repo to core files; deployed latest functions and migrations (including Upgrade 5).
- 2027-01-02: Mockup UI pass on `index.html`. Upgrade 6 written, not applied to the live database.

## Last updated
2027-01-02