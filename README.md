# BLOCKDIVE

## Supabase leaderboard is connected

The Supabase project `foqeguymcuycchytsskx` now has the `blockdive_leaderboard` table and a deployed `leaderboard` Edge Function. The function's public GET endpoint returns the current top scores; POST saves a nickname's score only if it beats that nickname's previous all-time best, independent of the question set.

The browser uses the Supabase publishable key, which is intended to be public. The elevated service-role key stays inside the Edge Function environment. RLS is enabled on the table; only the server-side function can read/write it.

## Vercel hosting

The site is static. In Vercel, set Root Directory to `./`, leave Build Command and Install Command empty, and set Output Directory to `public`. The repository must contain the project files, including `public/index.html`; this workspace has not pushed files into the user's Git repository or created a Vercel deployment.

## Fair-play note

Nicknames are case-insensitive and scores are range-checked from 0 to 1,400 (seven questions, up to 200 points each). The answer ladder is 10 / 50 / 75 / 100 / 150 / 200; well-known front-page hits are capped at 10, while less obvious specific titles can reach the top tier. Since the browser submits the final score, a technically savvy user could still spoof it; robust anti-cheat would require validating each round and answer server-side.

The updated bank has 30 randomized question topics, at least 220 distinct answer entries for every prompt, a dedicated Anime Battlegrounds prompt, and expanded anime, shooter, survival, fighting, tower-defense, story, gear, and creator lists. The global leaderboard is visible on the home page and remains available in the game sidebar. The game-title bank was compiled from category-tagged Roblox experience charts; classic gear names are from the Roblox gear catalog archive.
