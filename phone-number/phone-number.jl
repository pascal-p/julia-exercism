# Strict ASCII digits ([0-9]), optional +1/1 country code, and balanced area-code parens.
const NANP =
    r"\A\s*(?:\+?1[\s.-]*)?(?:\(\s*([2-9][0-9]{2})\s*\)|([2-9][0-9]{2}))[\s.-]*([2-9][0-9]{2})[\s.-]*([0-9]{4})\s*\z"

"""
    clean(phone_number::AbstractString) -> Union{String,Nothing}

Clean a user-entered North American Numbering Plan (NANP) phone number into a
10-digit ASCII `String`, or return `nothing` if the input is invalid.

Valid NANP numbers follow `(NXX)-NXX-XXXX` (with optional leading country code
`1` or `+1`), where `N ∈ 2:9` and `X ∈ 0:9`. Accepted separators are whitespace,
dots (`.`), and hyphens (`-`), and balanced parentheses may wrap the area code.

# Examples
```julia
clean("+1 (613)-995-0253") # "6139950253"
clean("613.995.0253")      # "6139950253"
clean("(023) 456-7890")    # nothing
```
"""
function clean(phone_number::Union{String,SubString{String}})
    m = match(NANP, phone_number)
    m === nothing && return nothing

    area = something(m.captures[1], m.captures[2])
    string(area, m.captures[3], m.captures[4])
end

clean(phone_number::AbstractString) = clean(String(phone_number))
