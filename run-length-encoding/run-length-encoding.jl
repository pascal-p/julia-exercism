_is_valid_char(ch::Char) = 'A' ≤ ch ≤ 'Z' || 'a' ≤ ch ≤ 'z' || ch == ' '

function check_valid(ch::Char)
    _is_valid_char(ch) || throw(ArgumentError("Not a valid character: $(repr(ch))"))
end

function encode(str::AbstractString)
    peeled = Iterators.peel(str)
    isnothing(peeled) && return ""

    pch, rest = peeled
    check_valid(pch)
    count = 1
    nstr = ""

    for cch ∈ rest
        check_valid(cch)

        if cch == pch
            count += 1
        else
            nstr = string(nstr, count > 1 ? count : "", pch)
            count, pch = 1, cch
        end
    end

    string(nstr, count > 1 ? count : "", pch)
end

function decode(str::AbstractString)
    isempty(str) && return ""

    snum, dec = "", ""
    for cch ∈ str
        if '0' ≤ cch ≤ '9'
            snum = string(snum, cch)
        elseif _is_valid_char(cch)
            if !isempty(snum)
                num = parse(Int, snum)
                dec = string(dec, cch^num)
                snum = ""
            else
                dec = string(dec, cch)
            end
        else
            throw(ArgumentError("Not a valid character: $(repr(cch))"))
        end
    end

    isempty(snum) || throw(ArgumentError("Trailing count with no character: $(repr(snum))"))
    dec
end
