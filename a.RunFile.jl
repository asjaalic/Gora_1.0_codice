#RUN FILE

# Calls the Packages used for the optimization problem
using Printf
using MathOptInterface
using JLD
using TimerOutputs
using DataFrames
using XLSX
using Parameters
using Dates
using CSV
#using Plots
using Base

import Base.show

# Calls the other Julia files
include("Structures.jl")
include("SetInputParameters.jl")
#include("dynamicProgramming_OLD.jl")
include("dynamicProgramming_NEW.jl")
include("Saving in xlsx.jl")
#include("Plots.jl")

date = string(today())

# PREPARE INPUT DATA
to = TimerOutput()

@timeit to "Set input data" begin

  #Set run case - indirizzi delle cartelle di input ed output
  case = set_runCase()
  @unpack (DataPath,InputPath,ResultPath,CaseName) = case;

  # Set run mode (how and what to run) and Input parameters
  runMode = read_runMode_file()
  InputParameters = set_parameters(runMode, case)
  @unpack (NYears,NMonths, NHoursStep, NSteps, NStages, NStates, Big)= InputParameters;

  # Read cost fo ceel replacements from a file [€/MWh]
  Battery_prices = read_csv("Battery_decreasing_prices_high.csv",case.DataPath)

 # Read power prices for 10 years
  Power_prices = read_csv("Prezzi_2014_2023.csv", case.DataPath);
  NSteps = length(Power_prices)
  #Steps_revamping = [0 8688 17520 26208 35040 43728 52560 61392 70080 78912 87600 96432 105120 113952 122640 131472 140160 148992 157680 166512 175200]   #Preso dalla liste excel modoEenergy  start 1st January 2026 - da aggiungere +1 negli altri file
  Steps_revamping = read_csv("Steps_revamping.csv", case.DataPath);

  PV = read_csv("PV_10MWh.csv",case.DataPath);                            # potenza da PV (0.75MW)         
  PV_production = vcat(PV,PV,PV,PV,PV,PV,PV,PV,PV,PV);                 #da aggiornare

  # Upload battery's characteristics
  Battery = set_battery_system(runMode, case);
  @unpack (grid_Capacity, min_SOC, energy_Capacity, power_Capacity, Eff_charge, Eff_discharge, DoD, NCycles) = Battery; 

  # DEFINE STATE VARIABLES - STATE OF CHARGES SOC [MWh]
  state_variables = define_state_variables(InputParameters, Battery)

  # Where and how to save the results
  FinalResPath= set_run_name(case, ResultPath, InputParameters)

end

#save input data
@timeit to "Save input" begin
    save(joinpath(FinalResPath,"CaseDetails.jld"), "case" ,case)
    save(joinpath(FinalResPath,"InputParameters.jld"), "InputParameters" ,InputParameters)
    save(joinpath(FinalResPath,"BatteryCharacteristics.jld"), "BatteryCharacteristics" ,Battery)
    save(joinpath(FinalResPath,"PowerPrices.jld"),"PowerPrices",Power_prices)
    save(joinpath(FinalResPath,"PVproduction.jld"),"PVprod",PV_production)
end

# DYNAMIC PROGRAMMING
if runMode.dynamicProgramming
    println("Solving Dynamic Pogramming")
    ResultsDP = DP(InputParameters, Battery, state_variables, runMode, Power_prices, PV_production, Battery_prices)   #configurations
    #save(joinpath(FinalResPath, "dp_Results.jld"), "dp_Results", ResultsDP) 
    else
    println("Solved without dynamic programming.")
end

# SAVE OTIMAL-PATH DATA IN EXCEL FILES
if runMode.excel_savings
  cartella = "C:\\Users\\Utente\\Desktop\\ASJA\\GORA 1.0\\Results"
  cd(cartella)
  data_saving(InputParameters,ResultsDP)
  println("Results saved")
else
  println("Solved without saving results in xlsx format.")
end



print(to)




