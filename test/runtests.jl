#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-14 19:34:08
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: /
 =#

using Test
using Random
using KernelAbstractions

using EtherDevices
using EtherElems

@testset "EtherElems" begin
    d_cpu = EDevice{Int32,Float32,CPU}()
    expand = x -> x + 2
    n = 10
    e1 = E2Elems(d_cpu, n, (5, 3))
    e2 = E2Elems(d_cpu, n - 2, (5, 3); expand = expand)
    Random.randn!(dataf(e1))
    Random.randn!(dataf(e2))
    datai(e1) .= 1
    datai(e2) .= 2
    @test length(e1) == n
    @test length(e2) == n - 2
    @test all(datai(e1) .== 1)
    @test all(datai(e2) .== 2)
    copyto!(e1, e2)
    @test length(e1) == n - 2
    @test all(datai(e1) .== 2)
    @test all(dataf(e1) .== dataf(e2))
end
