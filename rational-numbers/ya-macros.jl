function grab__args(sig::Expr)
    while sig.head === :where || sig.head === :(::)
        sig = sig.args[1]
    end
    sig.head === :call || throw(ArgumentError("Expected a function signature, got: $sig"))
    arg_name(a) = a isa Expr && a.head === :(::) ? a.args[1] : a
    return (arg_name(sig.args[2]), arg_name(sig.args[3]))
end

macro check_undefined_form(fn::Expr)
    local r, x = grab__args(fn.args[1])
    fn.args[2] = quote
        Base.iszero($r) && Base.iszero($x) && throw(Base.ArgumentError("Undefined form 0^0"))
        $(fn.args[2])
    end
    return esc(fn)
end
