#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-12 16:06:17
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: /
 =#

abstract type AbstractEtherElems{
    Ti<:Integer,
    Tf<:AbstractFloat,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray{Ti},
    Tfa<:AbstractArray{Tf},
    Tb<:KernelAbstractions.Backend,
    Id,
} end

@inline function EtherDevices.int(
    ::AbstractEtherElems{Ti,Tf,Tia1,Tia,Tfa,<:KernelAbstractions.Backend,Id},
) where {
    Ti<:Integer,
    Tf<:AbstractFloat,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray,
    Tfa<:AbstractArray,
    Id,
}
    return Ti
end

@inline function EtherDevices.float(
    ::AbstractEtherElems{Ti,Tf,Tia1,Tia,Tfa,<:KernelAbstractions.Backend,Id},
) where {
    Ti<:Integer,
    Tf<:AbstractFloat,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray,
    Tfa<:AbstractArray,
    Id,
}
    return Tf
end

@inline function EtherDevices.backend(
    ::AbstractEtherElems{Ti,Tf,Tia1,Tia,Tfa,Tb,Id},
) where {
    Ti<:Integer,
    Tf<:AbstractFloat,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray,
    Tfa<:AbstractArray,
    Tb<:KernelAbstractions.Backend,
    Id,
}
    return Tb()
end

@inline function EtherDevices.id(
    ::AbstractEtherElems{Ti,Tf,Tia1,Tia,Tfa,<:KernelAbstractions.Backend,Id},
)::Int where {
    Ti<:Integer,
    Tf<:AbstractFloat,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray,
    Tfa<:AbstractArray,
    Id,
}
    return Id
end

@inline function EtherDevices.switch!(
    elems::AbstractEtherElems{Ti,Tf,Tia1,Tia,Tfa,<:KernelAbstractions.Backend,Id},
) where {
    Ti<:Integer,
    Tf<:AbstractFloat,
    Tia1<:AbstractArray{Ti,1},
    Tia<:AbstractArray,
    Tfa<:AbstractArray,
    Id,
}
    return KernelAbstractions.device!(backend(elems), id(elems))
end

@inline function KernelAbstractions.synchronize(elems::AbstractEtherElems)
    return KernelAbstractions.synchronize(backend(elems))
end

@inline function KernelAbstractions.get_backend(elems::AbstractEtherElems)
    return backend(elems)
end

# * ===== functions for AbstractEtherElems ===== * #

@inline function nelems(elems::AbstractEtherElems)::Int
    return @inbounds getfield(elems, :hn_)[1]
end

@inline function idata(elems::AbstractEtherElems)
    return getfield(elems, :iarr_).data_
end

@inline function fdata(elems::AbstractEtherElems)
    return getfield(elems, :farr_).data_
end

@inline function nmaxelems(elems::AbstractEtherElems)::Int
    return size(idata(elems), 1)
end

@inline function Base.show(io::IO, elems::AbstractEtherElems)
    str::String = "$(String(nameof(typeof(elems)))){"
    str *= "$(EtherDevices.int(elems)), "
    str *= "$(EtherDevices.float(elems)), "
    str *= "$(typeof(EtherDevices.backend(elems))), "
    str *= "$(EtherDevices.id(elems))}"
    str *= "(n=$(nelems(elems)), nmax=$(nmaxelems(elems)), "
    str *= "icols=$(size(idata(elems), 2)), fcols=$(size(fdata(elems), 2)))"
    println(
        io,
        str,
    )
end
