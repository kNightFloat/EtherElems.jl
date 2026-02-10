#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-12 11:56:42
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: main file
 =#

module EtherElems

export ndevice, datai, dataf
export nhost2device!, ndevice2host!
export E2Elems, E2ElemsCPU
export @elems

using KernelAbstractions
using EtherDevices

# * ===== ===== AbstractEtherElems ===== ===== * #

abstract type AbstractEtherElems{
    Ti<:Integer,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray{Ti,2},
    Tfa<:AbstractArray{<:AbstractFloat,2},
} end

@inline function Base.length(e::AbstractEtherElems)
    return @inbounds Int(getfield(e, :n_host_)[1])
end

@inline function Base.size(e::AbstractEtherElems)
    return (length(e),)
end

@inline function ndevice(e::AbstractEtherElems)
    return getfield(e, :n_device_)
end

@inline function datai(
    e::AbstractEtherElems{Ti,Tia1,Tia,Tfa},
)::Tia where {
    Ti<:Integer,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray{Ti,2},
    Tfa<:AbstractArray,
}
    return getfield(e, :data_i_)
end

@inline function dataf(
    e::AbstractEtherElems{Ti,Tia1,Tia,Tfa},
)::Tfa where {
    Ti<:Integer,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray{Ti,2},
    Tfa<:AbstractArray,
}
    return getfield(e, :data_f_)
end

@inbounds function EtherDevices.typei(e::AbstractEtherElems)
    return eltype(datai(e))
end

@inbounds function EtherDevices.typef(e::AbstractEtherElems)
    return eltype(dataf(e))
end

@inbounds function EtherDevices.backend(e::AbstractEtherElems)
    return KernelAbstractions.get_backend(datai(e))
end

@inbounds function KernelAbstractions.get_backend(e::AbstractEtherElems)
    return KernelAbstractions.get_backend(datai(e))
end

@inbounds function nhost2device!(e::AbstractEtherElems)
    Base.copyto!(e.n_device_, e.n_host_)
    return nothing
end

@inbounds function ndevice2host!(e::AbstractEtherElems)
    Base.copyto!(e.n_host_, e.n_device_)
    return nothing
end

@inbounds function setlen!(e::AbstractEtherElems, n::Integer)::Nothing
    @inbounds e.n_host_[1] = n
    return nothing
end

# * ===== ===== E2Elems ===== ===== * #

struct E2Elems{
    Ti<:Integer,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray{Ti,2},
    Tfa<:AbstractArray{<:AbstractFloat,2},
} <: AbstractEtherElems{Ti,Tia1,Tia,Tfa}
    n_host_::Vector{Ti}   # host elems number, n_host_[1]: number of elems
    n_device_::Tia1       # device elems number, used in kernels
    data_i_::Tia      # integer data array
    data_f_::Tfa      # float data array
end

const E2ElemsCPU{Ti,Tf} = E2Elems{Ti,Vector{Ti},Matrix{Ti},Matrix{Tf}}

@inline function E2Elems(
    Ti::Type{<:Integer},
    Tf::Type{<:AbstractFloat},
    backend::KernelAbstractions.Backend,
    n::Integer,
    nmax::Integer,
    ni::Integer,
    nf::Integer,
)
    @assert nmax >= n >= 0 "max number of elements >= number of elements >= 0 must hold."
    n_host = Ti[n]
    n_device = KernelAbstractions.zeros(backend, Ti, 1)
    Base.copyto!(n_device, n_host)
    data_i = KernelAbstractions.zeros(backend, Ti, nmax, ni)
    data_f = KernelAbstractions.zeros(backend, Tf, nmax, nf)
    return E2Elems{Ti,typeof(n_device),typeof(data_i),typeof(data_f)}(
        n_host,
        n_device,
        data_i,
        data_f,
    )
end

@inline function E2Elems(
    device::EDevice,
    n::Integer,
    ns::Tuple{<:Integer,<:Integer};
    expand::Function = x -> x,
)
    Ti = EtherDevices.typei(device)
    Tf = EtherDevices.typef(device)
    backend = EtherDevices.backend(device)
    nmax = expand(n) |> round |> Int
    ni, nf = ns
    switch!(device)
    return E2Elems(Ti, Tf, backend, n, nmax, ni, nf)
end

@inline function Base.copyto!(dest::E2Elems, src::E2Elems)
    @inbounds dest.n_host_[1] = src.n_host_[1]
    Base.copyto!(dest.n_device_, src.n_device_)
    Base.copyto!(dest.data_i_, src.data_i_)
    Base.copyto!(dest.data_f_, src.data_f_)
    return nothing
end

@inline function Base.show(io::IO, e::E2Elems)
    str::String = "E2Elems{$(EtherDevices.typei(e)),$(EtherDevices.typef(e)),$(typeof(EtherDevices.backend(e)))}("
    str *= "n=$(length(e)), nmax=$(size(datai(e), 1)), ($(size(datai(e), 2)), $(size(dataf(e), 2))))"
    print(io, str)
end

# * ========== macros ========== * #

macro elems(i = "")
    a = Symbol("nElems", i)
    b = Symbol("iElems", i)
    c = Symbol("fElems", i)
    return esc(:(($(a), $(b), $(c))...))
end

# * ========= EtherDevices.Data ========== * #

@inline function EtherDevices.Data(e::AbstractEtherElems)
    return (ndevice(e), datai(e), dataf(e))
end

end # module EtherElems
