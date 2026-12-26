using Printf, Dates

import Base: +, -, show
import Dates: Hour, Minute, Second

struct Clock
    hour::Hour
    min::Minute
    sec::Second

    function Clock(h::Integer, m::Integer, s::Integer = 0)
        new(convert_hms(h, m, s)...)
    end
end

Clock(h::Hour, m::Minute, s::Second = Second(0)) = Clock(h.value, m.value, s.value)

function Base.show(io::IO, clock::Clock)
    if clock.sec.value == 0
        print(io, @sprintf("\"%02d:%02d\"", clock.hour.value, clock.min.value))
    else
        print(
            io,
            @sprintf(
                "\"%02d:%02d:%02d\"",
                clock.hour.value,
                clock.min.value,
                clock.sec.value
            ),
        )
    end
end

##
## Arithmetic ops
##

+(clock::Clock, h::Hour) =
    Clock(clock.hour.value + mod(h.value, 24), clock.min.value, clock.sec.value)
+(h::Hour, clock::Clock) = clock + h
-(clock::Clock, h::Hour) =
    Clock(clock.hour.value - mod(h.value, 24), clock.min.value, clock.sec.value)

+(clock::Clock, m::Minute) =
    Clock(clock.hour.value, clock.min.value + mod(m.value, 1440), clock.sec.value)
+(m::Minute, clock::Clock) = clock + m
-(clock::Clock, m::Minute) =
    Clock(clock.hour.value, clock.min.value - mod(m.value, 1440), clock.sec.value)

+(clock::Clock, s::Second) =
    Clock(clock.hour.value, clock.min.value, clock.sec.value + mod(s.value, 86400))
+(s::Second, clock::Clock) = clock + s
-(clock::Clock, s::Second) =
    Clock(clock.hour.value, clock.min.value, clock.sec.value - mod(s.value, 86400))

function +(clock::Clock, cp::Dates.CompoundPeriod)
    c = clock
    for p in cp.periods
        c = c + p
    end
    return c
end

+(cp::Dates.CompoundPeriod, clock::Clock) = clock + cp

function -(clock::Clock, cp::Dates.CompoundPeriod)
    c = clock
    for p in cp.periods
        c = c - p
    end
    return c
end

##
## Internal Helpers
##

function convert_hms(h::Integer, m::Integer, s::Integer = 0)
    total_sec =
        mod(Int(mod(h, 24)) * 3600 + Int(mod(m, 1440)) * 60 + Int(mod(s, 86400)), 86400)
    hour, rem_sec = divrem(total_sec, 3600)
    min, sec = divrem(rem_sec, 60)
    return (Hour(hour), Minute(min), Second(sec))
end
