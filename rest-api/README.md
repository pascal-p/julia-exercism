# Rest Api

Implement a RESTful API for tracking IOUs.

Four roommates have a habit of borrowing money from each other frequently, and have trouble remembering who owes whom, and how much.

Your task is to implement a simple [RESTful API](https://en.wikipedia.org/wiki/Representational_state_transfer) that receives [IOU](https://en.wikipedia.org/wiki/IOU)s as POST requests, and can deliver specified summary information via GET requests.

### API Specification

#### User object
```json
{
  "name": "Adam",
  "owes": {
    "Bob": 12.0,
    "Chuck": 4.0,
    "Dan": 9.5
  },
  "owed_by": {
    "Bob": 6.5,
    "Dan": 2.75,
  },
  "balance": "<(total owed by other users) - (total owed to other users)>"
}
```

#### Methods

| Description | HTTP Method | URL | Payload Format | Response w/o Payload | Response w/ Payload |
| --- | --- | --- | --- | --- | --- |
| List of user information | GET | /users | `{"users":["Adam","Bob"]}` | `{"users":<List of all User objects>}` | `{"users":<List of User objects for <users> (sorted by name)}` |
| Create user | POST | /add | `{"user":<name of new user (unique)>}` | N/A | `<User object for new user>` |
| Create IOU | POST | /iou | `{"lender":<name of lender>,"borrower":<name of borrower>,"amount":5.25}` | N/A | `{"users":<updated User objects for <lender> and <borrower> (sorted by name)>}` |

### Other Resources:
- https://restfulapi.net/
- Example RESTful APIs
  - [GitHub](https://developer.github.com/v3/)
  - [Reddit](https://www.reddit.com/dev/api/)

## Lessons learned

- **Floating-point cancellation requires explicit `atol`:** In Julia, `isapprox(x, 0.0)` defaults to `atol = 0`, so `1e-17 ≈ 0.0` evaluates to `false`. Checking `isapprox(val, 0.0; atol = ZERO_TOL)` before `< 0.0` in `_post_update!` (and snapping near-zero balances in `calc_balance`) prevents ghost debts like `2.77e-17` after `0.3 - 0.1 - 0.2`.
- **Instance isolation instead of global mutable state:** Constructing `RestAPI(hdb)` previously mutated the global `Model.YA_users` ref (and `RestAPI(Dict{String,...})` threw a `MethodError` in `add_to_users!`), while `POST /add` ignored its `api` argument. Giving each `RestAPI(hdb)` its own `Ref(Model.Users(...))` and threading `api.db[]` into `Model.create_user` isolates instances cleanly.
- **Full `/users` query support & HTTP error codes:** Extended `GET /users` to support both single-user (`{"user": "..."}`) and sorted multi-user (`{"users": [...]}`) payloads, return `404` for unknown users and unknown `GET` routes, and return `409` on duplicate user creation in `POST /add`.
- **Fixed broken model helpers & removed brittle macro:** Repaired `Model.User(::AbstractDict)` (previously accessed `.name` on a `Dict` and hardcoded zero balance), `Model.create_iou`, and `Model.stringify`, and replaced the fragile `@with_payload_ckeck` AST-indexing macro with direct `!isempty(payload)` guards.
- **Idiomatic Julia & docstrings:** Widened string parameters to `AbstractString`, used `sum(...; init = zero(Money))`, `findfirst`, short-circuit guards, `∈`/`≠`/`≥`, implicit final returns, and 4-space indented docstring signatures across `Model.jl` and `rest_api.jl`.

## Exception messages

Sometimes it is necessary to raise an exception. When you do this, you should include a meaningful error message to
indicate what the source of the error is. This makes your code more readable and helps significantly with debugging. Not
every exercise will require you to raise an exception, but for those that do, the tests will only pass if you include
a message.

To raise a message with an exception, just write it as an argument to the exception type. For example, instead of
`raise Exception`, you should write:

```python
raise Exception("Meaningful message indicating the source of the error")
```

## Running the tests

To run the tests, run `pytest rest_api_test.py`

Alternatively, you can tell Python to run the pytest module:
`python -m pytest rest_api_test.py`

### Common `pytest` options

- `-v` : enable verbose output
- `-x` : stop running tests on first failure
- `--ff` : run failures from previous test before running other test cases

For other options, see `python -m pytest -h`

## Submitting Exercises

Note that, when trying to submit an exercise, make sure the solution is in the `$EXERCISM_WORKSPACE/python/rest-api` directory.

You can find your Exercism workspace by running `exercism debug` and looking for the line that starts with `Workspace`.

For more detailed information about running tests, code style and linting,
please see [Running the Tests](http://exercism.io/tracks/python/tests).

## Submitting Incomplete Solutions

It's possible to submit an incomplete solution so you can see how others have completed the exercise.
