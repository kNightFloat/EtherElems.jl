#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-12 16:07:12
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: /
 =#

struct E2Elems{
    Ti<:Integer,
    Tf<:AbstractFloat,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray{Ti,2},
    Tfa<:AbstractArray{Tf,2},
    Tb<:KernelAbstractions.Backend,
    Id,
} <: AbstractEtherElems{Ti,Tf,Tia1,Tia,Tfa,Tb,Id}
    hn_::Vector{Ti} # host elems number, hn_[1]: number of elems
    dn_::Tia1       # device elems number, dn_[1]: number of elems
    iarr_::E2ElemsArray{Ti,Tia,Tb,Id}
    farr_::E2ElemsArray{Tf,Tfa,Tb,Id}
end

@inline function E2Elems(
    device::EDevice{Ti,Tf,Tb,Id},
    n::Integer,
    nc::Integer,
    i_nt::NamedTuple, # int header named tuple
    f_nt::NamedTuple, # float header named tuple
) where {Ti<:Integer,Tf<:AbstractFloat,Tb<:KernelAbstractions.Backend,Id}
    switch!(device)
    @assert nc >= n > 0 "capacity >= number of elements > 0 must hold."
    i_header = EHeader(i_nt) # int header
    f_header = EHeader(f_nt) # float header
    i_data = zerosi(device, nc, length(i_header))
    f_data = zerosf(device, nc, length(f_header))
    iarr = E2ElemsArray(i_data, i_header; id = id(device))
    farr = E2ElemsArray(f_data, f_header; id = id(device))
    hn = Int32[n]
    dn = KernelAbstractions.zeros(backend(device), Int32, 1)
    Base.copyto!(dn, hn)
    return E2Elems{Ti,Tf,typeof(dn),typeof(i_data),typeof(f_data),Tb,Id}(hn, dn, iarr, farr)
end

@inline function E2Elems(
    device::EDevice,
    n::Integer,
    i_nt::NamedTuple,
    f_nt::NamedTuple;
    expand_func::Function = (x->x),
)
    nc = expand_func(n)
    return E2Elems(device, n, nc, i_nt, f_nt)
end
