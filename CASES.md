# Rules for writing cases

Read this before writing or changing any case, daily or practice. When a player gets stuck on a clue, fix the clue and add what it taught us here, so all the rules stay in one place.

**The main idea:** the trivia should be instant, and the logic should be the puzzle. If someone has to stop and ask "who?", "where?" or "what?", the clue is wrong.

## People

- Only names nearly everyone knows. Movie, TV, cartoon and storybook characters are great, and so are the most famous people in history.
- If a friend might ask "who's that?", pick someone else. *Dropped: Tchaikovsky, Phileas Fogg, Maid Marian.*
- Describe them by the first thing people think of. *Good: "the green ogre", "Luke Skywalker's father". Bad: "the one who melted when she got wet", or "the one who nips at your nose" for Jack Frost.* If nobody thinks of one thing right away, pick someone else.
- Use each person in only one case.
- No cats, as suspects or in clues. The last clue says "The cat was found…", which has to mean Sirius. *Dropped: the Cheshire Cat, the Cat in the Hat.*

## Places

- Countries, the most famous cities and landmarks, or everyday spots like the post office and the dentist. *Dropped: Santiago, Ibiza, the Catacombs, Kathmandu.*
- Describe them by the one thing everybody links to them. *Good: "the city with the Eiffel Tower", "the land of kangaroos".*
- No fun facts and no geography lessons. *Dropped: "the home of gummy bears", "the home of IKEA", "the city with the Red Sox".*
- Repeating a famous place in another case is better than using one people don't know.

## Weapons

- Harmless, silly, everyday things: a rubber duck, a pancake, a garden gnome. Never a real weapon.
- Say what it's for or what it looks like. *Good: "the weapon you peel".*

## Keep it PG

- No characters from R-rated movies or shows for grown-ups. *Dropped: The Simpsons, the Terminator, the Joker, Forrest Gump, Mrs. Doubtfire.*
- No gambling, drinking, drugs or anything crude. *Dropped: Las Vegas, the casino, Oktoberfest.*
- Fine to use: Harry Potter, James Bond, Jack Sparrow, superheroes, and classic monsters like Dracula.

## Clues

- Never use a name that's on one of the case's own tiles. *Bad: "nowhere near a dentist" for the dentist.*
- **No pairs that look too obvious.** Don't put two things in a case that seem to belong together, unless a clue says outright where one of them goes. If the pair is right, people guess it without any logic. If it's wrong, it's a trap. *Dropped: the icicle and the North Pole, King Kong and the Empire State Building, Paddington and London.*
- **"Nowhere near" clues** must rule out one place, and it must be clear which. *Good: "nowhere near a taco stand" for Mexico. Bad: "nowhere near Ecuador" for the Galápagos.*
- **Group clues,** like "in Europe" or "in a city", must be obvious for all three places: the two that count and the one that doesn't.
  - *Dropped from Europe: Reykjavik and Moscow.*
  - Don't mix a group clue with an everyday spot that could be anywhere. An ice rink could be in Europe too.
- **No giveaways.** No clue may tie two tiles together by itself. Players should get there by ruling things out. *Bad: "The green ogre had the weapon that holds paper together." Good: "The green ogre never had the weapon from a French bakery."* The only exceptions are practice cases 1 to 3, where people are still learning how clues work.
- With three suspects, one clue per case can name a match in a roundabout way, by ruling out the other two: "neither of the two men had the taco", or "the two women were both in Europe".
- Avoid double negatives, like "neither of the two who aren't human".
- Keep each clue under about 80 characters so it fits on small phones.

## Shape and difficulty

- Daily cases have three suspects, three weapons and three places. Four took too long.
- Five clues, then a last one that says where Sirius was found. Four aren't enough for a single answer without giveaways. Cases 1 to 9 had four and were too quick: regulars took about 40 seconds. Aim for 1 to 2 minutes.
- Practice builds up to the daily cases. 1 to 3 are easy, 4 to 10 are just like a daily case, and 11 to 20 have four of each.
- With four of each, use six clues and then the last one. Only the killer's weapon and place have to be certain. The other suspects can stay open, since players only need the killer's row, and settling everyone would take too many clues.
- Mix up the kinds of clue. Four clues in one case that all say "at a famous landmark" get boring.
- About the same difficulty every day. No harder days, and no hints.
- Each suspect has a different weapon and a different place.

## Check every case before it goes in

These can be checked by code:

- [ ] There's exactly one solution. With four suspects, exactly one for the killer.
- [ ] Every clue is needed: take any one away and the killer or their weapon is no longer certain.
- [ ] No clue ties two tiles together by itself (except practice cases 1 to 3).
- [ ] No clue contains a name from its own tiles.
- [ ] No person appears in two cases.
- [ ] Everything fits on a 320px-wide phone and in a small computer window (about 810 by 830), including when Sirius is wearing a hat.

These need a person to read the case:

- [ ] Would a friend know every name and place right away?
- [ ] Do any two tiles look like they belong together?
- [ ] Are the group and "nowhere near" clues obvious?
- [ ] Is it all PG?

## Learn from cases people have played

Before writing new cases, look at the `cases` report in Supabase: Table Editor, then the `reports` schema. It has one row per case and only the project owner can see it.

- It gives a verdict once 20 regulars (people who had solved a case before) have played. First-timers are still learning the game, so they don't count toward it.
- **Many gave up:** fewer than 70% of the people who started it finished. This one counts everyone, once 20 people have started.
- **Many wrong accusations:** fewer than 70% of regulars were right first time, or more than 15% were wrong twice. Look for an unclear clue or a pair that looks obvious but isn't.
- **Slow:** 1.5 times the usual time or more. Look for a name or clue people had to stop and think about.
- **Quick:** under 0.6 times the usual time. Look for a pair people could guess.
- `first_accusations` counts who was accused first, in the order suspects are listed in the case. If one innocent suspect gets most of the wrong ones, start with the clues about them.
- When a case teaches us something, add it to the rules above.

## Practice cases

These are in `cases.js`, since they can be public. If you replace them, change the name in `BESTS` in `index.html`, so old times don't show up on new cases. Times for cases that didn't change can be carried over there.

## Add a case

How a case is written in code is explained at the top of `cases.js`, but **don't put new ones in that file or anywhere else in this repo.** The repo is public, so anyone could read the answer early. This applies to drafts too.

Upcoming cases go in `cases.json` in the private backups repo: `n` is the case number and `data` is the case as JSON. Pushing that file sends every case that isn't out yet to the game's database. Case 1 was December 23, 2026, so case 37 is January 28, 2027. Don't skip a number.

Each case comes out by itself when its day starts somewhere in the world, at 10:00 UTC the day before. GitHub adds it to the site shortly after. Don't change a case once it's out, because people's times would no longer compare. Cases 10 and 11 are the exceptions: their clues were replaced on January 1, with the same answers.
