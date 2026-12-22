const NCOLORS = 3
const UNIT = "ohm"

const COLOR_MAP = Dict{String,Int}(
    "black" => 0,
    "brown" => 1,
    "red" => 2,
    "orange" => 3,
    "yellow" => 4,
    "green" => 5,
    "blue" => 6,
    "violet" => 7,
    "grey" => 8,
    "white" => 9,
)

# Ordered largest-to-smallest so the first exact divisor gives the largest SI prefix.
const METRIC_PREFIXES = ((1_000_000_000, "giga"), (1_000_000, "mega"), (1_000, "kilo"))

color_value(color::AbstractString) = begin
    value = get(COLOR_MAP, lowercase(color), -1)
    value ≥ 0 || throw(ArgumentError("unknown resistor color: \"$color\""))
    value
end

"""
    label(colors::AbstractVector{<:AbstractString}) -> String

Return the resistance label for a resistor's first three color bands.

The first two bands form a two-digit significand and the third band specifies the
power-of-10 multiplier (number of trailing zeros). Extra bands beyond the third are
ignored. Throws `ArgumentError` if fewer than three colors are supplied or if any
band name is unrecognized. Color matching is case-insensitive.

Exact multiples of `1_000`, `1_000_000`, and `1_000_000_000` ohms are formatted with
`"kilo"`, `"mega"`, and `"giga"` prefixes respectively.
"""
function label(colors::AbstractVector{<:AbstractString})
    length(colors) ≥ NCOLORS ||
        throw(ArgumentError("expected at least $NCOLORS colors, got $(length(colors))"))

    c₁, c₂, c₃ = colors
    value = (color_value(c₁) * 10 + color_value(c₂)) * 10^color_value(c₃)
    prefix = ""

    if value > 0
        for (scale, name) ∈ METRIC_PREFIXES
            if value % scale == 0
                value ÷= scale
                prefix = name
                break
            end
        end
    end

    unit = value == 1 ? UNIT : "$(UNIT)s"
    "$value $prefix$unit"
end
