"""
    accumulate(ary, op)

Apply `op` to each element of `ary` and return a new collection of results.
Binary operators are applied as `op(x, x)`; unary callables are applied as `op(x)`.
"""
function accumulate(ary, op)
    fn = x -> applicable(op, x, x) ? op(x, x) : op(x)
    fn.(ary)
end
