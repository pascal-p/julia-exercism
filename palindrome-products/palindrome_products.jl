const FT{T} = Union{Tuple{T,Vector{Tuple{T,T}}},Nothing} where {T}

struct Factors{T<:Integer}
    min_val::FT{T}
    max_val::FT{T}

    function Factors{T}(; min_factor::T = 1, max_factor::T = 9) where {T}
        min_factor > max_factor && throw(
            ArgumentError("min_factor $(min_factor) must be < max_factor $(max_factor)"),
        )

        new(
            smallest_palindrome_factors(min_factor, max_factor),
            largest_palindrome_factors(min_factor, max_factor),
        )
    end
end

largest(f::Factors{T}) where {T} = f.max_val
smallest(f::Factors{T}) where {T} = f.min_val

for (m, kind) ∈ ((:largest, "largest"), (:smallest, "smallest"))
    doc = """
        $(m)(; min_factor::Integer = 1, max_factor::Integer = 9)
        $(m)(f::Factors)

    Return `(value, factors)` for the $(kind) palindrome product of two integers in
    `min_factor:max_factor`, or `nothing` if no palindrome product exists in that range.
    Throws `ArgumentError` if `min_factor > max_factor`.
    """
    @eval begin
        @doc $doc function $(m)(; min_factor::Integer = 1, max_factor::Integer = 9)
            x, y = promote(min_factor, max_factor)
            Factors{typeof(x)}(; min_factor = x, max_factor = y) |> f -> $(m)(f)
        end
    end
end

##
## Internal Helpers
##
function is_palindrome(p::T)::Bool where {T}
    # how many digits
    # ndigits = 0
    # q = p
    # while q > 0
    #     q ÷= 10
    #     ndigits += 1
    # end
    ndigits = Base.ndigits(p)

    pow = n = ndigits ÷ 2
    q, m = p, zero(p)
    while n < ndigits
        q, r = divrem(q, 10)
        m = 10 * m + r  # m as the reverse
        n += 1
    end
    m == p ÷ (10^pow)
end

function smallest_palindrome_factors(a::T, b::T)::FT{T} where {T}
    best::Union{T,Nothing} = nothing
    factors = Tuple{T,T}[]

    for x ∈ a:b
        best !== nothing && x * x > best && break  # we can no longer find a smaller palindrome product

        for y ∈ x:b
            p = x * y
            best !== nothing && p > best && break  # found the smallest y such that p > best, no point continuing

            if is_palindrome(p)                    # is p a palindrome?
                if best === nothing || p < best    # yes, set new best (special case best was nothing)
                    empty!(factors)                # reset currently memorized factors, we have a better candidate
                    best = p
                    push!(factors, (x, y))
                elseif p == best                   # tie, add
                    push!(factors, (x, y))
                end
            end
        end
    end
    best === nothing ? nothing : (best, factors)   # FT{T}
end


function largest_palindrome_factors(a::T, b::T)::FT{T} where {T}
    best::Union{T,Nothing} = nothing
    factors = Tuple{T,T}[]

    for x ∈ b:-1:a
        best !== nothing && x * b < best && break  # can no longer find a larger palindrome product

        for y ∈ b:-1:x                             # NOTE: reverse order
            p = x * y
            best !== nothing && p < best && break  # found the largest y such that p < best, no point continuing

            if is_palindrome(p)                    # is p a palindrome?
                if best === nothing || p > best    # yes, set new best (special case best was nothing)
                    empty!(factors)                # reset currently memorized factors, we have a better candidate
                    best = p
                    push!(factors, (x, y))
                elseif p == best                   # tie, add
                    push!(factors, (x, y))
                end
            end
        end
    end
    best === nothing ? nothing : (best, reverse!(factors))  # FT{T}
end

# (gen_palindrome_factors(a::T, b::T)::Vector{FT{T}}) where {T} =
#     [smallest_palindrome_factors(a, b), largest_palindrome_factors(a, b)]  # Vector{FT{T}}
