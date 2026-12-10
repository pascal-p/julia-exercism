# OCR Numbers

Given a 3 x 4 grid of pipes, underscores, and spaces, determine which number is represented, or whether it is garbled.

# Step One

To begin with, convert a simple binary font to a string containing 0 or 1.

The binary font uses pipes and underscores, four rows high and three columns wide.

```text
     _   #
    | |  # zero.
    |_|  #
         # the fourth row is always blank
```
Is converted to "0"


```text
         #
      |  # one.
      |  #
         # (blank fourth row)
```
Is converted to "1"  
If the input is the correct size, but not recognizable, your program should return '?'  
If the input is the incorrect size, your program should return an error.

# Step Two

Update your program to recognize multi-character binary strings, replacing garbled numbers with ?

# Step Three

Update your program to recognize all numbers 0 through 9, both individually and as part of a larger string.

```text
 _ 
 _|
|_ 
   
```
Is converted to "2"


```text
      _  _     _  _  _  _  _  _  #
    | _| _||_||_ |_   ||_||_|| | # decimal numbers.
    ||_  _|  | _||_|  ||_| _||_| #
                                 # fourth line is always blank
```
Is converted to "1234567890"

# Step Four

Update your program to handle multiple numbers, one per line. When converting several lines, join the lines with commas.

```text
    _  _ 
  | _| _|
  ||_  _|
         
    _  _ 
|_||_ |_ 
  | _||_|
         
 _  _  _ 
  ||_||_|
  ||_| _|
         
```
Is converted to "123,456,789"

## Hints

Your converter should validate its input and raise a `ArgumentError` with a meaningful message if it receives a string that isn't a valid OCR number.


## Running the tests

To run the tests, run `julia runtests.jl`


## Lessons learned

- **Input validation (empty & ragged grids):** Checking `isempty(vstr)` prevents `String[]` from slipping past `length(vstr) % NL == 0` into a `BoundsError`. Recording `nc = length(first(vstr))` once, checking `nc % NC == 0`, and validating the remaining rows with `all(s -> length(s) == nc, @view(vstr[2:end]))` catches ragged rows in a single short-circuiting, zero-allocation pass (replacing `all(map(...))`). Note that macro calls inside function arguments need parentheses — `@view(vstr[2:end])` — so the parser does not swallow the following argument.
- **Type invariance & generic signatures:** Because Julia's parametric containers are invariant (`Vector{SubString{String}} <: Vector{AbstractString}` is `false`), typing inputs as `AbstractVector{<:AbstractString}` allows `convert` to accept `Vector{String}`, `Vector{SubString{String}}` (e.g., from `split`), and `@view` (`SubArray`) slices.
- **UTF-8-safe slicing — Option A vs. Option B:** Julia strings are indexed by UTF-8 byte offsets, not character positions, so `s[c:(c+NC-1)]` throws `StringIndexError` on multi-byte characters (e.g., `"|é|| |"`). Two UTF-8-safe chunking strategies are implemented and selected via zero-byte **singleton strategy types** (`abstract type OCRStrategy end`) for compile-time dispatch with no runtime branching:
  - **Option A — `PartitionStrategy` (`Iterators.partition` + `zip`):** Uses `Iterators.partition(vstr, NL)` for 4-row bands and `zip(Iterators.partition.(band, NC)...)` to walk each band column-by-column. `Iterators.partition(row, NC)` is lazy, UTF-8-aware, and yields zero-copy `SubString` slices automatically.
  - **Option B — `NextIndStrategy` (`nextind` + `SubString`):** Implements `row_chunks(s, nc)` explicitly by stepping UTF-8 byte indices with `firstindex`, `nextind(s, ix, nc - 1)`, and `nextind(s, jx)` and slicing `SubString(s, ix, jx)`, then zipping `row_chunks.(band, NC)...` across the band. Makes the underlying UTF-8 cursor mechanics explicit while staying zero-copy on string data.
  - Both strategies are verified for parity in `runtests.jl` via a parameterized `@testset ... for strat in (PartitionStrategy(), NextIndStrategy())`.
- **Type-stable $O(1)$ lookup & $O(n)$ string building:** Inverting `DIGIT_MAP` to `Dict{NTuple{NL,String},Char}` turns `lookup` into a single $O(1)$ `get(FLIP_DIGIT_MAP, tstr, '?')` returning a concrete `Char` (avoiding `Union{Int,Char}` and linear scans); Julia's matching `==` and `hash` for `SubString` and `String` allow zero-allocation lookups directly on `NTuple{4,SubString{String}}`. Nested `join(..., ',')` replaces quadratic `rs = string(rs, ...)` concatenation and trailing-comma slicing.

## Interactive Notebook
Launch the Pluto notebook from inside `ocr-numbers/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./ocr-numbers_pluto.jl")'
```

## Source

Inspired by the Bank OCR kata [http://codingdojo.org/cgi-bin/wiki.pl?KataBankOCR](http://codingdojo.org/cgi-bin/wiki.pl?KataBankOCR)
