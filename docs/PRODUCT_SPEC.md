# Queue Magic — Product Spec

Nov 20, 2026 · @Bassma

## Overview

Queue Magic is a mobile hub of short, Disney-themed games that groups play while waiting in Disneyland lines. Each game fits a few minutes, and new games can be added over time.

**Problem.** Waits at Disneyland often run 30–90 minutes. Groups already have their phones out, but most phone games are solo, need a table, or take too long to set up.

**Who it's for.**

- **Groups of 3+** (families, friend groups): party games like the imposter game
- **Pairs** (couples, two friends): 2-player word and guessing games
- **Solo visitors**: a Hidden Mickey journal and daily puzzles

**What makes it different.** Generic party-game apps don't know where you are. This app can use the park itself: the ride you're waiting for, the details in its line, and things to find around the park.

## Design principles

Every game has to pass these five tests.

1. **Playing in under 10 seconds.** No account, no lobby code for one-phone games. Open, pick, play.
2. **Works with weak signal.** Indoor lines can have poor reception, so one-phone games run fully offline.
3. **Fits a switchback.** A round lasts 1–3 minutes, so the group can stop when the line moves.
4. **Fits any group.** Prefer games that work with 2 and still work with 6.
5. **Uses the park when it can.** The ride you're in line for, things you can see, things you find.

## Game hub and labels

The home screen asks one question, **"How many of you?"** (1, 2, 3–4, 5+), and shows only the games that fit. An optional second question, "Which ride are you in line for?", unlocks ride-specific content.

Every game carries the same labels, so adding a new game only means filling them in:

| Label | Values | Used for |
| --- | --- | --- |
| Players | min–max, e.g. 2–8 | The "How many of you?" filter |
| Solo-friendly | yes / no | Showing games to people visiting alone |
| Phones | one phone / each player's phone | Whether the game needs a connection |
| Ride-specific | yes / no | Whether the game needs a chosen ride |
| Mode | co-op / competitive | Letting pairs pick a non-competitive game |
| Round length | minutes | Matching rounds to the posted wait time |

All games also share building blocks: player setup, a timer, scoring, and a content pack picker. Building these once keeps each new game small.

## Game catalog

Seventeen game ideas, sorted by how much work each takes to build. Most work on one phone passed around the group, which keeps them offline-friendly.

| Game | Players | Phones | Solo | Ride-specific | Mode | Build effort |
| --- | --- | --- | --- | --- | --- | --- |
| Imposter | 3–8 | One | No | Optional | Competitive | Low |
| Mind meld | 2–8 | One (passed) | No | No | Co-op | Low |
| Password | 2–6 | One | No | No | Co-op | Low |
| Forehead guessing | 2–8 | One | No | No | Co-op | Low |
| 20 questions | 2–6 | One | No | No | Competitive | Low |
| Name chain | 2–6 | One | No | No | Competitive | Low |
| I Spy in line | 2–6 | One | No | Yes | Competitive | Low |
| Taboo-style | 2–8 | One | No | No | Teams | Low |
| Daily Wordle-style | 1+ | Each | Yes | No | Solo, compare | Low–Medium |
| Wavelength-style | 2–8 | One | No | No | Co-op | Medium |
| Category race | 2–8 | Each, or passed | No | No | Competitive | Medium |
| Daily Connections-style | 1+ | One or each | Yes | No | Solo or co-op | Medium |
| Line scavenger hunt | 1+ | One | Yes | Yes | Co-op | Medium (content-heavy) |
| Emoji race | 2–8 | Each | No | No | Competitive | Medium–High |
| Codenames Duet-style | 2 | Each | No | No | Co-op | Medium–High |
| Hidden Mickey journal | 1+ | Each | Yes | No | Solo | Medium–High |
| Hidden Mickey challenge | 2+ | Each | No | No | Competitive | High |

## Game rules

### Group games (3+)

