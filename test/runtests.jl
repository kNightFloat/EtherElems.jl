#=
  @ author: ChenyuBao <chenyu.bao@outlook.com>
  @ date: 2025-12-14 19:34:08
  @ license: MIT
  @ language: Julia
  @ declaration: EtherElems.jl provides coalesced-memory access data structure for any device.
  @ description: /
 =#

using Test
using KernelAbstractions

using EtherHeaders
using EtherDevices
using EtherElems

@testset "test E2ElemsArray" begin
    device = EDevice{Int32,Float32,CPU,1}()
    i_nt = (isalive = 1, tag = 1, num_neighbour = 1, id_neighbour = 50)
    iheader = EHeader(i_nt)
    f_nt = (mass = 1, pos = 2, vel = 2, acc = 2, stress = 4)
    fheader = EHeader(f_nt)
    iarr = E2ElemsArray(Int32, backend(device), 3, iheader)
    farr = E2ElemsArray(Float32, backend(device), 3, fheader)
    @test size(data(iarr)) == (3, length(iheader))
    @test size(data(farr)) == (3, length(fheader))
    @test keys(index(header(iarr))) == keys(i_nt)
    @test keys(index(header(farr))) == keys(f_nt)
    @test EtherDevices.int(iarr) == Int32
    @test EtherDevices.float(farr) == Float32
    @test backend(iarr) == CPU()
    @test backend(farr) == CPU()
    @test id(iarr) == 1
    @test id(farr) == 1
end

@testset "test E2Elems" begin
    device = EDevice{Int32,Float32,CPU,1}()
    i_nt = (isalive = 1, tag = 1, num_neighbour = 1, id_neighbour = 50)
    f_nt = (mass = 1, pos = 2, vel = 2, acc = 2, stress = 4)
    i_header = EHeader(i_nt)
    f_header = EHeader(f_nt)
    expandfunc = x -> x + 2
    elems = E2Elems(device, 3, i_nt, f_nt; expandfunc = expandfunc)
    @test ndevice(elems) == EtherDevices.int(elems)[3]
    @test size(idata(elems)) == (expandfunc(3), length(i_header))
    @test size(fdata(elems)) == (expandfunc(3), length(f_header))
    @test keys(iindex(elems)) == keys(i_nt)
    @test keys(findex(elems)) == keys(f_nt)
    @test keys(icapacity(elems)) == keys(i_nt)
    @test keys(fcapacity(elems)) == keys(f_nt)
    @test nelems(elems) == 3
    @test nmaxelems(elems) == expandfunc(3)
    @test EtherDevices.int(elems) == Int32
    @test EtherDevices.float(elems) == Float32
    @test backend(elems) == CPU()
    @test id(elems) == 1
    @test KernelAbstractions.get_backend(elems) == CPU()
    KernelAbstractions.synchronize(elems)
    switch!(device)
end
