### A Pluto.jl notebook ###
# v0.20.4

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound values a default value.
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ 44444444-4444-4444-8444-444444444401
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 44444444-4444-4444-8444-444444444402
md"""
# Bob

Bob is a lackadaisical teenager. Try talking to him below to see how he responds to silence, questions, yelling, yelled questions, and everything else.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`bob.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("bob.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind stimulus PlutoUI.TextField(default = "How are you?")

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    s = strip(stimulus)
    is_silence = isempty(s)
    is_q = endswith(s, '?')
    is_y = any(isuppercase, s) && !any(islowercase, s)
    md"""
    - **Stimulus:** `$(repr(stimulus))`
    - **Classification:** silence=`$(is_silence)`, question=`$(is_q)`, yelling=`$(is_y)`
    - **Bob says:** **$(bob(stimulus))**
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core responses" begin
        @test bob("How are you?") == "Sure."
        @test bob("WATCH OUT!") == "Whoa, chill out!"
        @test bob("WHAT THE HELL WERE YOU THINKING?") == "Calm down, I know what I'm doing!"
        @test bob("   \t\n\u00a0") == "Fine. Be that way!"
        @test bob("Tom-ay-to, tom-aaaah-to.") == "Whatever."
    end

    @testset "Unicode & edge cases" begin
        @test bob("ÄÖÜ!") == "Whoa, chill out!"
        @test bob("ÄÖÜ?") == "Calm down, I know what I'm doing!"
        @test bob("¿Qué?") == "Sure."
        @test bob("你好") == "Whatever."
        @test bob("你好?") == "Sure."
        @test bob("?") == "Sure."
        @test bob("1, 2, 3") == "Whatever."
        @test bob(SubString("HEY? ", 1, 5)) == "Calm down, I know what I'm doing!"
    end
end

# ╔═╡ Cell order:
# ╠═44444444-4444-4444-8444-444444444401
# ╟─44444444-4444-4444-8444-444444444402
# ╟─44444444-4444-4444-8444-444444444403
# ╠═44444444-4444-4444-8444-444444444404
# ╟─44444444-4444-4444-8444-444444444405
# ╠═44444444-4444-4444-8444-444444444406
# ╠═44444444-4444-4444-8444-444444444407
# ╟─44444444-4444-4444-8444-444444444408
# ╠═44444444-4444-4444-8444-444444444409
