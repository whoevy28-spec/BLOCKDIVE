# BLOCKDIVE

## Supabase leaderboard is connected

The Supabase project `foqeguymcuycchytsskx` has the `blockdive_leaderboard` table and a deployed `leaderboard` Edge Function. Its public GET endpoint returns the current top scores; POST saves a nickname's score only if it beats that nickname's previous all-time best, independent of the question set. Both the GET path and a valid POST were live-tested successfully; the temporary test row was deleted immediately afterward. The results screen includes the nickname field and a **Post score** button; failed global saves now show the actual error and keep a clearly labeled device-only backup.

The gameplay view now uses a full-screen, pixel-inspired deep-ocean layout with a surface line, ship, fish silhouettes, depth/score HUD, prompt card, and bottom answer/timer controls. A block-style Robloxian replaces the old icon. The ocean remains crisp (no backdrop blur); after each accepted answer the Robloxian smoothly descends to a deeper position and stays there, with water effects animating during the dive. The Roblox Horror Games bank includes curated titles such as The Mimic and Apeirophobia, with common hits kept at low rarity scores.

The browser uses the Supabase publishable key, which is intended to be public. The elevated service-role key stays inside the Edge Function environment. RLS is enabled on the table; only the server-side function can read/write it.

## Vercel hosting

The site is static. In Vercel, set Root Directory to `./`, leave Build Command and Install Command empty, and set Output Directory to `public`. The repository must contain the project files, including `public/index.html`; this workspace has not pushed files into the user's Git repository or created a Vercel deployment.

## Fair-play note

Nicknames are case-insensitive and scores are range-checked from 0 to 1,400 (seven questions, up to 200 points each). The answer ladder is 10 / 50 / 75 / 100 / 150 / 200. Scores are calibrated by topic: iconic, instantly recognizable picks such as Dominus and Korblox are 10; popular niche titles usually land around 50–100; harder-to-recall answers can reach 150–200. Low-traffic Chiikawa Tycoon is 200, while Z Battlegrounds is 150. Since the browser submits the final score, a technically savvy user could still spoof it; robust anti-cheat would require validating each round and answer server-side.

The updated bank has 30 randomized question topics, at least 220 distinct answer entries for every prompt, a dedicated Anime Battlegrounds prompt, and expanded anime, shooter, survival, fighting, tower-defense, story, gear, and creator lists. The Gears prompt includes 2,270 unique normalized names from the 2,317-item official Roblox classic-gear archive. Gear rarity uses catalog favorite counts (top favorites score 10; low-favorite or unranked items score 150–200). Mainstream game answers are also downweighted across matching topics using Roblox's top-playing chart snapshot. Sources: https://roblox.github.io/gear/data/catalog.json and https://www.roblox.com/charts/top-playing-now. The global leaderboard is visible on the home page and results screen.
