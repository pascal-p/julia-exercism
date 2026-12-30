const NATIONALITIES = ["English", "Spaniard", "Ukrainian", "Norwegian", "Japanese"]
const COLORS = ["Red", "Green", "Ivory", "Yellow", "Blue"]
const DRINKS = ["Coffee", "Tea", "Milk", "Orange Juice", "Water"]
const SMOKES = ["Old Gold", "Kools", "Chesterfields", "Lucky Strike", "Parliaments"]
const PETS = ["Dog", "Snails", "Fox", "Horse", "Zebra"]

const House = @NamedTuple{
    house::Int,
    nationality::String,
    color::String,
    drink::String,
    smoke::String,
    pet::String,
}

"""
    permutations(lst::AbstractVector{T}) -> Vector{Vector{T}}

Return all positional permutations of `lst`. Returns `[T[]]` for an empty vector.
"""
function permutations(lst::AbstractVector{T}) where {T}
    n = length(lst)
    n == 0 && return [T[]]
    n == 1 && return [collect(lst)]

    result = Vector{Vector{T}}()
    sizehint!(result, factorial(n))
    for ix ∈ eachindex(lst)
        rest = [lst[jx] for jx ∈ eachindex(lst) if jx ≠ ix]
        for perm ∈ permutations(rest)
            push!(result, [lst[ix]; perm])
        end
    end
    result
end

"""
    eq(x, xs::AbstractVector, y, ys::AbstractVector) -> Bool

Return `true` iff `x` in `xs` and `y` in `ys` occupy the same index.
Returns `false` if either element is absent.
"""
function eq(x, xs::AbstractVector, y, ys::AbstractVector)
    ix = findfirst(==(x), xs)
    iy = findfirst(==(y), ys)
    ix !== nothing && iy !== nothing && ix == iy
end

"""
    adj(x, xs::AbstractVector, y, ys::AbstractVector) -> Bool

Return `true` iff `x` in `xs` and `y` in `ys` occupy adjacent indices (`|ix - iy| == 1`).
Returns `false` if either element is absent.
"""
function adj(x, xs::AbstractVector, y, ys::AbstractVector)
    ix = findfirst(==(x), xs)
    iy = findfirst(==(y), ys)
    ix !== nothing && iy !== nothing && abs(ix - iy) == 1
end

"""
    right_of(x, xs::AbstractVector, y, ys::AbstractVector) -> Bool

Return `true` iff `x` in `xs` is immediately to the right of `y` in `ys` (`ix - iy == 1`).
Returns `false` if either element is absent.
"""
function right_of(x, xs::AbstractVector, y, ys::AbstractVector)
    ix = findfirst(==(x), xs)
    iy = findfirst(==(y), ys)
    ix !== nothing && iy !== nothing && ix - iy == 1
end

"""
    solve() -> Vector{Vector{House}}

Solve the classic 5-house Zebra Puzzle by constraint-pruned search over attribute
permutations. Returns all valid 5-house assignments (unique for the standard clues).
"""
function solve()
    # Rule 10: The Norwegian lives in the first house.
    nationalities = filter(xs -> xs[1] == "Norwegian", permutations(NATIONALITIES))
    # Rule 9: Milk is drunk in the middle house.
    drinks = filter(xs -> xs[3] == "Milk", permutations(DRINKS))
    # Rule 6: The green house is immediately to the right of the ivory house.
    colors = filter(xs -> right_of("Green", xs, "Ivory", xs), permutations(COLORS))
    smokes = permutations(SMOKES)
    pets = permutations(PETS)

    solutions = Vector{Vector{House}}()

    for ns ∈ nationalities, cs ∈ colors
        # 2. The Englishman lives in the red house.
        # 15. The Norwegian lives next to the blue house.
        eq("Red", cs, "English", ns) || continue
        adj("Norwegian", ns, "Blue", cs) || continue

        for ds ∈ drinks
            # 4. Coffee is drunk in the green house.
            # 5. The Ukrainian drinks tea.
            eq("Coffee", ds, "Green", cs) || continue
            eq("Ukrainian", ns, "Tea", ds) || continue

            for ss ∈ smokes
                # 8. Kools are smoked in the yellow house.
                # 13. The Lucky Strike smoker drinks orange juice.
                # 14. The Japanese smokes Parliaments.
                eq("Kools", ss, "Yellow", cs) || continue
                eq("Lucky Strike", ss, "Orange Juice", ds) || continue
                eq("Parliaments", ss, "Japanese", ns) || continue

                for ps ∈ pets
                    # 3. The Spaniard owns the dog.
                    # 7. The Old Gold smoker owns snails.
                    # 11. The man who smokes Chesterfields lives next to the man with the fox.
                    # 12. Kools are smoked in the house next to the house where the horse is kept.
                    eq("Spaniard", ns, "Dog", ps) || continue
                    eq("Old Gold", ss, "Snails", ps) || continue
                    adj("Chesterfields", ss, "Fox", ps) || continue
                    adj("Kools", ss, "Horse", ps) || continue

                    houses = [
                        (
                            house = hx,
                            nationality = ns[hx],
                            color = cs[hx],
                            drink = ds[hx],
                            smoke = ss[hx],
                            pet = ps[hx],
                        ) for hx ∈ 1:5
                    ]
                    push!(solutions, houses)
                end
            end
        end
    end

    solutions
end

"""
    drinks_water() -> String

Return the nationality of the resident who drinks water.
"""
drinks_water() = only(h.nationality for h ∈ only(solve()) if h.drink == "Water")

"""
    owns_zebra() -> String

Return the nationality of the resident who owns the zebra.
"""
owns_zebra() = only(h.nationality for h ∈ only(solve()) if h.pet == "Zebra")
