# #=
#   @ author: ChenyuBao <chenyu.bao@outlook.com>
#   @ date: 2025-12-12 16:06:17
#   @ license: MIT
#   @ language: Julia
#   @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
#   @ description: /
#  =#

export AbstractEtherElems
export ndevice
export idata, fdata
export iindex, icapacity
export findex, fcapacity
export nelems, nmaxelems

# * ===== ===== AbstractEtherElems ===== ===== * #

abstract type AbstractEtherElems{
    Ti<:Integer,
    Tia<:AbstractArray{Ti},
    Tint<:NamedTuple,
    Tf<:AbstractFloat,
    Tfa<:AbstractArray{Tf},
    Tfnt<:NamedTuple,
    Tia1<:AbstractArray{Ti,1},
    Tb<:KernelAbstractions.Backend,
    Id,
} end

# * ===== function ===== * #

@inline function ndevice(elems::AbstractEtherElems)
    return getfield(elems, :ndevice_)
end

@inline function idata(elems::AbstractEtherElems)
    return data(getfield(elems, :iarr_))
end

@inline function fdata(elems::AbstractEtherElems)
    return data(getfield(elems, :farr_))
end

@inline function iindex(elems::AbstractEtherElems)
    return index(header(getfield(elems, :iarr_)))
end

@inline function icapacity(elems::AbstractEtherElems)
    return capacity(header(getfield(elems, :iarr_)))
end

@inline function findex(elems::AbstractEtherElems)
    return index(header(getfield(elems, :farr_)))
end

@inline function fcapacity(elems::AbstractEtherElems)
    return capacity(header(getfield(elems, :farr_)))
end

@inline function nelems(elems::AbstractEtherElems)::Int
    return @inbounds Int(getfield(elems, :nhost_)[1])
end

@inline function nmaxelems(elems::AbstractEtherElems)::Int
    return size(idata(elems), 1)
end

# * ===== EtherDevices.function ===== * #
#= NOTE:
    - int
    - float
    - backend
    - id
    - switch!
    - KernelAbstractions.synchronize
    - KernelAbstractions.get_backend
=#

@inline function EtherDevices.int(
    ::AbstractEtherElems{Ti,Tia,Tint,Tf,Tfa,Tfnt,Tia1,Tb,Id},
) where {
    Ti<:Integer,
    Tia<:AbstractArray{Ti},
    Tint<:NamedTuple,
    Tf<:AbstractFloat,
    Tfa<:AbstractArray{Tf},
    Tfnt<:NamedTuple,
    Tia1<:AbstractArray{Ti,1},
    Tb<:KernelAbstractions.Backend,
    Id,
}
    return Ti
end

@inline function EtherDevices.float(
    ::AbstractEtherElems{Ti,Tia,Tint,Tf,Tfa,Tfnt,Tia1,Tb,Id},
) where {
    Ti<:Integer,
    Tia<:AbstractArray{Ti},
    Tint<:NamedTuple,
    Tf<:AbstractFloat,
    Tfa<:AbstractArray{Tf},
    Tfnt<:NamedTuple,
    Tia1<:AbstractArray{Ti,1},
    Tb<:KernelAbstractions.Backend,
    Id,
}
    return Tf
end

@inline function EtherDevices.backend(
    ::AbstractEtherElems{Ti,Tia,Tint,Tf,Tfa,Tfnt,Tia1,Tb,Id},
) where {
    Ti<:Integer,
    Tia<:AbstractArray{Ti},
    Tint<:NamedTuple,
    Tf<:AbstractFloat,
    Tfa<:AbstractArray{Tf},
    Tfnt<:NamedTuple,
    Tia1<:AbstractArray{Ti,1},
    Tb<:KernelAbstractions.Backend,
    Id,
}
    return Tb()
end

@inline function EtherDevices.id(
    ::AbstractEtherElems{Ti,Tia,Tint,Tf,Tfa,Tfnt,Tia1,Tb,Id},
)::Int where {
    Ti<:Integer,
    Tia<:AbstractArray{Ti},
    Tint<:NamedTuple,
    Tf<:AbstractFloat,
    Tfa<:AbstractArray{Tf},
    Tfnt<:NamedTuple,
    Tia1<:AbstractArray{Ti,1},
    Tb<:KernelAbstractions.Backend,
    Id,
}
    return Id
end

@inline function KernelAbstractions.synchronize(elems::AbstractEtherElems)
    KernelAbstractions.synchronize(EtherDevices.backend(elems))
end

@inline function KernelAbstractions.get_backend(elems::AbstractEtherElems)
    return EtherDevices.backend(elems)
end

@inline function EtherDevices.switch!(elems::AbstractEtherElems)
    KernelAbstractions.device!(EtherDevices.backend(elems), EtherDevices.id(elems))
end

@inline function Base.show(io::IO, elems::AbstractEtherElems)
    str::String = "$(String(nameof(typeof(elems)))){"
    str *= "$(EtherDevices.int(elems)), "
    str *= "$(EtherDevices.float(elems)), "
    str *= "$(typeof(EtherDevices.backend(elems))), "
    str *= "$(EtherDevices.id(elems))}"
    str *= "(idata->($(nelems(elems)), $(size(idata(elems), 2))), "
    str *= "fdata->($(nelems(elems)), $(size(fdata(elems), 2))), "
    str *= "nmax->$(nmaxelems(elems)))"
    print(io, str)
end
