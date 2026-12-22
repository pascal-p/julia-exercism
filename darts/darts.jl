function score(x::Real, y::Real)
    dist = hypot(x, y)
    if dist <= 1
        10
    elseif dist <= 5
        5
    elseif dist <= 10
        1
    else
        0
    end
end

score(x::Bool, y::Real) = throw(ArgumentError("expected real coordinates, not Bool"))
score(x::Real, y::Bool) = throw(ArgumentError("expected real coordinates, not Bool"))
score(x::Bool, y::Bool) = throw(ArgumentError("expected real coordinates, not Bool"))
score(x::Any, y::Any) = throw(DomainError((x, y), "expected 2 real numbers"))

distance(x::Real, y::Real) = hypot(x, y)
