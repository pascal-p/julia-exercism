# Minesweeper

Add the mine counts to a completed Minesweeper board.

Minesweeper is a popular game where the user has to find the mines using
numeric hints that indicate how many mines are directly adjacent
(horizontally, vertically, diagonally) to a square.

In this exercise you have to create some code that counts the number of
mines adjacent to a given empty square and replaces that square with the
count.

The board is a rectangle composed of blank space (' ') characters. A mine
is represented by an asterisk ('\*') character.

If a given space has no adjacent mines at all, leave that square blank.

## Examples

For example you may receive a 5 x 4 board like this (empty spaces are
represented here with the '·' character for display on screen):

```
·*·*·
··*··
··*··
·····
```

And your code will transform it into this:

```
1*3*1
13*31
·2*2·
·111·
```

## Lessons learned

- **No mutation or aliasing of inputs:** Replaced the in-place `annotate!` helper and early `return minefield` paths with a pure function that always allocates and returns a fresh concrete `Vector{String}`, leaving caller inputs untouched.
- **Validation ordering & ragged empty rows:** Moved `check_minefield` before the `nc == 0` early return so inputs like `["", " "]` throw `ArgumentError` instead of bypassing the length check.
- **Generic dispatch without an overly broad `::Any` fallback:** Widened the primary signature to `AbstractVector{<:AbstractString}` (supporting views and `SubString`s) and narrowed the fallback to `AbstractVector`, returning a fresh `String[]` for empty untyped vectors (`[]`) while throwing `ArgumentError` for non-empty non-string vectors and `MethodError` for non-vectors.
- **Zero-copy row construction & direct neighbor scan:** Replaced repeated `O(n²)` `string(line, ...)` concatenation and per-cell neighbor generators with byte-level `codeunits` inspection and one `Vector{UInt8}` buffer converted via `String(buf)` per row. Using `axes(minefield, 1)` handles arbitrary 1D unit-range indexing cleanly.

## Interactive Notebook

Launch the Pluto notebook from inside `minesweeper/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./minesweeper_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
