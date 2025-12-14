# #=
#   @ author: ChenyuBao <chenyu.bao@outlook.com>
#   @ date: 2025-12-12 16:07:12
#   @ license: MIT
#   @ language: Julia
#   @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
#   @ description: /
#  =#

export E2Elems

# * ===== ===== E2Elems ===== ===== * #

struct E2Elems{
    Ti<:Integer,
    Tia<:AbstractArray{Ti,2},
    Tint<:NamedTuple,
    Tf<:AbstractFloat,
    Tfa<:AbstractArray{Tf,2},
    Tfnt<:NamedTuple,
    Tia1<:AbstractArray{Ti,1},
    Tb<:KernelAbstractions.Backend,
    Id,
} <: AbstractEtherElems{Ti,Tia,Tint,Tf,Tfa,Tfnt,Tia1,Tb,Id}
    nhost_::Vector{Ti}   # host elems number, nhost_[1]: number of elems
    ndevice_::Tia1       # device elems number, ndevice_[1]: number of elems
    iarr_::E2ElemsArray{Ti,Tia,Tint,Tb,Id}
    farr_::E2ElemsArray{Tf,Tfa,Tfnt,Tb,Id}
end

@inline function E2Elems(
    device::AbstractEtherDevice{Ti,Tf,Tb,Id},
    n::Integer,
    nmax::Integer,
    i_nt::NamedTuple, # int header named tuple
    f_nt::NamedTuple, # float header named tuple
) where {Ti<:Integer,Tf<:AbstractFloat,Tb<:KernelAbstractions.Backend,Id}
    EtherDevices.switch!(device)
    @assert nmax >= n > 0 "max number of elements >= number of elements > 0 must hold."
    i_header = EtherHeaders.EHeader(i_nt) # int header
    f_header = EtherHeaders.EHeader(f_nt) # float header
    i_data = EtherDevices.zerosi(device, nmax, length(i_header))
    f_data = EtherDevices.zerosf(device, nmax, length(f_header))
    i_arr = E2ElemsArray(i_data, i_header; id = EtherDevices.id(device))
    f_arr = E2ElemsArray(f_data, f_header; id = EtherDevices.id(device))
    nhost = Ti[n]
    ndevice = KernelAbstractions.zeros(EtherDevices.backend(device), Ti, 1)
    Base.copyto!(ndevice, nhost)
    return E2Elems{
        Ti,
        typeof(i_data),
        typeof(EtherHeaders.index(i_header)),
        Tf,
        typeof(f_data),
        typeof(EtherHeaders.index(f_header)),
        typeof(ndevice),
        Tb,
        Id,
    }(
        nhost,
        ndevice,
        i_arr,
        f_arr,
    )
end

@inline function E2Elems(
    device::EDevice,
    n::Integer,
    i_nt::NamedTuple,
    f_nt::NamedTuple;
    expandfunc::Function = (x->x),
)
    nmax = expandfunc(n)
    return E2Elems(device, n, nmax, i_nt, f_nt)
end
