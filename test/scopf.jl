@testset "Preventive SCOPF" begin
    # regression: solve_scopf stopped with KeyError :bus_ims. One hour of test/scripts/scopf_example.jl, pin the ACP objective
    data = PowerModels.parse_file(pkgdir(PowerModelsACDC, "test", "data", "case5acdc_scopf.m"))
    foreach(conv -> conv["kmax"] = 100, values(data["convdc"]))
    foreach(gen -> gen["gen_slack"] = 0.0, values(data["gen"]))
    foreach(load -> merge!(load, Dict("flex" => 1, "pred_rel_max" => 0.3, "cost_red" => 1e4, "cost_curt" => 1e6)), values(data["load"]))
    data = create_scopf_data(data, 1, [1.0], [1.0])
    result = solve_scopf(data, PowerModels.ACPPowerModel, ipopt; multinetwork=true, setting=Dict("optimize_converter_droop" => true))
    @test result["termination_status"] in (LOCALLY_SOLVED, ALMOST_LOCALLY_SOLVED) # macOS stops at Ipopt's acceptable level
    @test result["objective"] ≈ 1706.14 rtol=1e-3
end
