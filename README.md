# BLOCKDIVE

## Supabase leaderboard is connected

The Supabase project `foqeguymcuycchytsskx` now has the `blockdive_leaderboard` table and a deployed `leaderboard` Edge Function. The function's public GET endpoint returns the current top scores; POST saves a nickname's score only if it beats that nickname's previous all-time best, independent of the question set.

The browser uses the Supabase publishable key, which is intended to be public. The elevated service-role key stays inside the Edge Function environment. RLS is enabled on the table; only the server-side function can read/write it.

## Hosting

The game is a static site in `public/index.html` and can be published to any static host. `netlify.toml` is included as one deployment option. Netlify publishing has not been run from this chat because the Netlify connector is not available; Vercel project listing also returned Access denied. The database/API are already live, but a public site URL still requires an authorized static-host deployment.

## Fair-play note

Nicknames are case-insensitive and scores are range-checked from 0 to 1,400 (seven questions, up to 200 points each). The answer ladder is 10 / 50 / 75 / 100 / 150 / 200; well-known front-page hits are capped at 10, while less obvious specific titles can reach the top tier. Since the browser submits the final score, a technically savvy user could still spoof it; robust anti-cheat would require validating each round and answer server-side.

The updated bank has 30 randomized question topics and 1,075 accepted answer entries, including a dedicated Anime Battlegrounds prompt and broader anime, shooter, survival, fighting, tower-defense, and story-game lists.
