#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-12 13:29:07
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: elemarrays
 =#

export AbstractEtherElemsArray, E2ElemsArray
export data, header

# * ===== ===== AbstractEtherElemsArray ===== ===== * #

abstract type AbstractEtherElemsArray{
    Tr<:Real,
    Tra<:AbstractArray{Tr},
    Tnt<:NamedTuple,
    Tb<:KernelAbstractions.Backend,
    Id,
} end

# * ===== function ===== * #

@inline function data(
    earr::AbstractEtherElemsArray{<:Real,Tra,<:NamedTuple,<:KernelAbstractions.Backend,Id},
)::Tra where {Tra<:AbstractArray,Id}
    return getfield(earr, :data_)
end

@inline function header(
    earr::AbstractEtherElemsArray{
        <:Real,
        <:AbstractArray,
        Tnt,
        <:KernelAbstractions.Backend,
        Id,
    },
)::EHeader{Tnt} where {Tnt<:NamedTuple,Id}
    return getfield(earr, :header_)
end

# * ===== EtherHeaders.function ===== * #
#= NOTE:
    - capacity
    - index
=#

@inline function EtherHeaders.capacity(
    earr::AbstractEtherElemsArray{
        <:Real,
        <:AbstractArray,
        Tnt,
        <:KernelAbstractions.Backend,
        Id,
    },
)::Tnt where {Tnt<:NamedTuple,Id}
    return capacity(getfield(earr, :header))
end

@inline function EtherHeaders.index(
    earr::AbstractEtherElemsArray{
        <:Real,
        <:AbstractArray,
        Tnt,
        <:KernelAbstractions.Backend,
        Id,
    },
)::Tnt where {Tnt<:NamedTuple,Id}
    return index(getfield(earr, :header_))
end

@inline function EtherHeaders.capacity(earr::AbstractEtherElemsArray, key::Symbol)
    return getfield(EtherHeaders.capacity(earr), key)
end

@inline function EtherHeaders.index(earr::AbstractEtherElemsArray, key::Symbol)
    return getfield(EtherHeaders.index(earr), key)
end

# * ===== EtherDevices.function ===== * #
#= NOTE:
    - int: only for int data type
    - float: only for float data type
    - backend
    - id
    - switch!
    - KernelAbstractions.synchronize
    - KernelAbstractions.get_backend
=#

@inline function EtherDevices.int(
    ::AbstractEtherElemsArray{
        Ti,
        <:AbstractArray,
        <:NamedTuple,
        <:KernelAbstractions.Backend,
        Id,
    },
) where {Ti<:Integer,Id}
    return Ti
end

@inline function EtherDevices.float(
    ::AbstractEtherElemsArray{
        Tf,
        <:AbstractArray,
        <:NamedTuple,
        <:KernelAbstractions.Backend,
        Id,
    },
) where {Tf<:AbstractFloat,Id}
    return Tf
end

@inline function EtherDevices.backend(
    ::AbstractEtherElemsArray{<:Real,<:AbstractArray,<:NamedTuple,Tb,Id},
) where {Tb<:KernelAbstractions.Backend,Id}
    return Tb()
end

@inline function EtherDevices.id(
    ::AbstractEtherElemsArray{
        <:Real,
        <:AbstractArray,
        <:NamedTuple,
        <:KernelAbstractions.Backend,
        Id,
    },
)::Int where {Id}
    return Id
end

@inline function KernelAbstractions.synchronize(earr::AbstractEtherElemsArray)
    KernelAbstractions.synchronize(backend(earr))
end

@inline function EtherDevices.switch!(earr::AbstractEtherElemsArray)
    KernelAbstractions.device!(backend(earr), id(earr))
end

@inline function KernelAbstractions.get_backend(earr::AbstractEtherElemsArray)
    return backend(earr)
end

# * ===== EtherHeaders.function ===== * #

@inline function EtherHeaders.capacity(earr::AbstractEtherElemsArray)
    return capacity(header(earr))
end

@inline function EtherHeaders.index(earr::AbstractEtherElemsArray)
    return index(header(earr))
end

# * ===== Base.function ===== * #

@inline function Base.show(io::IO, earr::AbstractEtherElemsArray)
    str::String = "$(String(nameof(typeof(earr)))){"
    str *= "$(eltype(data(earr))), "
    str *= "$(size(data(earr))), "
    str *= "$(typeof(EtherDevices.backend(earr))), "
    str *= "$(EtherDevices.id(earr))}"
    str *= "$(keys(EtherHeaders.index(earr)))"
    print(io, str)
end

# * ===== ===== E2ElemsArray ===== ===== * #

struct E2ElemsArray{
    Tr<:Real,
    Tra<:AbstractArray{Tr,2},
    Tnt<:NamedTuple,
    Tb<:KernelAbstractions.Backend,
    Id,
} <: AbstractEtherElemsArray{Tr,Tra,Tnt,Tb,Id}
    data_::Tra
    header_::EHeader{Tnt}
end

@inline function E2ElemsArray(
    data::AbstractArray{T,2},
    header::EHeader{Tnt};
    id::Integer = 1,
) where {T<:Real,Tnt<:NamedTuple}
    backend = KernelAbstractions.get_backend(data)
    @assert size(data, 2) == length(header) "Data size 2nd number must match header length."
    return E2ElemsArray{T,typeof(data),Tnt,typeof(backend),Int(id)}(data, header)
end

@inline function E2ElemsArray(
    Tr::DataType,
    b::Backend,
    n_elems::Integer,
    header::EHeader{Tnt};
    id::Integer = 1,
) where {Tnt<:NamedTuple,Backend<:KernelAbstractions.Backend}
    @assert Tr <: Real "Element type must be a subtype of Real."
    @assert n_elems > 0 "Number of elements must be positive."
    KernelAbstractions.device!(b, id)
    data = KernelAbstractions.zeros(b, Tr, n_elems, length(header))
    return E2ElemsArray{Tr,typeof(data),Tnt,typeof(b),Int(id)}(data, header)
end
