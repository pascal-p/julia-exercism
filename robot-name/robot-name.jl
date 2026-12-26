using Random

const MAX_NAMES = 26 * 26 * 1000

mutable struct NamePool
    remaining::Int
    swaps::Dict{Int,Int}
end

NamePool(capacity::Int = MAX_NAMES) = NamePool(capacity, Dict{Int,Int}())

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
    return String(buf)
end

function _draw_id!(pool::NamePool)
    rem = pool.remaining
    rem == 0 && error("All robot names have been exhausted")
    jx = rand(1:rem)
    id = get(pool.swaps, jx, jx - 1)
    if jx != rem
        pool.swaps[jx] = get(pool.swaps, rem, rem - 1)
    end
    delete!(pool.swaps, rem)
    pool.remaining = rem - 1
    return id
end

_next_name!(pool::NamePool = NAME_POOL) = _format_name(_draw_id!(pool))

mutable struct Robot
    name::String

    Robot() = new("")
end

function reset!(instance::Robot)
    instance.name = ""
    return instance
end

function name(instance::Robot)
    isempty(instance.name) && (instance.name = _next_name!())
    return instance.name
end
