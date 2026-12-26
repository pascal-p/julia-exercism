using Printf, Dates

import Base: +, -, show
import Dates: Hour, Minute, Second

const HOURS_PER_DAY = 24
const MINS_PER_HOUR = 60
const SECS_PER_MIN = 60
const SECS_PER_HOUR = MINS_PER_HOUR * SECS_PER_MIN
const MINS_PER_DAY = HOURS_PER_DAY * MINS_PER_HOUR
const SECS_PER_DAY = HOURS_PER_DAY * SECS_PER_HOUR

"""
    Clock(h::Integer, m::Integer, s::Integer = 0)
    Clock(h::Hour, m::Minute, s::Second = Second(0))

Represent a 24-hour time of day without a date, normalized to
`0 ≤ hour < 24`, `0 ≤ min < 60`, `0 ≤ sec < 60`.

Supports `+` and `-` with `Dates.Hour`, `Dates.Minute`, `Dates.Second`,
and `Dates.CompoundPeriod`, equality comparison, and `show` formatting as
`"HH:MM"` (or `"HH:MM:SS"` when seconds are non-zero).
"""
struct Clock
    hour::Hour
    min::Minute
    sec::Second

    Clock(h::Integer, m::Integer, s::Integer = 0) = new(convert_hms(h, m, s)...)
end

Clock(h::Hour, m::Minute, s::Second = Second(0)) = Clock(h.value, m.value, s.value)

function show(io::IO, clock::Clock)
    if clock.sec.value == 0
        @printf(io, "\"%02d:%02d\"", clock.hour.value, clock.min.value)
    else
        @printf(
            io,
            "\"%02d:%02d:%02d\"",
            clock.hour.value,
            clock.min.value,
            clock.sec.value
        )
    end
end

##
## Arithmetic ops
##

+(clock::Clock, h::Hour) =
    Clock(clock.hour.value + mod(h.value, HOURS_PER_DAY), clock.min.value, clock.sec.value)
+(h::Hour, clock::Clock) = clock + h
-(clock::Clock, h::Hour) =
    Clock(clock.hour.value - mod(h.value, HOURS_PER_DAY), clock.min.value, clock.sec.value)

+(clock::Clock, m::Minute) =
    Clock(clock.hour.value, clock.min.value + mod(m.value, MINS_PER_DAY), clock.sec.value)
+(m::Minute, clock::Clock) = clock + m
-(clock::Clock, m::Minute) =
    Clock(clock.hour.value, clock.min.value - mod(m.value, MINS_PER_DAY), clock.sec.value)

+(clock::Clock, s::Second) =
    Clock(clock.hour.value, clock.min.value, clock.sec.value + mod(s.value, SECS_PER_DAY))
+(s::Second, clock::Clock) = clock + s
-(clock::Clock, s::Second) =
    Clock(clock.hour.value, clock.min.value, clock.sec.value - mod(s.value, SECS_PER_DAY))

+(clock::Clock, cp::Dates.CompoundPeriod) = foldl(+, cp.periods; init = clock)
+(cp::Dates.CompoundPeriod, clock::Clock) = clock + cp
-(clock::Clock, cp::Dates.CompoundPeriod) = foldl(-, cp.periods; init = clock)

##
## Internal Helpers
##

function convert_hms(h::Integer, m::Integer, s::Integer = 0)
    total_sec = mod(
        Int(mod(h, HOURS_PER_DAY)) * SECS_PER_HOUR +
        Int(mod(m, MINS_PER_DAY)) * SECS_PER_MIN +
        Int(mod(s, SECS_PER_DAY)),
        SECS_PER_DAY,
    )
    hour, rem_sec = divrem(total_sec, SECS_PER_HOUR)
    min, sec = divrem(rem_sec, SECS_PER_MIN)
    (Hour(hour), Minute(min), Second(sec))
end
