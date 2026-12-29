---
name: lost-tower-hero
description: Make a character for testing in the user's Lost Tower save - any class, floor and level, with the best gear, jewels and open floors. Use whenever the user asks for a new or test character, the best set, all floors open, wants to try or see the newest changes, floors, items or bosses themselves, or says their test character died, lost its gear or is too weak.
---

# Test characters for Lost Tower

`tools/hero.sh` does all of it: it picks the best gear for that floor, works on a copy, checks that the other characters and the vault are the same, keeps a copy of the old save beside it, and only then writes. Never write into `save.json` by hand.

```
bash tools/hero.sh list                                  # who is there, how many places are left
TRY=1 LOOK=1 bash tools/hero.sh new name=Reaper          # only try, with pictures shots/hero_list, _bag, _floor.png
bash tools/hero.sh new name=Reaper                       # really
bash tools/hero.sh new name=Ember cls=mage floor=30 plus=9 weapon=marrow
bash tools/hero.sh refill name=Reaper                    # it exists: new level, gear and bag
```

Options: `name cls floor level plus weapon weapon2 coins jewels`. Without them: knight, the last floor that exists, level = 4 x floor, +15, 200000 coins, 30 of each jewel. New kinds of items and new floors are used by themselves, because it reads the tables of the game. The bag also has the unique pieces of the last ten floors and one plain armor to try jewels on.

## Steps

1. `list`. There are 5 places at most, and a name can be used once.
2. Choose from what the user wants to see. "Best set": no options. Something new: that floor, and `weapon=` for a new weapon. A fair fight (is the boss too hard?): `plus=7` or so, because +15 legendary gear makes everything easy. Say this to the user.
3. `TRY=1 LOOK=1`, and look at the three pictures with Read.
4. The same line without `TRY`. The new character is the one that "Continue" plays.
5. Tell the user the name, what it wears, which floors are open, and where the copy of the old save is.

## Careful

- **The save is the user's.** `refill` moves what that character wears and carries to the vault, keeps its coins, and stops if there is no room (`drop=1` throws the old things away, only if the user says so). Use it only for a character that the user named. If all 5 places are used, ask which one may be refilled, or let the user delete one in the menu (Characters, X). Never delete one yourself.
- The game must be closed, because it would write its own save over the new one. The tool stops when it sees the window "Lost Tower". Ask the user to close it, do not stop it. The Godot editor may stay open.
- If the tool says FAILED or shows an error, nothing was saved.
- A new kind of slot, a new class or a new bonus: add it to `LIKES` in `tools/make_hero.gd`.
