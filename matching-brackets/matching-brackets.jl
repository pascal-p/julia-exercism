"""
    matching_brackets(expr::AbstractString) -> Bool

Return `true` if all brackets `[]`, braces `{}`, and parentheses `()` in
`expr` are properly matched and nested; all other characters are ignored.
"""
function matching_brackets(expr::AbstractString)
    stack = Char[]
    for ch ∈ expr
        if ch == '('
            push!(stack, ')')
        elseif ch == '['
            push!(stack, ']')
        elseif ch == '{'
            push!(stack, '}')
        elseif ch == ')' || ch == ']' || ch == '}'
            (isempty(stack) || pop!(stack) ≠ ch) && return false
        end
    end
    isempty(stack)
end
