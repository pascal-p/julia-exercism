
const LIMIT = 3999

const YA_MAP = Dict{Int,String}(
    1 => "I",
    2 => "II",
    3 => "III",
    4 => "IV",
    5 => "V",
    6 => "VI",
    7 => "VII",
    8 => "VIII",
    9 => "IX",
    10 => "X",
    50 => "L",
    100 => "C",
    500 => "D",
    1000 => "M",
)

to_roman(_::Bool) = throw(ArgumentError("Not implemented for boolean"))

function to_roman(number::Integer)
    !(1 ≤ number ≤ LIMIT) &&
        throw(ErrorException("$(number) outside validity interval 1 ≤ number ≤ $(LIMIT)]"))

    haskey(YA_MAP, number) && return YA_MAP[number]
    roman, p = "", 1000

    ## Closure
    function roman_helper(num, p)
        targs = if num ≤ 3
            (YA_MAP[p] ^ num)                    # Ex. 30 => XXX

        elseif num == 4
            (YA_MAP[p], YA_MAP[5*p])             # Ex. 40 => XL

        elseif num < 9
            (YA_MAP[5*p], YA_MAP[p] ^ (num - 5)) # Ex. 70 => LXX

        else # 9
            @assert num == 9
            (YA_MAP[p], YA_MAP[10*p])            # Ex. 90 => XC

        end

        string(roman, targs...)
    end

    while true
        number, rem = divrem(number, p)

        if number > 0
            if p == 1000
                roman = string(roman, YA_MAP[p] ^ number)

            elseif p == 100 || p == 10
                roman = roman_helper(number, p)

            elseif p == 1
                roman = string(roman, YA_MAP[number])
            end
        end

        rem == 0 && break
        number, p = rem, div(p, 10)
    end

    roman
end
