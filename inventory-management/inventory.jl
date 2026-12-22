function create_inventory(items::AbstractVector)
    inventory = Dict{eltype(items),UInt}()

    for k ∈ items
        if haskey(inventory, k)
            inventory[k] += 1
        else
            get!(inventory, k, 1)
        end
    end

    inventory
end

function add_items!(inventory::AbstractDict{K,V}, items::AbstractVector) where {K,V}
    for k ∈ items
        if haskey(inventory, k)
            inventory[k] += one(V)
        else
            get!(inventory, k, one(V))
        end
    end

    inventory
end

function decrement_items!(inventory::AbstractDict{K,V}, items::AbstractVector) where {K,V}
    for k ∈ items
        haskey(inventory, k) && inventory[k] > zero(V) && (inventory[k] -= one(V))
    end

    inventory
end

function remove_item!(inventory::AbstractDict, item)
    haskey(inventory, item) && (pop!(inventory, item))

    inventory
end

list_inventory(inventory::AbstractDict{K,V}) where {K,V} =
    sort!(Tuple{K,V}[(k, v) for (k, v) ∈ inventory if v > zero(V)]; by = first)
