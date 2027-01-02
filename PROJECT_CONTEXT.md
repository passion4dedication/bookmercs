# Bookmercs: project context

Social reading tracker for friends. This file is for any AI assistant. Assume no earlier chat history.

## Owner
Coding beginner. Wants short replies, simple steps and careful use of tokens.

## Stack
- `index.html`: the whole app (HTML, CSS, JavaScript).
- `docs/database.sql`: database record, including upgrades. Never run the whole file on the live project.
- Hosting: GitHub Pages, repo `passion4dedication/bookmercs`, branch `main`. Live: https://passion4dedication.github.io/bookmercs/
- Backend: Supabase free plan (Auth, Postgres with row level security, `avatars` storage).
- Username login: Supabase Edge Function `login` with "Verify JWT" off. Code is in `login-function.ts`.
- Book search: Open Library, with Google Books as backup.
- Keys in `index.html` are public ones (Supabase publishable key, restricted Google key). Never add a secret or service_role key.

## Workflow
1. Ask before starting big work, including tasks in a pasted handover note.
2. Start from the latest `main`. Read only the parts you are changing.
3. Make small changes and keep existing features working.
4. Check UI changes with phone-sized screenshots and made-up data.
5. Deliver the complete file under its usual name. No numbered copies.
6. New SQL goes in `run-this.sql` (same name every time) with only the new code, and is also added to `docs/database.sql`.
7. Reply briefly: what changed, what was not tested, what the owner does next.
8. The owner replaces the file in the local `bookmercs` folder and runs in PowerShell there:

       git add <changed files>
       git commit -m "Short description"
       git pull --rebase
       git push

## Features
- Sign-up with username, optional picture and yearly goal, then adding first books. Login by email or username.
- Shelves: reading (percent), want to read, read in the past.
- Adding a book: big "I want to read" and "I'm reading" buttons, smaller "already finished".
- Feed: Reading Now strip and activity with relative times (date after a week). Want-to-read entries show no progress.
- Friends and invite links, cheers, comments, ratings, reviews, notes with spoiler hiding.
- Private 1-on-1 streak challenges that must be accepted. No public leaderboard.
- Notifications, bottom nav with icons and badges.

## Design
Apple-inspired, minimal, polished, responsive. Large, easy-to-tap buttons.

## Not yet confirmed
- Whether Upgrade 6 (end of `docs/database.sql`) has been run in Supabase.
- The latest features have not been fully tested with real accounts.
