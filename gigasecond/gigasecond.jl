using Dates

const GIGASECOND = Second(1_000_000_000)

"""
    add_gigasecond(date::DateTime) -> DateTime
    add_gigasecond(date::Date) -> DateTime

Return the `DateTime` exactly one gigasecond (`10^9` seconds) after `date`.
A `Date` is treated as midnight (`00:00:00`) on that calendar day.
"""
add_gigasecond(date::DateTime) = date + GIGASECOND
add_gigasecond(date::Date) = add_gigasecond(DateTime(date))
