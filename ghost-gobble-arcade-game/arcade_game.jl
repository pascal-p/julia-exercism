"""
    eat_ghost(power_pellet_active::Bool, touching_ghost::Bool) -> Bool

Return `true` only if Pac-Man has a power pellet active and is touching a ghost.

# Examples
```julia-repl
julia> eat_ghost(false, true)
false
```
"""
eat_ghost(power_pellet_active::Bool, touching_ghost::Bool) =
    power_pellet_active && touching_ghost

"""
    score(touching_power_pellet::Bool, touching_dot::Bool) -> Bool

Return `true` if Pac-Man is touching a power pellet or a dot.

# Examples
```julia-repl
julia> score(true, true)
true
```
"""
score(touching_power_pellet::Bool, touching_dot::Bool) =
    touching_power_pellet || touching_dot

"""
    lose(power_pellet_active::Bool, touching_ghost::Bool) -> Bool

Return `true` if Pac-Man is touching a ghost without a power pellet active.

# Examples
```julia-repl
julia> lose(false, true)
true
```
"""
lose(power_pellet_active::Bool, touching_ghost::Bool) =
    !power_pellet_active && touching_ghost

"""
    win(has_eaten_all_dots::Bool, power_pellet_active::Bool, touching_ghost::Bool) -> Bool

Return `true` if Pac-Man has eaten all dots and has not lost.

# Examples
```julia-repl
julia> win(false, true, false)
false
```
"""
win(has_eaten_all_dots::Bool, power_pellet_active::Bool, touching_ghost::Bool) =
    has_eaten_all_dots && !lose(power_pellet_active, touching_ghost)
