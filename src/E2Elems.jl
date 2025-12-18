# #=
#   @ author: ChenyuBao <chenyu.bao@outlook.com>
#   @ date: 2025-12-12 16:07:12
#   @ license: MIT
#   @ language: Julia
#   @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
#   @ description: /
#  =#

export E2Elems
export E2ElemsCPU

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

@inline function Base.similar(device::AbstractEtherDevice, elems::E2Elems)::E2Elems
    return E2Elems(
        device,
        nelems(elems),
        nmaxelems(elems),
        icapacity(elems),
        fcapacity(elems),
    )
end

@inline function Base.similar(elems::E2Elems)::E2Elems
    device = EDevice{EtherDevices.int(elems),EtherDevices.float(elems),CPU,1}()
    return similar(device, elems)
end

# * ===== ===== E2ElemsCPU ===== ===== * #

const E2ElemsCPU{Ti<:Integer,Tint<:NamedTuple,Tf<:AbstractFloat,Tfnt<:NamedTuple,Id} =
    E2Elems{Ti,Matrix{Ti},Tint,Tf,Matrix{Tf},Tfnt,Vector{Ti},CPU,Id}
const E2ElemsHost{Ti<:Integer,Tint<:NamedTuple,Tf<:AbstractFloat,Tfnt<:NamedTuple} =
    E2ElemsCPU{Ti,Tint,Tf,Tfnt,1}

@inline function Base.getindex(elems::E2ElemsCPU)
    return idata(elems)[1:nelems(elems), :], fdata(elems)[1:nelems(elems), :]
end

@inline function Base.getindex(elems::E2ElemsCPU, i::Integer)
    return idata(elems)[i, :], fdata(elems)[i, :]
end

@inline function Base.getindex(elems::E2ElemsCPU, sym::Symbol)
    if haskey(icapacity(elems), sym)
        c = icapacity(elems, sym)
        idx = iindex(elems, sym)
        if c == 1
            return @inbounds idata(elems)[1:nelems(elems), idx]
        else
            return @inbounds idata(elems)[1:nelems(elems), idx:(idx+c-1)]
        end
    elseif haskey(fcapacity(elems), sym)
        c = fcapacity(elems, sym)
        idx = findex(elems, sym)
        if c == 1
            return @inbounds fdata(elems)[1:nelems(elems), idx]
        else
            return @inbounds fdata(elems)[1:nelems(elems), idx:(idx+c-1)]
        end
    else
        throw(KeyError(sym))
    end
end

@inline function Base.getindex(elems::E2ElemsCPU, sym::Symbol, slice)
    if haskey(icapacity(elems), sym)
        c = icapacity(elems, sym)
        idx = iindex(elems, sym)
        if c == 1
            return @inbounds idata(elems)[slice, idx]
        else
            return @inbounds idata(elems)[slice, idx:(idx+c-1)]
        end
    elseif haskey(fcapacity(elems), sym)
        c = fcapacity(elems, sym)
        idx = findex(elems, sym)
        if c == 1
            return @inbounds fdata(elems)[slice, idx]
        else
            return @inbounds fdata(elems)[slice, idx:(idx+c-1)]
        end
    else
        throw(KeyError(sym))
    end
end

@inline function Base.setindex!(elems::E2ElemsCPU, data::Tuple)::Nothing
    idata(elems)[1:nelems(elems), :] .= data[1]
    fdata(elems)[1:nelems(elems), :] .= data[2]
    return nothing
end

@inline function Base.setindex!(elems::E2ElemsCPU, data::Tuple, i::Integer)::Nothing
    idata(elems)[i, :] .= data[1]
    fdata(elems)[i, :] .= data[2]
    return nothing
end

@inline function Base.setindex!(
    elems::E2ElemsCPU,
    data::Union{AbstractArray{<:Integer},<:Integer},
    sym::Symbol,
)::Nothing
    @assert haskey(icapacity(elems), sym) "symbol $sym not found in int header."
    c = icapacity(elems, sym)
    idx = iindex(elems, sym)
    idata(elems)[1:nelems(elems), idx:(idx+c-1)] .= data
    return nothing
end

@inline function Base.setindex!(
    elems::E2ElemsCPU,
    data::Union{AbstractArray{<:AbstractFloat},<:AbstractFloat},
    sym::Symbol,
)::Nothing
    @assert haskey(fcapacity(elems), sym) "symbol $sym not found in float header."
    c = fcapacity(elems, sym)
    idx = findex(elems, sym)
    fdata(elems)[1:nelems(elems), idx:(idx+c-1)] .= data
    return nothing
end

@inline function Base.setindex!(
    elems::E2ElemsCPU,
    data::Union{AbstractArray{<:Integer},<:Integer},
    sym::Symbol,
    slice,
)::Nothing
    @assert haskey(icapacity(elems), sym) "symbol $sym not found in int header."
    c = icapacity(elems, sym)
    idx = iindex(elems, sym)
    idata(elems)[slice, idx:(idx+c-1)] .= data
    return nothing
end

@inline function Base.setindex!(
    elems::E2ElemsCPU,
    data::Union{AbstractArray{<:AbstractFloat},<:AbstractFloat},
    sym::Symbol,
    slice,
)::Nothing
    @assert haskey(fcapacity(elems), sym) "symbol $sym not found in float header."
    c = fcapacity(elems, sym)
    idx = findex(elems, sym)
    fdata(elems)[slice, idx:(idx+c-1)] .= data
    return nothing
end
