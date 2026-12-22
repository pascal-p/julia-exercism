# Phone Number

Clean up user-entered phone numbers so that they can be sent SMS messages.

The **North American Numbering Plan (NANP)** is a telephone numbering system used by many countries in North America like the United States, Canada or Bermuda. All NANP-countries share the same international country code: `1`.

NANP numbers are ten-digit numbers consisting of a three-digit Numbering Plan Area code, commonly known as *area code*, followed by a seven-digit local number. The first three digits of the local number represent the *exchange code*, followed by the unique four-digit number which is the *subscriber number*.

The format is usually represented as

```text
(NXX)-NXX-XXXX
```

where `N` is any digit from 2 through 9 and `X` is any digit from 0 through 9.

Your task is to clean up differently formatted telephone numbers by removing punctuation and the country code (1) if present.

For example, the inputs
- `+1 (613)-995-0253`
- `613-995-0253`
- `1 613 995 0253`
- `613.995.0253`

should all produce the output

`6139950253`

**Note:** As this exercise only deals with telephone numbers used in NANP-countries, only 1 is considered a valid country code.

## Source

Event Manager by JumpstartLab [http://tutorials.jumpstartlab.com/projects/eventmanager.html](http://tutorials.jumpstartlab.com/projects/eventmanager.html)

## Lessons learned

- **Tightened NANP regex:** Replaced `\+?(1)?` (which accepted a bare `+` without country code `1`, e.g. `"+(223) 456-7890"`) with `(?:\+?1[\s.-]*)?`. Replaced loose optional paren classes `[\s\.\(\-]* ... [\)\s\.\-]*` (which accepted unbalanced or doubled parentheses like `"(223 456-7890"` and `"((223)) 456-7890"`) with mutually exclusive balanced alternatives `(?:\(\s*([2-9][0-9]{2})\s*\)|([2-9][0-9]{2}))`.
- **Strict ASCII digits:** Used `[0-9]` explicitly instead of `\d` so non-ASCII Unicode digits (e.g. `'٢'`, `'١'`) are unambiguously rejected.
- **Generic `AbstractString` support & lower allocations:** Specialized `clean(::Union{String,SubString{String}})` for zero-copy PCRE matching and added `clean(s::AbstractString) = clean(String(s))` so exotic `AbstractString` types (e.g. `Test.GenericString`) work without `MethodError`. Replaced `join(m.captures[2:end], "")` with `area = something(m.captures[1], m.captures[2])` and `string(area, m.captures[3], m.captures[4])` to avoid allocating a slice vector.
- **Idiomatic Julia & docstring:** Added a standard docstring with 4-space indented signature `clean(phone_number::AbstractString) -> Union{String,Nothing}`, examples, short-circuit `m === nothing && return nothing` guard, implicit final return, and `∈` in `runtests.jl` loops.

## Interactive Notebook

Launch the Pluto notebook from inside `phone-number/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./phone-number_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
