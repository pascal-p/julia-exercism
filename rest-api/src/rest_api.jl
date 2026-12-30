import JSON
import Base: show

using .Model

##
## Response
##

struct Response
    status::Int
    body::String

    Response(dt::Dict{Symbol,Vector{Model.User}}; code::Int = 200) =
        new(code, JSON.json(dt))

    Response(dt::Model.User; code::Int = 200) = new(code, JSON.json(dt))

    Response(error::Dict; code::Int = 404) = new(code, JSON.json(error))
end

struct Path{x} end
Path(x) = Path{Symbol(x)}()

function show(io::IO, resp::Response)
    show(io, (; status = resp.status, body = resp.body))
end

##
## API
##

struct RestAPI
    db::Ref{Model.Users}

    RestAPI(; db::Ref{Model.Users} = Model.YA_users) = new(db)

    RestAPI(hdb::Dict{String,Vector{Model.User}}) =
        new(Ref(Model.Users(copy(get(hdb, "users", Model.User[])))))

    RestAPI(hdb::Dict{Symbol,Vector{Model.User}}) =
        new(Ref(Model.Users(copy(get(hdb, :users, Model.User[])))))
end

db(api::RestAPI) = Model.coll(api.db[])

##
## fetch methods (User model)
##

fetch_all(api::RestAPI) = api.db[]

fetch_many(api::RestAPI; exclude::Vector{Model.User} = Model.User[]) =
    filter(u -> u ∉ exclude, db(api))

function fetch_one(api::RestAPI; by_name::String = "foo")::Union{Model.User,Nothing}
    ix = findfirst(u -> Model.name(u) == by_name, db(api))
    isnothing(ix) ? nothing : db(api)[ix]
end

find_by(api::RestAPI; by_name::String = "foo")::Union{Model.User,Nothing} =
    fetch_one(api; by_name)

##
## Public API
##

function get(api::RestAPI, ::Path{Symbol("/users")}; payload::String = "")::Response
    isempty(payload) && return Response(fetch_all(api).coll)

    hsh = JSON.parse(payload; dicttype = Dict{Symbol,Any})
    if haskey(hsh, :users)
        wanted = Set{String}(String.(hsh[:users]))
        selected = sort(filter(u -> Model.name(u) ∈ wanted, db(api)); by = Model.name)
        return Response(Dict{Symbol,Vector{Model.User}}(:users => selected))
    elseif haskey(hsh, :user)
        uname = String(hsh[:user])
        @assert !isempty(uname)
        user = fetch_one(api; by_name = uname)
        isnothing(user) && return Response(Dict(:error => "User not found"); code = 404)
        return Response(user)
    end

    throw(AssertionError("Invalid /users payload: expected :user or :users"))
end

get(::RestAPI, ::Path; payload::String = "") =
    Response(Dict(:error => "Not Found"); code = 404)

function post(api::RestAPI, ::Path{Symbol("/add")}, payload::String)::Response
    @assert !isempty(payload)
    hsh = convert_user_payload(payload) |> validate_user
    uname = hsh[:user]

    if !isnothing(find_by(api; by_name = uname))
        return Response(Dict(:error => "User already exists"); code = 409)
    end

    user = Model.create_user(api.db[], uname)
    Response(user; code = 201)
end

function post(api::RestAPI, ::Path{Symbol("/iou")}, payload::String)::Response
    @assert !isempty(payload)
    hsh = convert_iou_payload(payload) |> validate_iou
    users = Vector{Model.User}(undef, 2)
    for (ix, key) ∈ enumerate((:lender, :borrower))
        u = find_by(api; by_name = String(hsh[key]))
        @assert u !== nothing
        users[ix] = u
    end

    Model.update!(; borrower = users[2], lender = users[1], amt = Model.Money(hsh[:amount]))
    husers =
        Dict{Symbol,Vector{Model.User}}(:users => sort(users; by = Model.name, rev = false))
    Response(husers; code = 201)
end

post(::RestAPI, ::Path, ::String) = Response(Dict(:error => "Not Found"); code = 404)

##
## Internals
##

convert_user_payload(json_payload::String)::Dict{Symbol,String} =
    JSON.parse(json_payload; dicttype = Dict{Symbol,String})

convert_iou_payload(json_payload::String)::Dict{Symbol,Any} =
    JSON.parse(json_payload; dicttype = Dict{Symbol,Any})

function validate_user(hsh::Dict{Symbol,String})::Dict{Symbol,String}
    @assert haskey(hsh, :user) && !isempty(hsh[:user])
    hsh
end

function validate_iou(hsh::Dict{Symbol,Any})::Dict{Symbol,Any}
    for key ∈ (:lender, :borrower)
        @assert haskey(hsh, key) && !isempty(hsh[key])
    end
    @assert hsh[:lender] ≠ hsh[:borrower]
    @assert haskey(hsh, :amount) && hsh[:amount] > zero(Model.Money)
    hsh
end
