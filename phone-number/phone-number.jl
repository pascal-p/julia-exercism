const NANP =
    r"\A\s*(?:\+?1[\s.-]*)?(?:\(\s*([2-9][0-9]{2})\s*\)|([2-9][0-9]{2}))[\s.-]*([2-9][0-9]{2})[\s.-]*([0-9]{4})\s*\z"

"""
NANP numbers are ten-digit numbers consisting of a three-digit Numbering Plan Area code, commonly known as area code,
followed by a seven-digit local number. The first three digits of the local number represent the exchange code,
followed by the unique four-digit number which is the subscriber number.

Note: As this exercise only deals with telephone numbers used in NANP-countries, only 1 is considered a valid country code.

The format is usually represented as
  (NXX)-NXX-XXXX
  where N is any digit from 2 through 9 and X is any digit from 0 through 9.

or example, the inputs
    +1 (613)-995-0253
    613-995-0253
    1 613 995 0253
    613.995.0253

should all produce the output
    6139950253
"""
function clean(phone_number::Union{String,SubString{String}})
    m = match(NANP, phone_number)
    m === nothing && return nothing

    area = something(m.captures[1], m.captures[2])
    string(area, m.captures[3], m.captures[4])
end

clean(phone_number::AbstractString) = clean(String(phone_number))
