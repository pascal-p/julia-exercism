const NATIONALITIES = ["English", "Spaniard", "Ukrainian", "Norwegian", "Japanese"]
const COLORS = ["Red", "Green", "Ivory", "Yellow", "Blue"]
const DRINKS = ["Coffee", "Tea", "Milk", "Orange Juice", "Water"]
const SMOKES = ["Old Gold", "Kools", "Chesterfields", "Lucky Strike", "Parliaments"]
const PETS = ["Dog", "Snails", "Fox", "Horse", "Zebra"]

function permutations(lst::AbstractVector{T}) where {T}
    n = length(lst)
    n == 0 && return [T[]]
    n == 1 && return [collect(lst)]

    result = Vector{Vector{T}}()
    for ix ∈ eachindex(lst)
        rest = [lst[jx] for jx ∈ eachindex(lst) if jx ≠ ix]
        for perm ∈ permutations(rest)
            push!(result, [lst[ix]; perm])
        end
    end
    result
end

function eq(x, xs::AbstractVector, y, ys::AbstractVector)
    ix = findfirst(==(x), xs)
    iy = findfirst(==(y), ys)
    ix !== nothing && iy !== nothing && ix == iy
end

function adj(x, xs::AbstractVector, y, ys::AbstractVector)
    ix = findfirst(==(x), xs)
    iy = findfirst(==(y), ys)
    ix !== nothing && iy !== nothing && abs(ix - iy) == 1
end

function solve()
    # Rule 10: The Norwegian lives in the first house.
    nationalities = filter(xs -> xs[1] == "Norwegian", permutations(NATIONALITIES))
    # Rule 9: Milk is drunk in the middle house.
    drinks = filter(xs -> xs[3] == "Milk", permutations(DRINKS))
    # Rule 6: The green house is immediately to the right of the ivory house.
    colors = filter(
        xs -> findfirst(==("Green"), xs) - findfirst(==("Ivory"), xs) == 1,
        permutations(COLORS),
    )
    smokes = permutations(SMOKES)
    pets = permutations(PETS)

    solutions = Vector{
        Vector{
            NamedTuple{
                (:house, :nationality, :color, :drink, :smoke, :pet),
                Tuple{Int,String,String,String,String,String},
            },
        },
    }()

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
                            house = h,
                            nationality = ns[h],
                            color = cs[h],
                            drink = ds[h],
                            smoke = ss[h],
                            pet = ps[h],
                        ) for h ∈ 1:5
                    ]
                    push!(solutions, houses)
                end
            end
        end
    end

    solutions
end

function drinks_water()
    sol = only(solve())
    only(h.nationality for h ∈ sol if h.drink == "Water")
end

function owns_zebra()
    sol = only(solve())
    only(h.nationality for h ∈ sol if h.pet == "Zebra")
end
