"""
    is_leap_year(year::Integer) -> Bool

Return `true` if `year` is a leap year in the (proleptic) Gregorian calendar.

Throws an `ArgumentError` if `year` is a `Bool`.
"""
is_leap_year(year::Integer) =
    iszero(year % 4) && (!iszero(year % 100) || iszero(year % 400))

is_leap_year(::Bool) = throw(ArgumentError("year must be an integer, not Bool"))
