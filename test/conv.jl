@testset "Converter" begin
    @testset "Droop" begin
        @testset "ACPPowerModel" begin
            @testset "5-bus AC/DC droop case" begin
                result = solve_acdcpf(pkgdir(PowerModelsACDC, "test", "data", "case5_acdc_droop.m"), PowerModels.ACPPowerModel, ipopt)
                @test result["termination_status"] == LOCALLY_SOLVED
                @test result["objective"] ≈ 0 rtol=1e-3
                @test result["solution"]["gen"]["1"]["pg"] ≈ 1.35 rtol=1e-3
                @test result["solution"]["gen"]["2"]["pg"] ≈ 0.40 rtol=1e-3
                @test result["solution"]["bus"]["1"]["vm"] ≈ 1.06 rtol=1e-3
                @test result["solution"]["bus"]["1"]["va"] ≈ 0.00000 atol=1e-3
                @test result["solution"]["bus"]["2"]["vm"] ≈ 1.00 rtol=1e-3
                @test result["solution"]["bus"]["3"]["vm"] ≈ 1.00 rtol=1e-3
                @test result["solution"]["busdc"]["1"]["vm"] ≈ 1.0079 rtol=1e-3
                @test result["solution"]["busdc"]["2"]["vm"] ≈ 0.999987 rtol=1e-3
                @test result["solution"]["busdc"]["3"]["vm"] ≈ 0.997813 rtol=1e-3
            end
            @testset "5-bus AC/DC droop case with AC-side reference power" begin
                result = solve_acdcpf(pkgdir(PowerModelsACDC, "test", "data", "case5_acdc_droop_acside.m"), PowerModels.ACPPowerModel, ipopt)
                @test result["termination_status"] == LOCALLY_SOLVED
                @test result["objective"] ≈ 0 rtol=1e-3
                @test result["solution"]["gen"]["1"]["pg"] ≈ 1.346 rtol=1e-3
                @test result["solution"]["gen"]["2"]["pg"] ≈ 0.40 rtol=1e-3
                @test result["solution"]["bus"]["1"]["vm"] ≈ 1.06 rtol=1e-3
                @test result["solution"]["bus"]["1"]["va"] ≈ 0.00000 atol=1e-3
                @test result["solution"]["bus"]["2"]["vm"] ≈ 1.00 rtol=1e-3
                @test result["solution"]["bus"]["3"]["vm"] ≈ 1.00 rtol=1e-3
                @test result["solution"]["busdc"]["1"]["vm"] ≈ 1.003738 rtol=1e-3
                @test result["solution"]["busdc"]["2"]["vm"] ≈ 1.00062 rtol=1e-3
                @test result["solution"]["busdc"]["3"]["vm"] ≈ 1.000096 rtol=1e-3
            end
            @testset "4-bus AC/DC case with AC voltage droop" begin
                result = solve_acdcpf(pkgdir(PowerModelsACDC, "test", "data", "case4_acdroop.m"), PowerModels.ACPPowerModel, ipopt)
                @test result["termination_status"] ∈ (LOCALLY_SOLVED, SLOW_PROGRESS)
                @test result["objective"] ≈ 0 rtol=1e-3
                @test result["solution"]["gen"]["1"]["pg"] ≈ 1.2476 rtol=1e-3
                @test result["solution"]["gen"]["2"]["pg"] ≈ -1.142 rtol=1e-3
                @test result["solution"]["gen"]["1"]["qg"] ≈ -0.05605 rtol=1e-3
                @test result["solution"]["gen"]["2"]["qg"] ≈ 0.352 rtol=1e-3
                @test result["solution"]["bus"]["1"]["vm"] ≈ 1.0 rtol=1e-3
                @test result["solution"]["bus"]["1"]["va"] ≈ 0.0000 atol=1e-3
                @test result["solution"]["bus"]["2"]["vm"] ≈ 1.0 rtol=1e-3
                @test result["solution"]["bus"]["2"]["va"] ≈ 0.0000 atol=1e-3
                @test result["solution"]["bus"]["3"]["vm"] ≈ 0.995 rtol=1e-3
                @test result["solution"]["bus"]["3"]["va"] ≈ -0.09583 rtol=1e-3
                @test result["solution"]["bus"]["4"]["vm"] ≈ 1.0 rtol=1e-3
                @test result["solution"]["bus"]["4"]["va"] ≈ 0.332 rtol=1e-3
                @test result["solution"]["convdc"]["1"]["pgrid"] ≈ 0.6152 rtol=1e-3
                @test result["solution"]["convdc"]["1"]["qgrid"] ≈ -0.2099 rtol=1e-3
                @test result["solution"]["convdc"]["3"]["pgrid"] ≈ 0.6149 rtol=1e-3
                @test result["solution"]["convdc"]["3"]["qgrid"] ≈ 0.04505 rtol=1e-3
                @test result["solution"]["convdc"]["2"]["pgrid"] ≈ -0.6 rtol=1e-3
                @test result["solution"]["convdc"]["2"]["qgrid"] ≈ 0.0932 rtol=1e-3
                @test result["solution"]["convdc"]["4"]["pgrid"] ≈ -0.6 rtol=1e-3
                @test result["solution"]["convdc"]["4"]["qgrid"] ≈ -0.1 rtol=1e-3
            end
        end
        @testset "ACRPowerModel" begin
            @testset "5-bus AC/DC droop case" begin
                result = solve_acdcpf(pkgdir(PowerModelsACDC, "test", "data", "case5_acdc_droop.m"), PowerModels.ACRPowerModel, ipopt)
                @test result["termination_status"] == LOCALLY_SOLVED
                @test result["objective"] ≈ 0 rtol=1e-3
                @test result["solution"]["gen"]["1"]["pg"] ≈ 1.348 rtol=1e-3
                @test result["solution"]["gen"]["2"]["pg"] ≈ 0.40 rtol=1e-3
                @test result["solution"]["bus"]["1"]["vr"] ≈ 1.06 rtol=1e-3
                @test result["solution"]["bus"]["1"]["vi"] ≈ 0.0000 atol=1e-3
                @test result["solution"]["bus"]["2"]["vr"] ≈ 0.9991 rtol=1e-3
                @test result["solution"]["bus"]["3"]["vr"] ≈ 0.9977 rtol=1e-3
                @test result["solution"]["busdc"]["1"]["vm"] ≈ 1.0079 rtol=1e-3
                @test result["solution"]["busdc"]["2"]["vm"] ≈ 1.0000 rtol=1e-3
                @test result["solution"]["busdc"]["3"]["vm"] ≈ 0.9978 rtol=1e-3
            end
            @testset "5-bus AC/DC droop case with AC side reference power" begin
                result = solve_acdcpf(pkgdir(PowerModelsACDC, "test", "data", "case5_acdc_droop_acside.m"), PowerModels.ACRPowerModel, ipopt)
                @test result["termination_status"] == LOCALLY_SOLVED
                @test result["objective"] ≈ 0 rtol=1e-3
                @test result["solution"]["gen"]["1"]["pg"] ≈ 1.3451 rtol=1e-3
                @test result["solution"]["gen"]["2"]["pg"] ≈ 0.40 rtol=1e-3
                @test result["solution"]["bus"]["1"]["vr"] ≈ 1.06 rtol=1e-3
                @test result["solution"]["bus"]["1"]["vi"] ≈ 0.0000 atol=1e-3
                @test result["solution"]["bus"]["2"]["vr"] ≈ 0.9991 rtol=1e-3
                @test result["solution"]["bus"]["3"]["vr"] ≈ 0.9969 rtol=1e-3
                @test result["solution"]["busdc"]["1"]["vm"] ≈ 1.0038 rtol=1e-3
                @test result["solution"]["busdc"]["2"]["vm"] ≈ 1.0006 rtol=1e-3
                @test result["solution"]["busdc"]["3"]["vm"] ≈ 1.0001 rtol=1e-3
            end
        end
    end
    @testset "Current and losses" begin
        @testset "LPACCPowerModel" begin
            data = parse_file(pkgdir(PowerModelsACDC, "test", "data", "case5_acdc.m"))
            result = solve_acdcopf(data, PowerModels.LPACCPowerModel, ipopt)
            @test result["termination_status"] == LOCALLY_SOLVED
            for (c, conv) in result["solution"]["convdc"] # covers rectifiers (pconv > 0) and inverters (pconv < 0)
                losses = data["convdc"][c]["LossA"] + data["convdc"][c]["LossB"] * abs(conv["pconv"])
                @test conv["iconv"] ≈ abs(conv["pconv"]) atol=1e-4
                @test conv["pconv"] + conv["pdc"] ≈ losses rtol=1e-3
            end
        end
    end
    @testset "Power limits" begin
        @testset "LPACCPowerModel" begin
            # Converter 1 is the only converter in service and the only controllable source of reactive power. It balances its DC bus
            # and keeps the voltage at its AC bus at 1.0 p.u., which determines its operating point at minimum cost. P and Q limits that
            # contain this operating point must not affect it, whether they are symmetric or not.
            data = parse_file(pkgdir(PowerModelsACDC, "test", "data", "case5_acdc.m"); tnep=true)
            data["convdc"]["2"]["status"] = 0
            data["convdc"]["3"]["status"] = 0
            data["bus"]["2"]["vmin"] = 1.0
            data["bus"]["2"]["vmax"] = 1.0
            for gen in values(data["gen"])
                gen["qmin"] = 0.0
                gen["qmax"] = 0.0
            end
            @testset "$name" for (name, pmin, pmax, qmin, qmax, pdc, qd, qconv) in [
                ("Symmetric limits, inverter", -1.0, 1.0, -0.5, 0.5, -0.95, 0.3, -0.3823),
                ("Symmetric limits, rectifier", -1.0, 1.0, -0.5, 0.5, 0.95, 0.1, -0.2326),
                ("Inverter only", -1.0, 0.0, -0.5, 0.5, -0.95, 0.3, -0.3823),
                ("Rectifier only", 0.0, 1.0, -0.5, 0.5, 0.95, 0.1, -0.2326),
                ("Asymmetric reactive power limits, injection", -1.0, 1.0, -0.5, 0.1, -0.95, 0.3, -0.3823),
                ("Asymmetric reactive power limits, absorption", -1.0, 1.0, -0.1, 0.5, -0.95, -0.5, 0.4125)
            ]
                case = deepcopy(data)
                conv = case["convdc"]["1"]
                merge!(conv, Dict("Pacmin" => pmin, "Pacmax" => pmax, "Qacmin" => qmin, "Qacmax" => qmax))
                case["busdc"]["1"]["Pdc"] = pdc
                case["load"]["1"]["qd"] = qd
                pconv = (pdc + conv["LossA"]) / (1 - sign(pdc) * conv["LossB"]) # solves pconv - pdc = LossA + LossB * abs(pconv)
                @testset "Existing converter" begin
                    result = solve_acdcopf(case, PowerModels.LPACCPowerModel, ipopt)
                    @test result["termination_status"] == LOCALLY_SOLVED
                    @test result["solution"]["convdc"]["1"]["pconv"] ≈ pconv atol=1e-4
                    @test result["solution"]["convdc"]["1"]["qconv"] ≈ qconv rtol=1e-3
                end
                @testset "Candidate converter" begin
                    case["convdc_ne"] = Dict{String,Any}("1" => pop!(case["convdc"], "1"))
                    case["convdc_ne"]["1"]["cost"] = 0.0
                    result = solve_tnep(case, PowerModels.LPACCPowerModel, scip)
                    @test result["termination_status"] == OPTIMAL
                    @test result["solution"]["convdc_ne"]["1"]["pconv"] ≈ pconv atol=1e-4
                    @test result["solution"]["convdc_ne"]["1"]["qconv"] ≈ qconv rtol=1e-3
                end
            end
        end
    end
end
