"""
    create_inventory(items::AbstractVector)

Create a new inventory dictionary mapping each item in `items` to its count as `UInt`.
"""
create_inventory(items::AbstractVector) = add_items!(Dict{eltype(items),UInt}(), items)

"""
    add_items!(inventory::AbstractDict{K,V}, items::AbstractVector) where {K,V}

Increment the count in `inventory` for each occurrence of an item in `items`,
mutating and returning `inventory`.
"""
function add_items!(inventory::AbstractDict{K,V}, items::AbstractVector) where {K,V}
    for item ∈ items
        inventory[item] = get(inventory, item, zero(V)) + one(V)
    end
    inventory
end

"""
    decrement_items!(inventory::AbstractDict{K,V}, items::AbstractVector) where {K,V}

Decrement the count in `inventory` for each occurrence of an item in `items`,
clamping counts at zero and ignoring missing items. Mutates and returns `inventory`.
"""
function decrement_items!(inventory::AbstractDict{K,V}, items::AbstractVector) where {K,V}
    for item ∈ items
        count = get(inventory, item, zero(V))
        count > zero(V) && (inventory[item] = count - one(V))
    end
    inventory
end

"""
    remove_item!(inventory::AbstractDict, item)

Remove `item` and its count from `inventory` if present, mutating and returning `inventory`.
"""
remove_item!(inventory::AbstractDict, item) = delete!(inventory, item)

"""
    list_inventory(inventory::AbstractDict{K,V}) where {K,V}

Return all `(item, quantity)` pairs from `inventory` with positive quantity,
sorted by item name.
"""
list_inventory(inventory::AbstractDict{K,V}) where {K,V} =
    sort!(Tuple{K,V}[(k, v) for (k, v) ∈ inventory if v > zero(V)]; by = first)
