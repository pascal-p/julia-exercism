const NON_LETTERS = r"[^a-zA-Z0-9]+"
const DEFL = '.'

## A convenience macro
macro loop(n, incr_fn, decr_fn)
    quote
        local ix = 1
        while true
            ix = $(esc(incr_fn))(ix)
            ix > $(esc(n)) && break
            ix = $(esc(decr_fn))(ix)
            ix > $(esc(n)) && break
        end
    end
end

function check_fn(msg::AbstractString, rails::Integer)
    rails ≤ 0 && throw(ArgumentError("rails should be strictly positive - got: $(rails)"))
    rails == 1 && return false
    (isempty(msg) || rails > length(msg)) && return false
    true
end

"""
    @enc_dec_checker fn

Inject `check_fn` validation at the start of `fn(msg, rails)` so invalid `rails`
throw `ArgumentError` and trivial cases (`rails == 1`, empty, or `rails > length(msg)`)
return `String(msg)` immediately.
"""
macro enc_dec_checker(fn::Expr)
    sig = fn.args[1]
    while sig.head === :where || sig.head === :(::)
        sig = sig.args[1]
    end
    arg_name(a) = a isa Expr && a.head === :(::) ? a.args[1] : a
    msg, rails = arg_name(sig.args[2]), arg_name(sig.args[3])

    fn.args[2] = quote
        check_fn($msg, $rails) || return String($msg)
        $(fn.args[2])
    end
    return esc(fn)
end

@enc_dec_checker function encode(msg::AbstractString, rails::Integer)
    ## 1 - check msg, rails, distribute the chars on the rails
    rows = replace(msg, NON_LETTERS => "") |> msg -> fill_rails(msg, rails)

    ## 2 - get the non '.' chars from a row(rail)
    λ(r) = filter(ch -> ch != DEFL, rows[r])

    ## 3 - accumulate all chars in one array and stringify
    foldl((a, jx) -> (push!(a, λ(jx)...); a), collect(1:rails); init = []) |>
    a -> join(a, "")
end

@enc_dec_checker function decode(msg::AbstractString, rails::Integer)
    ## fill with placeholder, and replace it
    fill_rails("?" ^ length(msg), rails) |>
    rows -> repl_placeholder!(msg, rows, rails) |> rows -> read_rails(rows, rails)
end

##
## internals
##

init_rows(n::Integer, rails::Integer) = [fill('.', n) for _ = 1:rails]

function repl_placeholder!(msg, rows, rails)
    chars = collect(msg)
    lix = 1
    for r ∈ 1:rails, ix ∈ 1:length(rows[r])
        if rows[r][ix] == '?'
            rows[r][ix] = chars[lix]
            lix += 1
        end
    end
    rows
end

function read_rails(rows, rails::Integer)
    n = length(rows[1]) ## Assume all rails have same lengths
    msg = ""

    readfn = function (ix, start_, end_; incr = 1)
        for r ∈ start_:incr:end_
            msg = string(msg, rows[r][ix])
            ix += 1
            ix > n && break
        end
        ix
    end

    read_incr(ix) = readfn(ix, 1, rails)
    read_decr(ix) = readfn(ix, rails - 1, 2; incr = -1)

    @loop(n, read_incr, read_decr)
    msg
end

function fill_rails(msg::AbstractString, rails::Integer; defl = DEFL)
    chars = collect(msg)
    n = length(chars)
    rows = init_rows(n, rails)

    fill_incr = function (ix)
        s, e = 1, rails
        for r ∈ s:e
            rows[r][ix] = chars[ix] # side-effect rows for fill_decr
            ix += 1
            ix > n && break
        end
        ix
    end

    fill_decr = function (ix)
        s, e = rails - 1, 2
        for r ∈ s:-1:e
            rows[r][ix] = chars[ix] # side-effect rows for fill_incr
            ix += 1
            ix > n && break
        end
        ix
    end

    @loop(n, fill_incr, fill_decr)
    rows
end
