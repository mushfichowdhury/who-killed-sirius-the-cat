# Future improvements

Unticked items aren't built yet. The game works fine as a single page for now, so pick these up when they're needed.

**Decided:** this is a browser game only. There will never be an app. Cases don't get harder through the week: each day is one case, all at about the same difficulty. No leaderboard: a chart shows how your time compares with everyone's.

## Before launch

- [ ] Decide whether to keep test mode (`?test`), which has the "Skip case" button. Regular players never see it.

## The name

The game used to be called "Curiosity Killed the Cat". Everything now says "Who Killed Sirius the Cat?", including the repo, the web address and the Supabase project.

The old repo, `curiosity-killed-the-cat`, only sends people from the old address to the new one. Don't delete it while old links might still be used.

Leave the `cktc-` names in the code alone. They're where players' progress is saved, so changing them would wipe it.

## Daily play

- [x] **A new case every day** at each player's own midnight, with a countdown. Cases are written up to January 27, 2027.
- [x] **Three suspects in every case, for now.** Four took too long. The page can still show four, and the old four-suspect cases are in this repo's history from 29 December 2026.
- [ ] **Write more cases** before then. Without one, the start screen says more are on the way.
- [x] **The cases have their own file,** `cases.js`. New ones go at the end.
- [x] **Every case is checked by code:** exactly one solution, and no clue that can be ignored.
- [x] **No "too obvious" pairs.** Don't put two things in a case that seem to belong together (an icicle and the North Pole, King Kong and the Empire State Building) unless a clue says outright where one of them goes. Code can't check this, so read new cases for it.
- [x] **Only really famous names.** Movie and cartoon characters are great. If a friend might ask "who's that?", pick someone else.
- [x] **Only places everyone knows, too.** Countries, the most famous cities and landmarks, or everyday spots like the post office. No small cities, and no clue that needs a geography lesson.
- [x] **No tricky groups.** When a clue says "in Europe" or "in a city", it should be obvious which places count and which don't. No Reykjavik or Moscow for Europe, for example.
- [x] **Streaks.** Days in a row with that day's own case solved.
- [x] **Past cases,** which don't extend a streak.
- [x] **Outfits for Sirius** at 3, 7, 14, 30 and 100 cases solved. Today's and past cases count. Practice and replays don't.
- [x] **Practice mode:** ten extra cases that never count toward scores, streaks or outfits.
- [x] **Titles** for your time, **petting Sirius,** and who everyone accused first.

## Competing

- [x] **"Faster than 84% of players"** and a chart of everyone's times, in Supabase (see `database.sql`).
- [x] **Scored on time.** The nine lives show it running out. A wrong accusation adds 30 seconds.
- [x] **Stop guessing from paying off.** Done: a wrong accusation costs two lives and doesn't say what was wrong.
- [ ] **Check scores on a server.** The answers and scoring are in the page today, so anyone reading the code can find the killer or fake a score. For comparisons people can trust, the server should hold the answer, time the case and work out the score.
- [x] **Close the reload loophole.** Done: the clock runs from when a case is first opened, even if the page is reloaded or closed.
- [ ] **Stop second attempts.** A private window or cleared browser data still gives someone a fresh first try. Only a server with sign-in can really stop that.

## Accounts

- [ ] **Keep it playable without signing in.** Give each guest a random player ID and save their progress in the browser.
- [ ] **Optional sign-in,** only for keeping scores across devices. Supabase can do this too.

## Look and feel

- [x] Sirius's face as the browser tab and home screen icon, and a picture when the link is shared
- [x] A results screen, and what each clue meant after a solve
- [x] A share menu on phones
- [ ] One fixed yarn color per suspect
- [ ] A real video of the how-to-play demo, for sharing

## Later

- [ ] **Multiplayer:** race friends on the same case
- [ ] **Extra case packs** or ads, if it ever needs to pay for itself

## Reference: how Krillion is built

Looked up on 29 December 2026 from krillion.io's site code, [privacy policy](https://krillion.io/privacy) and [FAQ](https://krillion.io/faq). It is made by one person. krillion.me appears to be a copycat.

| Part | Krillion uses | What this game would need |
|---|---|---|
| Pages | Next.js, React, Tailwind | The single page is enough for now |
| Hosting | Vercel | GitHub Pages, until there is server code |
| Database | Neon (Postgres) | Supabase, for the chart of times |
| Sign-in | Google through Firebase, optional | Supabase, optional |
| Multiplayer | Cloudflare | Only if multiplayer happens |
| Money | Stripe for purchases, Mediavine for ads | Nothing yet |

Krillion needs a server from the start because it checks typed answers against huge lists. This game has a few fixed tiles, so it only needs one for fair public scores.
