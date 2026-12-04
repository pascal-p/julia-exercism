const EARTH_YEAR_SEC = 365.25 * 86_400

const ORBITAL_PERIODS = (
    earth = 1.0,
    mercury = 0.2408467,
    venus = 0.61519726,
    mars = 1.8808158,
    jupiter = 11.862615,
    saturn = 29.447498,
    uranus = 84.016846,
    neptune = 164.79132,
)

for (planet, ratio) in pairs(ORBITAL_PERIODS)
    fname = Symbol("space_age_on_", planet)
    planet_year_sec = ratio * EARTH_YEAR_SEC

    doc = """
        $(fname)(sec::Real)

    Return the age in $(planet) years corresponding to `sec` Earth seconds,
    rounded to 2 decimal places.
    """

    @eval begin
        @doc $doc function $(fname)(sec::Real)
            sec isa Bool && throw(ArgumentError("seconds cannot be a Bool"))
            sec < 0 && throw(DomainError(sec, "seconds must be non-negative"))
            round(sec / $planet_year_sec; digits = 2)
        end
    end
end