- **Imposter.** Everyone privately sees the same secret word (a ride, character or movie) except one player, who sees "You're the imposter." Players take turns giving a one-word clue, then vote on who the imposter is. The imposter wins by surviving the vote or guessing the word.
- **Taboo-style.** Based on Taboo, the party game where you describe a word without saying its listed forbidden words. Example: describe Matterhorn Bobsleds (Disneyland's snowy-mountain roller coaster) without "mountain," "snow" or "Yeti." Works with 2, but plays best in two teams.

### 2-player games (most also scale up)

- **Mind meld.** Both players see a prompt ("name a Pixar movie") and secretly type an answer, then reveal together. A match scores a point.
- **Password.** One player sees a secret word and gives one-word clues until the partner guesses it. Fewer clues means more points.
- **Wavelength-style.** Based on Wavelength, the game where one player gives a clue to help a partner guess a hidden spot on a scale. Example: the scale runs from "calmest ride" to "scariest ride," the target is 70% toward scary, and the clue is a ride name.
- **Forehead guessing.** Like Heads Up, where you hold the phone to your forehead and others describe the word shown. Tilt down for correct, up to pass.
- **20 questions.** One player secretly picks a character, ride or movie. The other asks up to 20 yes/no questions. The app tracks the count and gives the picker a prompt if they're stuck.
- **Name chain.** Like Shiritori, the Japanese word-chain game: each answer starts with the last letter of the previous one, using only Disney names. Getting stuck before the timer ends loses the round.
- **Category race.** Like Scattergories, where answers score only if nobody else thought of them. The app shows a letter and a category ("a villain starting with M"), and players type answers before time runs out.
- **Codenames Duet-style.** Based on Codenames Duet, the co-op 2-player version of Codenames, where one-word clues point a partner to the right words in a grid. Each player sees a different secret key, so it needs two phones.
- **I Spy in line.** One player picks something visible in the line, and the other guesses with yes/no questions.

### Emoji race (head-to-head)

Every player gets the same emoji puzzle on their own phone at the same moment, for example a pirate flag and a wave for Pirates of the Caribbean (the boat ride through pirate scenes). The first correct answer wins the round, and a match runs 5–10 puzzles. A wrong guess locks that player out for 3 seconds, so guessing randomly doesn't pay off.

### Daily puzzles

- **Daily Wordle-style.** Like Wordle, the daily five-letter word-guessing game. Guess a daily Disney word in 6 tries, then share or compare scores.
- **Daily Connections-style.** Like NYT Connections, the daily puzzle where you sort 16 words into 4 hidden groups. Example group: "Sidekicks" (Abu, Flounder, Pascal, Meeko).

### Park-aware games

- **Line scavenger hunt.** Pick your ride and get a checklist of details to find in its line. Tap each when spotted. A "can't find this" button flags props that were moved during a refurbishment.
- **Hidden Mickey journal.** Hidden Mickeys are the three-circle Mickey head shapes Disney's designers hide in decor, rockwork and wallpaper around the parks. Users log each find with a photo, rough location and date, and build a collection over many visits.
- **Hidden Mickey challenge.** A group view of everyone's journals: who found the most today. Finds could later be confirmed by other users.

## Content packs

Words and prompts are kept apart from game logic in **content packs**. Every game can draw from any pack, so one new pack makes every game fresh at once.

| Pack | Example entries | Notes |
| --- | --- | --- |
| Disneyland rides | Space Mountain, Haunted Mansion, Matterhorn Bobsleds | Ride-specific packs per attraction come later |
| Characters | Stitch, Maleficent, Olaf | Can split into heroes, villains, sidekicks |
| Movies | Coco, Moana, The Lion King | Can split by era or by studio (Pixar) |
| Park food | Churros, Dole Whip, Mickey pretzels | Good for Mind meld and Category race |
| Songs (titles only) | "Let It Go," "Hakuna Matata" | Titles only, never lyrics |

Each entry carries a difficulty level (easy/medium/hard), so kids and superfans can both play.

**IP guardrails.** Disney protects its trademarks and characters aggressively. To keep the app safe to publish:

- Use names as plain text only: no character art, logos, movie stills or Disney fonts
- Keep "Disney" out of the app name and icon, and add a "fan-made, not affiliated with Disney" note
- Write all content yourself; don't copy fan sites' or guidebooks' lists (including Hidden Mickey lists)
- Never include song lyrics or movie quotes

## Technical notes

The app can reuse the Coffee Tenet stack (Flutter, Supabase, Riverpod), so the only new technical skill is real-time play.

- **One-phone games** need no backend. Content packs ship inside the app as JSON files, so these games work fully offline.
- **Content updates.** Later, packs can also be fetched from Supabase, so new words don't need an app update. The bundled copy stays as an offline fallback.
- **Emoji race (each phone).** Players join a room with a 4-letter code, and Supabase Realtime sends each puzzle to all phones at once. To be fair, the server decides who answered first, not each phone's clock.
- **Emoji race offline fallback.** The room code also seeds the puzzle order, so every phone gets the same puzzles. Each phone times its own answers, and players compare total times at the end.
- **Codenames Duet-style** uses the same rooms, with each player getting a different secret key.
- **Hidden Mickey journal** needs accounts, photo storage and optional location. Ask for location only when the user logs a find, and save the photo itself on the phone first so logging works with no signal.

## Suggested roadmap

Start with three low-effort, one-phone games that together cover pairs and groups. Ship them, test them in a real line, then add harder games.

1. **V1: the hub and three offline games.** Home screen with "How many of you?", the shared building blocks (player setup, timer, scoring), Imposter (3+), Mind meld (2+), Password (2+), and three packs: rides, characters, movies.
2. **V2: more variety and the first online game.** Wavelength-style, Forehead guessing, Daily Connections-style, and Emoji race with rooms and Supabase Realtime.
3. **Later: park-aware features.** Line scavenger hunt for 3–5 popular rides, Hidden Mickey journal, then Hidden Mickey challenge and Codenames Duet-style.

## Decisions

- **App name:** Queue Magic (no existing app with this name as of Nov 2026)
- **First game:** Imposter
- **Team:** solo
- **First platform:** iOS
- **Still open:** how to playtest — friends at home first, then a real park visit?
