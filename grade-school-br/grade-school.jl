const VS = Vector{String}
const DIV = Dict{Integer,VS}

_validate_grade(grade::Integer) =
    grade > 0 || throw(ArgumentError("Expecting grade to be > 0, got $grade"))

mutable struct Student
    name::String
    grade::Integer

    function Student(name::String, grade::Integer)
        _validate_grade(grade)
        new(name, grade)
    end
end

"""
    GradeSchool()

Create an empty school roster mapping positive integer grades to sorted student names.
"""
struct GradeSchool
    students::Vector{Student}
    roster::DIV
end

GradeSchool() = GradeSchool(Student[], DIV())

"""
    student_roster(gr::GradeSchool)

Return a defensive copy of the roster dictionary mapping each non-empty grade to its sorted student names.
"""
student_roster(gr::GradeSchool) = DIV(k => copy(v) for (k, v) ∈ gr.roster)

"""
    students_in_grade(gr::GradeSchool, grade::Integer)

Return a freshly copied sorted `Vector{String}` of students enrolled in `grade`, or `String[]` if empty.
Throws `ArgumentError` if `grade ≤ 0`.
"""
function students_in_grade(gr::GradeSchool, grade::Integer)
    _validate_grade(grade)
    haskey(gr.roster, grade) ? copy(gr.roster[grade]) : String[]
end

"""
    add_student!(gr::GradeSchool, name::AbstractString, grade::Integer)

Enroll `name` in `grade`, moving them from their previous grade if already present.
Throws `ArgumentError` if `grade ≤ 0`.
"""
function add_student!(gr::GradeSchool, name::AbstractString, grade::Integer)
    _validate_grade(grade)
    student_name = String(name)
    ix = findfirst(stu -> stu.name == student_name, gr.students)
    if isnothing(ix)
        push!(gr.students, Student(student_name, grade))
        _update_roster!(gr, student_name, grade, length(gr.students))
    else
        _update_roster!(gr, student_name, grade, ix)
        gr.students[ix].grade = grade
    end
    nothing
end

##
## internal
##

function _update_roster!(gr::GradeSchool, name::String, grade::Integer, ix::Integer)
    ## remove student name from original grade; drop the grade key if it becomes empty
    gradeₒ = gr.students[ix].grade
    if haskey(gr.roster, gradeₒ)
        nv = filter(n -> n ≠ name, gr.roster[gradeₒ])
        if isempty(nv)
            delete!(gr.roster, gradeₒ)
        else
            gr.roster[gradeₒ] = nv
        end
    end

    ## (re)add student at grade in roster
    v = get!(gr.roster, grade, String[])
    push!(v, name)
    sort!(v)
    nothing
end
