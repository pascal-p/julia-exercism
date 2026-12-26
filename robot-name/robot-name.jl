const MAX_NAMES = 26 * 26 * 1000

"""
    NamePool(capacity::Int = MAX_NAMES)

Collision-free random ID pool backed by a sparse Fisher-Yates shuffle over
`0:(capacity - 1)`. Every draw runs in O(1) time without retries and guarantees
uniqueness until all `capacity` IDs are exhausted.
"""
mutable struct NamePool
    remaining::Int
    swaps::Dict{Int,Int}

    function NamePool(capacity::Int = MAX_NAMES)
        0 ≤ capacity ≤ MAX_NAMES ||
            throw(ArgumentError("capacity must be in 0:$MAX_NAMES, got $capacity"))
        new(capacity, Dict{Int,Int}())
    end
end

const NAME_POOL = NamePool()

function _format_name(id::Int)
    letters, digits = divrem(id, 1000)
    l1, l2 = divrem(letters, 26)
    d1, rem = divrem(digits, 100)
    d2, d3 = divrem(rem, 10)
    buf = Vector{UInt8}(undef, 5)
    @inbounds begin
        buf[1] = UInt8('A') + UInt8(l1)
        buf[2] = UInt8('A') + UInt8(l2)
        buf[3] = UInt8('0') + UInt8(d1)
        buf[4] = UInt8('0') + UInt8(d2)
        buf[5] = UInt8('0') + UInt8(d3)
    end
    String(buf)
end

function _draw_id!(pool::NamePool)
    rem = pool.remaining
    rem == 0 && error("All robot names have been exhausted")
    jx = rand(1:rem)
    id = get(pool.swaps, jx, jx - 1)
    jx ≠ rem && (pool.swaps[jx] = get(pool.swaps, rem, rem - 1))
    delete!(pool.swaps, rem)
    pool.remaining = rem - 1
    id
end

_next_name!(pool::NamePool = NAME_POOL) = _format_name(_draw_id!(pool))

"""
    Robot()

Create a new robot with factory settings (initially unnamed until `name` is
first queried).
"""
mutable struct Robot
    name::String

    Robot() = new("")
end

"""
    reset!(instance::Robot)

Wipe `instance`'s name back to factory settings and return `instance`.
A fresh unique name is assigned lazily on the next call to `name(instance)`.
"""
function reset!(instance::Robot)
    instance.name = ""
    instance
end

"""
    name(instance::Robot)

Return `instance`'s unique factory name in the format `^[A-Z]{2}[0-9]{3}\$`,
lazily assigning one if `instance` is newly created or has been reset.
"""
function name(instance::Robot)
    isempty(instance.name) && (instance.name = _next_name!())
    instance.name
end
