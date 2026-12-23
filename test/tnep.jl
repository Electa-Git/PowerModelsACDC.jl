@testset "Transmission Network Expansion Planning" begin
    s = Dict("conv_losses_mp" => false)
    case4 = parse_file(pkgdir(PowerModelsACDC, "test", "data", "tnep", "case4_acdc.m"))
    case9 = parse_file(pkgdir(PowerModelsACDC, "test", "data", "tnep", "case9_test.m"); tnep=true)
    @testset "solve_tnep(file, ...)" begin
        result = solve_tnep(pkgdir(PowerModelsACDC, "test", "data", "tnep", "case4_acdc.m"), PowerModels.DCPPowerModel, highs; setting=s)
        @test result["termination_status"] == OPTIMAL
    end
    @testset "Single network" begin
        @testset "ACPPowerModel" begin
            @testset "4-bus case" begin
                result = solve_tnep(case4, PowerModels.ACPPowerModel, juniper; setting=s)
                @test result["termination_status"] == LOCALLY_SOLVED
                @test result["objective"] ≈ 348.0219 rtol=1e-3
                @test result["solution"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["pf"] ≈ -0.631 rtol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["pconv"] ≈ -0.6189 rtol=1e-3
            end
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.ACPPowerModel, juniper; setting=s)
                @test result["termination_status"] == LOCALLY_SOLVED
                @test result["objective"] ≈ 42.66 rtol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0.6411 rtol=1e-3
                @test result["solution"]["busdc_ne"]["2"]["vm"] ≈ 1.0950 rtol=1e-3
            end
        end
        @testset "DCPPowerModel" begin
            @testset "4-bus case" begin
                result = solve_tnep(case4, PowerModels.DCPPowerModel, highs; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 329.95456 rtol=1e-3
                @test result["solution"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["pf"] ≈ -0.5118 rtol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["pconv"] ≈ -0.5000 rtol=1e-3
            end
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.DCPPowerModel, highs; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 42.43 rtol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0.4116 rtol=1e-3
            end
        end
        @testset "LPACCPowerModel" begin
            @testset "4-bus case" begin
                result = solve_tnep(case4, PowerModels.LPACCPowerModel, scip; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 333.244 rtol=1e-3
                @test result["solution"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["pf"] ≈ -1.0125 rtol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["pconv"] ≈ -1 rtol=1e-3
            end
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.LPACCPowerModel, scip; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 42.60 rtol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0.7249 rtol=2e-2 # Shallow minimum
            end
            @testset "Consistency with existing converters" begin
                # A candidate converter replaces the identical converter 2. If it is built, the operational cost must be the same as with
                # the existing converter (the stricter limits of its transformer and reactor flows do not affect the cost here). If it is
                # not built, the cost must be the same as without the converter.
                existing = parse_file(pkgdir(PowerModelsACDC, "test", "data", "case5_acdc.m"); tnep=true)
                removed = deepcopy(existing)
                conv = pop!(removed["convdc"], "2")
                candidate = deepcopy(removed)
                @testset "Built" begin
                    candidate["convdc_ne"] = Dict{String,Any}("2" => merge(conv, Dict("cost" => 1.0)))
                    result = solve_tnep(candidate, PowerModels.LPACCPowerModel, scip; setting=s)
                    reference = solve_acdcopf(existing, PowerModels.LPACCPowerModel, ipopt)
                    @test result["termination_status"] == OPTIMAL
                    @test result["objective"] ≈ reference["objective"] + 1.0 rtol=1e-4
                    sol = result["solution"]["convdc_ne"]["2"]
                    @test sol["isbuilt"] ≈ 1 atol=1e-3
                    @test sol["iconv"] ≈ abs(sol["pconv"]) atol=1e-4
                    @test sol["pconv"] + sol["pdc"] ≈ conv["LossA"] + conv["LossB"] * abs(sol["pconv"]) rtol=1e-3
                end
                @testset "Not built" begin
                    candidate["convdc_ne"] = Dict{String,Any}("2" => merge(conv, Dict("cost" => 100.0)))
                    result = solve_tnep(candidate, PowerModels.LPACCPowerModel, scip; setting=s)
                    reference = solve_acdcopf(removed, PowerModels.LPACCPowerModel, ipopt)
                    @test result["termination_status"] == OPTIMAL
                    @test result["objective"] ≈ reference["objective"] rtol=1e-4
                    sol = result["solution"]["convdc_ne"]["2"]
                    for key in ("isbuilt", "pgrid", "qgrid", "pconv", "qconv", "pdc", "iconv")
                        @test sol[key] ≈ 0 atol=1e-4
                    end
                end
            end
        end
        @testset "QCRMPowerModel" begin
            @test_throws(
                "variable_ne_branch_voltage is not yet supported for QC formulations",
                solve_tnep(case9, PowerModels.QCRMPowerModel, scip; setting=s)
            )
        end
        @testset "SOCBFPowerModel" begin
            @testset "4-bus case" begin
                @test_throws(
                    "Candidate AC branches are not yet implemented in TNEP for BF formulations.",
                    solve_tnep(case4, PowerModels.SOCBFPowerModel, scip; setting=s)
                )
            end
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.SOCBFPowerModel, scip; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 42.66 rtol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0.6405 rtol=1e-3
                @test result["solution"]["busdc_ne"]["2"]["wdc_ne"] ≈ 1.1991 rtol=1e-3
            end
        end
        @testset "SOCWRPowerModel" begin
            @testset "4-bus case" begin
                result = solve_tnep(case4, PowerModels.SOCWRPowerModel, scip; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 348.0 rtol=1e-3
                @test result["solution"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["branchdc_ne"]["3"]["pf"] ≈ -0.6310 rtol=5e-2 # Shallow quadratic minimum
                @test result["solution"]["convdc_ne"]["1"]["pconv"] ≈ -0.6188 rtol=5e-2 # Shallow quadratic minimum
            end
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.SOCWRPowerModel, scip; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 42.66 rtol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["branchdc_ne"]["1"]["pf"] ≈ 0.6333 rtol=5e-2 # Shallow quadratic minimum
                @test result["solution"]["busdc_ne"]["2"]["wdc_ne"] ≈ 1.1993 rtol=1e-3
            end
        end
    end
    @testset "Multinetwork" begin
        case4 = build_mn_data(pkgdir(PowerModelsACDC, "test", "data", "tnep", "case4_acdc.m"))
        case6 = build_mn_data(pkgdir(PowerModelsACDC, "test", "data", "tnep", "case6_strg.m"))
        case9 = build_mn_data(pkgdir(PowerModelsACDC, "test", "data", "tnep", "case9_test.m"))
        @testset "ACPPowerModel" begin
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.ACPPowerModel, juniper; multinetwork=true, setting=s)
                @test result["termination_status"] == LOCALLY_SOLVED
                @test result["objective"] ≈ 85.32 rtol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["pf"] ≈ 0.6411 rtol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["pf"] ≈ 0.6411 rtol=1e-3
                @test result["solution"]["nw"]["1"]["busdc_ne"]["2"]["vm"] ≈ 1.0950 rtol=1e-3
                @test result["solution"]["nw"]["2"]["busdc_ne"]["2"]["vm"] ≈ 1.0950 rtol=1e-3
            end
        end
        @testset "DCPPowerModel" begin
            @testset "4-bus case" begin
                result = solve_tnep(case4, PowerModels.DCPPowerModel, highs, multinetwork=true; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 659.9 rtol=1e-3
                @test result["solution"]["nw"]["1"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["3"]["pf"] ≈ -0.5118 rtol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["3"]["pf"] ≈ -0.5118 rtol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["1"]["pconv"] ≈ -0.500 rtol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["1"]["pconv"] ≈ -0.500 rtol=1e-3
            end
            @testset "6-bus case" begin
                result = solve_tnep(case6, PowerModels.DCPPowerModel, highs; multinetwork=true, setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 52.67 rtol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["2"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["2"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["5"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["5"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["6"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["6"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["pf"] ≈ 1.3 rtol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["pf"] ≈ 1.3 rtol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["pt"] ≈ -1.3 rtol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["pt"] ≈ -1.3 rtol=1e-3
            end
        end
        @testset "LPACCPowerModel" begin
            @testset "4-bus case" begin
                result = solve_tnep(case4, PowerModels.LPACCPowerModel, scip, multinetwork=true; setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 666.5 rtol=1e-3
                @test result["solution"]["nw"]["1"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["ne_branch"]["1"]["built"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["isbuilt"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["3"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["pf"] ≈ 0 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["3"]["pf"] ≈ -1.0125 rtol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["3"]["pf"] ≈ -1.0125 rtol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["1"]["pconv"] ≈ -1 rtol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["1"]["pconv"] ≈ -1 rtol=1e-3
            end
        end
        @testset "QCRMPowerModel" begin
            @test_throws(
                "variable_ne_branch_voltage is not yet supported for QC formulations",
                solve_tnep(case4, PowerModels.QCRMPowerModel, scip; multinetwork=true, setting=s)
            )
        end
        @testset "SOCBFPowerModel" begin
            @testset "4-bus case" begin
                @test_throws(
                    "Candidate AC branches are not yet implemented in TNEP for BF formulations.",
                    solve_tnep(case4, PowerModels.SOCBFPowerModel, scip; multinetwork=true, setting=s)
                )
            end
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.SOCBFPowerModel, scip; multinetwork=true, setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 85.32 rtol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["pf"] ≈ 0.6413 rtol=1e-2 # Shallow quadratic minimum
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["pf"] ≈ 0.6413 rtol=1e-2 # Shallow quadratic minimum
                @test result["solution"]["nw"]["1"]["busdc_ne"]["2"]["wdc_ne"] ≈ 1.1991 rtol=1e-3
                @test result["solution"]["nw"]["2"]["busdc_ne"]["2"]["wdc_ne"] ≈ 1.1991 rtol=1e-3
            end
        end
        @testset "SOCWRPowerModel" begin
            @testset "9-bus case" begin
                result = solve_tnep(case9, PowerModels.SOCWRPowerModel, scip; multinetwork=true, setting=s)
                @test result["termination_status"] == OPTIMAL
                @test result["objective"] ≈ 85.32 rtol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["1"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["2"]["convdc_ne"]["2"]["isbuilt"] ≈ 1 atol=1e-3
                @test result["solution"]["nw"]["1"]["branchdc_ne"]["1"]["pf"] ≈ 0.6377 rtol=5e-2 # Shallow quadratic minimum
                @test result["solution"]["nw"]["2"]["branchdc_ne"]["1"]["pf"] ≈ 0.6377 rtol=5e-2 # Shallow quadratic minimum
                @test result["solution"]["nw"]["1"]["busdc_ne"]["2"]["wdc_ne"] ≈ 1.1991 rtol=1e-3
                @test result["solution"]["nw"]["2"]["busdc_ne"]["2"]["wdc_ne"] ≈ 1.1991 rtol=1e-3
            end
        end
    end
end
