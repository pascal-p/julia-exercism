#!/usr/bin/env julia
#=
Usage (from exercism-julia root):
  julia --project=. tools/check.jl <exercise> [options]

Options:
  -h, --help            Show this help message and exit
  --fmt                 Format `.jl` files in-place via `JuliaFormatter`
  --jet                 Run static analysis via `JET.report_file`
  --no-test             Skip running tests
  --target <file>       Solution file to analyze/test (e.g. `rational-numbers_v1.jl`)
  --otests <file>       Alternate test file to run (e.g. `oruntests.jl`)
=#

using JuliaFormatter

const USAGE = """
Usage (from exercism-julia root):
  julia --project=. tools/check.jl <exercise> [options]

Options:
  -h, --help            Show this help message and exit
  --fmt                 Format `.jl` files in-place via `JuliaFormatter`
  --jet                 Run static analysis via `JET.report_file`
  --no-test             Skip running tests
  --target <file>       Solution file to analyze/test (default: `<exercise>.jl`)
  --otests <file>       Alternate test file to run (default: `runtests.jl`)

Examples:
  julia --project=. tools/check.jl rational-numbers --jet
  julia --project=. tools/check.jl rational-numbers --target rational-numbers_v1.jl --otests oruntests.jl
"""

function parse_args(args::Vector{String})
    fmt = false
    jet = false
    test = true
    target = nothing
    otests = nothing
    pos = String[]

    i = 1
    while i <= length(args)
        a = args[i]
        if a == "-h" || a == "--help"
            print(USAGE)
            exit(0)
        elseif a == "--fmt"
            fmt = true
        elseif a == "--jet"
            jet = true
        elseif a == "--no-test"
            test = false
        elseif a == "--target"
            i < length(args) || error("Missing value for --target")
            i += 1
            target = args[i]
        elseif startswith(a, "--target=")
            target = split(a, "=", limit = 2)[2]
        elseif a == "--otests"
            i < length(args) || error("Missing value for --otests")
            i += 1
            otests = args[i]
        elseif startswith(a, "--otests=")
            otests = split(a, "=", limit = 2)[2]
        elseif startswith(a, "-")
            error("Unknown option: $a\n\n$USAGE")
        else
            push!(pos, a)
        end
        i += 1
    end

    isempty(pos) && error("Missing <exercise> argument.\n\n$USAGE")
    return (
        exercise = pos[1],
        fmt = fmt,
        jet = jet,
        test = test,
        target = target,
        otests = otests,
    )
end

function default_main_file(ex_dir::String, exercise::String)
    cand = joinpath(ex_dir, replace(exercise, "-" => "_") * ".jl")
    isfile(cand) && return cand
    return joinpath(ex_dir, exercise * ".jl")
end

function collect_jl_files(ex_dir::String)
    files = String[]
    for (root, dirs, fnames) in walkdir(ex_dir)
        filter!(d -> d != "archive" && !startswith(d, "."), dirs)
        for f in sort(fnames)
            !startswith(f, ".") &&
                !startswith(f, "#") &&
                endswith(f, ".jl") &&
                push!(files, joinpath(root, f))
        end
    end
    return files
end

function check_syntax(files::Vector{String})
    println("==> 1. Syntax check")
    for f in files
        Meta.parseall(read(f, String); filename = f)
        println("  OK: ", relpath(f))
    end
end

function check_format(files::Vector{String}; overwrite::Bool)
    println(
        overwrite ? "==> 2. Formatting in-place (JuliaFormatter)" :
        "==> 2. Format check (JuliaFormatter)",
    )
    all_formatted = true
    for f in files
        ok = format_file(f; overwrite = overwrite, indent = 4)
        if !overwrite && !ok
            println("  NEEDS FORMAT: ", relpath(f))
            all_formatted = false
        else
            println("  OK: ", relpath(f))
        end
    end
    !overwrite && !all_formatted && println("  Tip: re-run with --fmt to format in-place.")
    return all_formatted
end

function resolve_in_dir(ex_dir::String, path::String)
    return isfile(path) ? abspath(path) : joinpath(ex_dir, path)
end

function run_jet_check(ex_dir::String, exercise::String; target::Union{Nothing,String})
    println("==> 3. Static analysis (JET)")
    @eval using JET
    main_file = isnothing(target) ? default_main_file(ex_dir, exercise) :
                resolve_in_dir(ex_dir, target)
    if isfile(main_file)
        @eval JET.report_file($main_file; toplevel_logger = nothing)
        println("  Checked: ", relpath(main_file))
    else
        println("  Skipped (file not found: $main_file)")
    end
end

function run_tests(
    ex_dir::String,
    exercise::String;
    target::Union{Nothing,String},
    otests::Union{Nothing,String},
)
    test_file = isnothing(otests) ? joinpath(ex_dir, "runtests.jl") :
                resolve_in_dir(ex_dir, otests)
    isfile(test_file) || error("Missing test file: $test_file")

    default_main = basename(default_main_file(ex_dir, exercise))
    target_file = isnothing(target) ? nothing : resolve_in_dir(ex_dir, target)
    if !isnothing(target_file)
        isfile(target_file) || error("Missing target file: $target_file")
        println(
            "==> 4. Running tests: ",
            relpath(test_file),
            " (target: ",
            relpath(target_file),
            ")",
        )
    else
        println("==> 4. Running tests: ", relpath(test_file))
    end

    cd(ex_dir) do
        m = Module(:ExerciseTest)
        if isnothing(target_file)
            Base.eval(m, :(include(p::AbstractString) = Base.include($m, p)))
        else
            Base.eval(
                m,
                :(
                    function include(p::AbstractString)
                        actual = basename(p) == $default_main ? $target_file : p
                        return Base.include($m, actual)
                    end
                ),
            )
        end
        Base.include(m, test_file)
    end
end

function main()
    opts = parse_args(ARGS)
    repo_root = dirname(@__DIR__)
    ex_dir = isdir(opts.exercise) ? abspath(opts.exercise) : joinpath(repo_root, opts.exercise)
    isdir(ex_dir) || error("Exercise directory not found: $ex_dir")

    files = collect_jl_files(ex_dir)
    isempty(files) && error("No .jl files found in $ex_dir")

    check_syntax(files)
    fmt_ok = check_format(files; overwrite = opts.fmt)
    opts.jet && run_jet_check(ex_dir, basename(ex_dir); target = opts.target)
    opts.test && run_tests(ex_dir, basename(ex_dir); target = opts.target, otests = opts.otests)

    if !opts.fmt && !fmt_ok
        exit(1)
    end
end

main()
