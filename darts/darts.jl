"""
    score(x::Real, y::Real) -> Int

Return the points earned for a dart landing at Cartesian coordinates `(x, y)`
on concentric rings centered at `(0, 0)`:

- `10` if distance `≤ 1` (inner circle)
- `5` if distance `≤ 5` (middle circle)
- `1` if distance `≤ 10` (outer circle)
- `0` otherwise (outside the target, or `NaN` / `Inf`)

Uses `hypot(x, y)` to avoid overflow and underflow on extreme `Int` or `Float64` inputs.
Rejects `Bool` arguments with `ArgumentError` and non-`Real` arguments with `DomainError`.
"""
function score(x::Real, y::Real)
    dist = hypot(x, y)
    dist ≤ 1 && return 10
    dist ≤ 5 && return 5
    dist ≤ 10 && return 1
    0
end

score(x::Bool, y::Real) = throw(ArgumentError("expected real coordinates, not Bool"))
score(x::Real, y::Bool) = throw(ArgumentError("expected real coordinates, not Bool"))
score(x::Bool, y::Bool) = throw(ArgumentError("expected real coordinates, not Bool"))
score(x::Any, y::Any) = throw(DomainError((x, y), "expected 2 real numbers"))
