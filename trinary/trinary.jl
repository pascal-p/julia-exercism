"""
  Avoid using power, use only multiplication (using horner's schema
  for polynoms)
"""
function trinary_to_decimal(str::AbstractString)
    acc = 0
    for ch in str
        if !('0' ≤ ch ≤ '2')
            return 0
        end
        acc = Base.checked_add(Base.checked_mul(acc, 3), ch - '0')
    end
    return acc
end

function trinary_to_decimal(ch::Char)
    return '0' ≤ ch ≤ '2' ? Int(ch - '0') : 0
end
