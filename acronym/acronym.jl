abstract type Style end
struct Eager <: Style end
struct Lazy <: Style end

const WORD_RE = r"\p{L}+(?:'\p{L}+)*"

"""
    acronym(phrase::AbstractString; style::Style = Lazy()) -> String
    acronym(phrase::AbstractString, style::Style) -> String

Convert `phrase` into its uppercase acronym by taking the first Unicode letter of
each word (keeping internal apostrophes such as `"Halley's"` within a single word
and ignoring surrounding or standalone punctuation).

`style` selects the evaluation strategy via singleton dispatch:
- `Lazy()` (default): lazy generator over `eachmatch(WORD_RE, phrase)` piped to `join`.
- `Eager()`: broadcasted `.|>` over `eachmatch(WORD_RE, phrase)` piped to `join`.
"""
acronym(phrase::AbstractString; style::Style = Lazy()) = acronym(phrase, style)

acronym(phrase::AbstractString, ::Lazy) =
    (uppercase(first(m.match)) for m ∈ eachmatch(WORD_RE, phrase)) |> join

acronym(phrase::AbstractString, ::Eager) =
    (eachmatch(WORD_RE, phrase) .|> (m -> uppercase(first(m.match)))) |> join

function acronym_only_ascii(phrase::AbstractString)
    isempty(phrase) && (return "")

    split(phrase, r"[\s,\.:;\-_\"]") |>
    ws ->
        filter((w) -> w != "", ws) |>
        ws ->
            map((w) -> (w = uppercase(w); 'A' ≤ w[1] ≤ 'Z' ? w[1] : w[2]), ws) |>
            l -> join(l)
end
