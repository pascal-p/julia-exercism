# Bowling

## Instructions

Score a bowling game.

Bowling is a game where players roll a heavy ball to knock down pins
arranged in a triangle. Write code to keep track of the score
of a game of bowling.

## Scoring Bowling

The game consists of 10 frames. A frame is composed of one or two ball
throws with 10 pins standing at frame initialization. There are three
cases for the tabulation of a frame.

* An open frame is where a score of less than 10 is recorded for the
  frame. In this case the score for the frame is the number of pins
  knocked down.

* A spare is where all ten pins are knocked down by the second
  throw. The total value of a spare is 10 plus the number of pins
  knocked down in their next throw.

* A strike is where all ten pins are knocked down by the first
  throw. The total value of a strike is 10 plus the number of pins
  knocked down in the next two throws. If a strike is immediately
  followed by a second strike, then the value of the first strike
  cannot be determined until the ball is thrown one more time.

Here is a three frame example:

| Frame 1         | Frame 2       | Frame 3                |
| :-------------: |:-------------:| :---------------------:|
| X (strike)      | 5/ (spare)    | 9 0 (open frame)       |

Frame 1 is (10 + 5 + 5) = 20

Frame 2 is (5 + 5 + 9) = 19

Frame 3 is (9 + 0) = 9

This means the current running total is 48.

The tenth frame in the game is a special case. If someone throws a
strike or a spare then they get a fill ball. Fill balls exist to
calculate the total of the 10th frame. Scoring a strike or spare on
the fill ball does not give the player more fill balls. The total
value of the 10th frame is the total number of pins knocked down.

For a tenth frame of X1/ (strike and a spare), the total value is 20.

For a tenth frame of XXX (three strikes), the total value is 30.

## Requirements

Write code to keep track of the score of a game of bowling. It should
support two operations:

* `roll(pins: int)` is called each time the player rolls a ball.  The
  argument is the number of pins knocked down.
* `score(): int` is called only at the very end of the game.  It
  returns the total score for that game.

## Lessons learned

- **Option B (`bowling_v1.jl` — `PairNInt` frame pairs + state stack):**
  - **Avoiding globals & type piracy:** Made `NInt`, `PairNInt`, `SType`, and `ZERO` `const`, and replaced `import Base: sum` / `sum(::PairNInt)` with a local `pair_sum` helper.
  - **Strike vs. spare classification:** `isstrike` must check `pair.first == 10` only (not `first == 0 && second == 10`), and `isspare` must check `!isstrike(pair) && pair_sum(pair) == 10` so `(0, 10)` is scored as a spare, not a strike.
  - **10th-frame & bonus-roll boundaries:** Rejecting extra rolls requires checking both `isspare`/`isstrike` on frame 10 (including open non-zero 10th frames like `(3, 4)` and spare + `10` bonus).
  - **Pure `score(game)` & mutating `roll!`:** `score(game)` must never mutate `game.pair`/`game.ix` (especially before throwing on incomplete games), and `roll!` should accept `pins::Integer` (rejecting `Bool`) and return `game`.
- **Option A (`bowling.jl` — flat `rolls::Vector{SType}` + explicit state machine):**
  - Storing raw validated rolls in `rolls::Vector{UInt16}` and tracking `(frame, first_roll, bonus_left, done)` eliminates fake 11th/12th `Pair` frames, `Union{Integer,Nothing}` boxing, and the `Vector{String}` state stack.
  - `score(game)` reduces to a zero-allocation, non-mutating 10-frame loop (`rolls[ix] == 10` → `+ rolls[ix+1] + rolls[ix+2]`, spare → `+ rolls[ix+2]`, open → `+ rolls[ix+1]`).

### Based on

The Bowling Game Kata at but UncleBob - http://butunclebob.com/ArticleS.UncleBob.TheBowlingGameKata

