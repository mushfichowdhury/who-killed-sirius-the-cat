# Future improvements

Unticked items aren't built yet. The game works fine as a single page for now, so pick these up when they're needed.

**Decided:** this is a browser game only. There will never be an app. Cases don't get harder through the week: each day is one case, all at about the same difficulty. No leaderboard: a chart shows how your time compares with everyone's.

## The name

The game used to be called "Curiosity Killed the Cat". Everything now says "Who Killed Sirius the Cat?", including the repo, the web address and the Supabase project.

The old repo, `curiosity-killed-the-cat`, only sends people from the old address to the new one. Don't delete it while old links might still be used.

Leave the `cktc-` names in the code alone. They're where players' progress is saved, so changing them would wipe it.

## Daily play

- [x] **A new case every day** at each player's own midnight, with a countdown. Cases are written up to January 27, 2027.
- [x] **Three suspects in every case, for now.** Four took too long. The page can still show four, and the old four-suspect cases are in this repo's history from 29 December 2026.
- [ ] **Write more cases** before then. Without one, the start screen says more are on the way.
- [x] **Upcoming cases are private.** They're in the database and come out on their day.
- [x] **The rules for writing cases** are all in [CASES.md](CASES.md). Read it before writing new ones, and add anything players trip over.
- [x] **A private report on each case,** showing which were clear, confusing, slow or too easy. See the end of [CASES.md](CASES.md).
- [x] **Count people who give up.** The report shows how many started and didn't finish, from January 1, 2027.
- [ ] **Save what people got wrong,** to see which clue confused them.
- [x] **Streaks.** Days in a row with that day's own case solved.
- [x] **Past cases,** which don't extend a streak.
- [x] **Outfits for Sirius** at 3, 7, 14, 30 and 100 cases solved. Today's and past cases count. Practice and replays don't.
- [x] **Practice mode:** ten extra cases that never count toward scores, streaks or outfits.
- [x] **Titles** for your time, **petting Sirius,** and who everyone accused first.

## Competing

- [x] **"Faster than 84% of players"** and a chart of which cat title everyone got, in Supabase (see `database.sql`). If the title times change, change them there too.
- [x] **Scored on time.** The nine lives show it running out. A wrong accusation adds 30 seconds.
- [x] **Stop guessing from paying off.** Done: a wrong accusation costs two lives and doesn't say what was wrong.
- [x] **Turn away impossible scores.** The database only takes cases that are out and times a person could manage, and limits how many scores one network can send.
- [ ] **Check answers and time cases on a server.** Only worth it with prizes, rankings or sign-in. Today's answer is still in the page, and a believable fake time would get through.
- [x] **Close the reload loophole.** Done: the clock runs from when a case is first opened, even if the page is reloaded or closed.
- [ ] **Stop second attempts.** A private window or cleared browser data still gives someone a fresh first try. Only a server with sign-in can really stop that.

## Keeping it safe

- [x] **Weekly backups** of the scores and every case, kept in the database for eight weeks.
- [x] **A backup outside Supabase,** every Monday in a private repo, kept for 90 days.
- [x] **A privacy note** on the start screen. If someone asks for their scores to be deleted, delete the rows in `results` and `starts` with their ID. Backup copies disappear within 90 days. Update it whenever the game saves something new, and before adding ads or sign-in.

## Accounts

- [ ] **Keep it playable without signing in.** Give each guest a random player ID and save their progress in the browser.
- [ ] **Optional sign-in,** only for keeping scores across devices. Supabase can do this too.

## Look and feel

- [x] Sirius's face as the browser tab and home screen icon, and a picture when the link is shared
- [x] A results screen, and what each clue meant after a solve
- [x] A share menu on phones
- [x] One yarn color per suspect: red, blue and green from the top. Yarn stays plain until a suspect is tied in.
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
