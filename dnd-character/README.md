# D&D Character

For a game of [Dungeons & Dragons][DND], each player starts by generating a
character they can play with. This character has, among other things, six
abilities; strength, dexterity, constitution, intelligence, wisdom and
charisma. These six abilities have scores that are determined randomly. You
do this by rolling four 6-sided dice and record the sum of the largest three
dice. You do this six times, once for each ability.

Your character's initial hitpoints are 10 + your character's constitution
modifier. You find your character's constitution modifier by subtracting 10
from your character's constitution, divide by 2 and round down.

Write a random character generator that follows the rules above.

For example, the six throws of four dice may look like:

* 5, 3, 1, 6: You discard the 1 and sum 5 + 3 + 6 = 14, which you assign to strength.
* 3, 2, 5, 3: You discard the 2 and sum 3 + 5 + 3 = 11, which you assign to dexterity.
* 1, 1, 1, 1: You discard the 1 and sum 1 + 1 + 1 = 3, which you assign to constitution.
* 2, 1, 6, 6: You discard the 1 and sum 2 + 6 + 6 = 14, which you assign to intelligence.
* 3, 5, 3, 4: You discard the 3 and sum 5 + 3 + 4 = 12, which you assign to wisdom.
* 6, 6, 6, 6: You discard the 6 and sum 6 + 6 + 6 = 18, which you assign to charisma.

Because constitution is 3, the constitution modifier is -4 and the hitpoints are 6.

## Notes

Most programming languages feature (pseudo-)random generators, but few
programming languages are designed to roll dice. One such language is [Troll].

[DND]: https://en.wikipedia.org/wiki/Dungeons_%26_Dragons
[Troll]: http://hjemmesider.diku.dk/~torbenm/Troll/

## Source

Simon Shine, Erik Schierboom [https://github.com/exercism/problem-specifications/issues/616#issuecomment-437358945](https://github.com/exercism/problem-specifications/issues/616#issuecomment-437358945)

## Lessons learned

- **Concrete struct fields & unified random defaults:** Replaced abstract `::Integer` fields in `DNDCharacter` (and the abstract `Vector{Integer}` in the separate 0-arg outer constructor) with concrete `Int` fields. Changing keyword defaults from hardcoded `3` to `ability()` means partial constructors like `DNDCharacter(intelligence = 17, constitution = 10)` actually roll random unspecified abilities and eliminates the redundant 0-arg constructor.
- **Exact, overflow-free `modifier`:** Replaced float division `floor(Int, (ability - 10) / 2)` (which loses precision on large integers like `10^18 + 1` and fails on `BigInt`) with `fld(score, 2) - 5` for signed integers and `signed(score ÷ 2) - 5` for `Unsigned` subtypes (avoiding unsigned underflow on scores `< 10` while remaining exact up to `typemax(UInt128)`).
- **Zero-allocation `ability()`:** Replaced `sort(rand(1:6, 4), rev = true)[1:end-1] |> sum` (3 heap allocations + sort) with a 4-roll loop subtracting the minimum roll (`total - lowest`), allocating 0 bytes.
- **Proper `DomainError` & docstrings:** Used two-argument `DomainError(score, msg)` so `err.val` preserves the invalid score, replaced tuple bounds with `VALID_RANGE = 3:18` and `∈`, and moved Python-style in-body strings into proper Julia `"""..."""` docstrings above each definition.

## Interactive Notebook

Launch the Pluto notebook from inside `dnd-character/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./dnd-character_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
