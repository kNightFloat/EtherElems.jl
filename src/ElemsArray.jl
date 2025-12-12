#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-12 13:29:07
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: elemarrays
 =#

# * ===== ===== AbstractEtherElemsArray ===== ===== * #

abstract type AbstractEtherElemsArray{
    Tr<:Real,
    Tra<:AbstractArray{Tr},
    Tb<:KernelAbstractions.Backend,
    Id,
} end

@inline function data(
    elems::AbstractEtherElemsArray{<:Real,Tra,<:KernelAbstractions.Backend,Id},
)::Tra where {Tra<:AbstractArray,Id}
    return getfield(elems, :data_)
end

@inline function header(elems::AbstractEtherElemsArray)::EHeader
    return getfield(elems, :header_)
end

# * ===== ===== E2ElemsArray ===== ===== * #

struct E2ElemsArray{Tr<:Real,Tra<:AbstractArray{Tr,2},Tb<:KernelAbstractions.Backend,Id} <:
       AbstractEtherElemsArray{Tr,Tra,Tb,Id}
    data_::Tra
    header_::EHeader
end

@inline function E2ElemsArray(
    data::AbstractArray{T,2},
    header::EHeader;
    id::Integer = 1,
) where {T<:Real}
    backend = KernelAbstractions.get_backend(data)
    @assert size(data, 2) == length(header) "Data size 2nd number must match header length."
    return E2ElemsArray{T,typeof(data),typeof(backend),Int(id)}(data, header)
end

@inline function E2ElemsArray(
    Tr::DataType,
    b::Backend,
    n_elems::Integer,
    header::EHeader;
    id::Integer = 1,
) where {Backend<:KernelAbstractions.Backend}
    @assert Tr <: Real "Element type must be a subtype of Real."
    @assert n_elems > 0 "Number of elements must be positive."
    KernelAbstractions.device!(b, id)
    data = KernelAbstractions.zeros(b, Tr, n_elems, length(header))
    return E2ElemsArray{Tr,typeof(data),typeof(b),Int(id)}(data, header)
end
