# Forever Scourgestone

A small World of Warcraft: Forever addon that hands in your Scourgestones for you at Argent Dawn officers.

Talk to an officer and the addon hands in every Scourgestone turn-in you have enough stones for, one after another, until you run out.

## What it hands in

| Stone | Item ID | Stones per turn-in |
| --- | --- | --- |
| Minion's Scourgestone | 12840 | 20 |
| Invader's Scourgestone | 12841 | 10 |
| Corruptor's Scourgestone | 12843 | 1 |

Other quests from the same NPC are never touched.

## How it works

1. Right-click an Argent Dawn officer who takes Scourgestones.
2. The addon picks the first Scourgestone turn-in you have enough stones for, accepts it if needed, hands it in and takes the reward.
3. When the officer's window comes back after a hand-in, the addon moves on to the next turn-in you can afford. It stops when you don't have enough stones for any of them.

After each hand-in it prints a line in chat, such as `turned in Minion's Scourgestone (20 left)`.

A few things it won't do for you:

- **Reward choices:** if a turn-in offers more than one reward to pick from, the addon stops and asks you to choose.
- **Not enough stones:** if the game says a turn-in can't be completed yet, the addon skips that turn-in for 30 seconds and tells you, so it doesn't open and close the window over and over.

## Pausing

- Hold **Shift** while you talk to the officer to pause the addon for that visit and click through yourself.
- Use `/scourge off` to turn it off until you turn it back on.

## Commands

| Command | What it does |
| --- | --- |
| `/scourge` | Turn auto turn-in on or off |
| `/scourge on` | Turn auto turn-in on |
| `/scourge off` | Turn auto turn-in off |
| `/scourge status` | Show whether it's on, and how many of each stone you have |
| `/scourge quiet` | Turn the "turned in ..." chat messages on or off |
| `/scourge changelog` | Show what changed in each version |

Your settings are saved per account and kept between sessions. Auto turn-in and chat messages are both on by default.

## Install

1. Download the latest `ForeverScourgestone-<version>.zip` from the [Releases page](https://github.com/drackdaddy/ForeverScourgestone/releases).
2. Unzip it into `World of Warcraft\_forever_\Interface\AddOns`, so that you have `AddOns\ForeverScourgestone\ForeverScourgestone.toc`.
3. Restart the game, or log out to the character screen, and check that **Forever Scourgestone** is enabled in the AddOns list.

## Languages

The addon finds the turn-ins by matching the stone names in the quest titles. It uses your client's own item names, so it should work in any language. If an item isn't cached yet, it falls back to the English name, and in that case a non-English client may need one more visit to the officer before it starts working.

## Rules and safety

- Free, with no ads and no donation requests.
- Uses only normal quest and gossip functions, which aren't protected, so it works in or out of combat and never touches secure frames.
- Sends no chat or addon messages to other players.

## License

MIT, see [LICENSE](LICENSE).
