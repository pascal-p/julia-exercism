import Base: ==

"""
    SgfTree(properties=Dict{String,Vector{String}}(), children=SgfTree[])

Node in a Smart Game Format (SGF) game tree, storing its uppercase `properties`
mapping (each key to one or more text values) and ordered `children` subtrees.
"""
struct SgfTree
    properties::Dict{String,Vector{String}}
    children::Vector{SgfTree}

    function SgfTree(
        properties::AbstractDict{<:AbstractString,<:AbstractVector{<:AbstractString}} = Dict{
            String,
            Vector{String},
        }(),
        children::AbstractVector{SgfTree} = SgfTree[],
    )
        props = Dict{String,Vector{String}}(
            String(k) => String[String(v) for v ∈ vs] for (k, vs) ∈ properties
        )
        new(props, collect(SgfTree, children))
    end
end

==(a::SgfTree, b::SgfTree) = a.properties == b.properties && a.children == b.children

mutable struct Parser{S<:AbstractString}
    input::S
    pos::Int
    eof::Int

    Parser(input::S) where {S<:AbstractString} =
        new{S}(input, firstindex(input), lastindex(input))
end

at_eof(p::Parser) = p.pos > p.eof
peek_char(p::Parser)::Char = p.input[p.pos]

function advance!(p::Parser)::Char
    at_eof(p) && throw(ArgumentError("unexpected end of input"))
    ch = p.input[p.pos]
    p.pos = nextind(p.input, p.pos)
    ch
end

function expect!(p::Parser, expected::Char)
    ch = advance!(p)
    ch == expected || throw(ArgumentError("expected '$expected', got '$ch'"))
    ch
end

"""
    parse_sgf(input::AbstractString) -> SgfTree

Parse a Smart Game Format (SGF) string into an `SgfTree`.

Follows SGF4 `Text` rules for property values: backslash escapes preserve the
following character, `\\` followed by `\\n` is stripped as a soft line break,
unescaped `\\n` is preserved, and all other whitespace is normalized to `' '`.
Throws `ArgumentError` on malformed syntax, lowercase or duplicate keys, or
trailing input.
"""
function parse_sgf(input::AbstractString)::SgfTree
    isempty(input) && throw(ArgumentError("tree missing"))
    p = Parser(input)
    peek_char(p) == '(' || throw(ArgumentError("tree missing"))
    tree = _parse_tree!(p)
    at_eof(p) || throw(ArgumentError("unexpected trailing characters"))
    tree
end

function _parse_tree!(p::Parser)::SgfTree
    expect!(p, '(')
    at_eof(p) && throw(ArgumentError("unclosed tree"))
    peek_char(p) == ';' || throw(ArgumentError("tree with no nodes"))

    nodes = SgfTree[]
    while !at_eof(p) && peek_char(p) == ';'
        push!(nodes, _parse_node!(p))
    end

    variations = SgfTree[]
    while !at_eof(p) && peek_char(p) == '('
        push!(variations, _parse_tree!(p))
    end

    expect!(p, ')')

    append!(nodes[end].children, variations)
    for ix ∈ (length(nodes)-1):-1:1
        push!(nodes[ix].children, nodes[ix+1])
    end
    nodes[1]
end

function _parse_node!(p::Parser)::SgfTree
    expect!(p, ';')
    props = Dict{String,Vector{String}}()

    while !at_eof(p) && peek_char(p) ∉ (';', '(', ')')
        key = _parse_key!(p)
        haskey(props, key) && throw(ArgumentError("duplicate property key: $key"))
        props[key] = _parse_values!(p)
    end

    SgfTree(props, SgfTree[])
end

function _parse_key!(p::Parser)::String
    buf = IOBuffer()
    while !at_eof(p) && peek_char(p) ∉ ('[', ';', '(', ')')
        ch = advance!(p)
        'A' ≤ ch ≤ 'Z' || throw(ArgumentError("property must be in uppercase, got '$ch'"))
        write(buf, ch)
    end

    key = String(take!(buf))
    isempty(key) && throw(ArgumentError("missing property key"))
    (!at_eof(p) && peek_char(p) == '[') ||
        throw(ArgumentError("properties without delimiter"))
    key
end

function _parse_values!(p::Parser)::Vector{String}
    vals = String[]
    while !at_eof(p) && peek_char(p) == '['
        push!(vals, _parse_value!(p))
    end
    isempty(vals) && throw(ArgumentError("properties without delimiter"))
    vals
end

function _parse_value!(p::Parser)::String
    expect!(p, '[')
    buf = IOBuffer()

    while true
        at_eof(p) && throw(ArgumentError("unclosed property value"))
        ch = advance!(p)
        ch == ']' && break

        if ch == '\\'
            at_eof(p) && throw(ArgumentError("unclosed property value"))
            esc = advance!(p)
            esc == '\n' && continue
            write(buf, isspace(esc) ? ' ' : esc)
        else
            write(buf, ch ≠ '\n' && isspace(ch) ? ' ' : ch)
        end
    end

    String(take!(buf))
end
