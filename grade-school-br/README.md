# Grade School

Given students' names along with the grade that they are in, create a roster
for the school.

In the end, you should be able to:

- Add a student's name to the roster for a grade
  - "Add Jim to grade 2."
  - "OK."
- Get a list of all students enrolled in a grade
  - "Which students are in grade 2?"
  - "We've only got Jim just now."
- Get a sorted list of all students in all grades.  Grades should sort
  as 1, 2, 3, etc., and students within a grade should be sorted
  alphabetically by name.
  - "Who all is enrolled in school right now?"
  - "Grade 1: Anna, Barb, and Charlie. Grade 2: Alex, Peter, and Zoe.
    Grade 3…"

Note that all our students only have one name.  (It's a small town, what
do you want?)

## For bonus points

Did you get the tests passing and the code clean? If you want to, these
are some additional things you could try:

- If you're working in a language with mutable data structures and your
  implementation allows outside code to mutate the school's internal DB
  directly, see if you can prevent this. Feel free to introduce additional
  tests.

Then please share your thoughts in a comment on the submission. Did this
experiment make the code better? Worse? Did you learn anything from it?


## Making the test suite pass

Execute the tests with:

```bash
$ julia runtests.jl
```

## Source

A pairing session with Phil Battos at gSchool [http://gschool.it](http://gschool.it)

## Lessons learned

- **Value equality (`≠`) instead of identity (`!==`) on `String`:** `_update_roster!` previously filtered with `n !== name`, which compares object identity rather than string contents. Moving or re-adding a student with a separately allocated equal `String` (e.g., `join(["Ai", "mee"])`) left duplicate or stale entries in the old grade. Switching to `n ≠ name` fixes both cases.
- **Delete empty grade buckets on move:** Moving the last student out of a grade previously left `grade => String[]` in `gr.roster`, so `student_roster` still reported the empty grade. Dropping empty entries with `delete!(gr.roster, gradeₒ)` keeps the roster clean.
- **Concrete `Student[]` and no stray debug output:** Fixed `GradeSchool()` from `Vector{Student}[]` (a `Vector{Vector{Student}}` that only worked via implicit empty-array conversion) to `Student[]`, and removed the leftover `println` from `student_roster`.
- **Simple guard function over AST macro:** Replaced the brittle `@check_grade` / `extract_grade_arg` macro machinery with a one-line `_validate_grade(grade::Integer)` helper shared by `Student`, `students_in_grade`, and `add_student!`.
- **Defensive copies & idiomatic Julia:** Replaced `foldl` + `collect` + `[v...]` in `student_roster` with a `DIV(k => copy(v) for (k, v) ∈ gr.roster)` comprehension, returned concrete `String[]` / `copy(...)` in `students_in_grade`, widened `add_student!` to accept `name::AbstractString`, used `get!` + `sort!` in `_update_roster!`, and added 4-space indented docstrings. Also expanded `runtests.jl` to check dict-level mutation isolation, distinct equal strings, empty-grade removal, and zero/negative grade errors.

## Submitting Incomplete Solutions

It's possible to submit an incomplete solution so you can see how others have
completed the exercise.
