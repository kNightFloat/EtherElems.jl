#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-12 11:56:42
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: main file
 =#

module EtherElems

using KernelAbstractions

using EtherHeaders
using EtherDevices

include("ElemsArray.jl")
include("AbstractEtherElems.jl")
include("E2Elems.jl")

end # module EtherElems
