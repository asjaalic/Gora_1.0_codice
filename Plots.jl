# PLOTS
function plotPath(InputParameters::InputParam,ResultsDP::Results_dp,state_variables::states)

    
    @unpack (NYears,NMonths, NHoursStep, NSteps, NStages, NStates, NHoursStage, Big)= InputParameters;
    @unpack (optimalPath,modeFinal) = ResultsDP;
    @unpack (seg) = state_variables

    optimalSOC=zeros(NSteps+1)
    charge_battery = zeros(NSteps)
    discharge_battery = zeros(NSteps)
    charge_grid = zeros(NSteps)
    discharge_grid = zeros(NSteps)
    pv = zeros(NSteps)

    for t=1:NSteps
        optimalSOC[t]= optimalPath[t].currentSOC
        charge_battery[t] = optimalPath[t].charge
        discharge_battery[t] = optimalPath[t].discharge
        charge_grid[t] = optimalPath[t].fromGrid
        discharge_grid[t] = optimalPath[t].toGrid
        pv[t] = optimalPath[t].PV
    end
    optimalSOC[end]= optimalPath[end].nextSOC

    # PL0TTING OPTIMAL SOC FOR ALL PLANING PERIOD
    x=range(1, NSteps+1, length=NSteps+1)
    t1=plot(x,optimalSOC,label = "Optimal SOC", xlabel= "Steps",ylabel="SOC MWh", lc=:blue,size =(1500,600),yflip = false, show=true)
    display(t1)

    # PLOTTING CHARGE/DISCHARGE for BATTERY
    x1=range(1, NSteps, length=NSteps)
    t2=plot(x1,charge_battery-discharge_battery,label = "Charge-discharge", xlabel= "Steps",ylabel="Charge-discharge MW", lc=:blue,size =(1500,600),yflip = false, show=true)
    display(t2)
  
    #PLOTTING GRDI EXCHANGE
    x2=range(1, NSteps, length=NSteps)
    t3=plot(x2,charge_grid-discharge_grid,label = "Charge-discharge GRID", xlabel= "Steps",ylabel="Charge-discharge MW", lc=:blue,size =(1500,600),yflip = false, show=true)
    display(t3)

    savefig(t1, "Optimal SOC $modeFinal, $NSteps steps $NStates states.png")
    savefig(t2, "Charge-discharge $modeFinal, $NSteps steps $NStates states.png")
    savefig(t3, "Charge-discharge GRID $modeFinal, $NSteps steps $NStates states.png")

end
