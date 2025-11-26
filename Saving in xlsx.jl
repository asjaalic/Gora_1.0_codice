# EXCEL SAVINGS
using DataFrames
using XLSX

function data_saving(InputParameters::InputParam,ResultsDP::Results_dp)

    @unpack (NYears,NMonths, NHoursStep, NSteps, NStages, NStates,  Big)= InputParameters;
    @unpack (optimalPath,modeFinal) = ResultsDP;
    @unpack (Eff_charge, energy_Capacity) = Battery;

    hour=string(now())
    a=replace(hour,':'=> '-')

    nameF= " $a eff=$Eff_charge, $energy_Capacity MWh, high costs, N=$NStates"
    mkdir(nameF)
    cd(nameF)
    main=pwd()

    #optimalState=zeros(NStages+1)
    optimalSOC=zeros(NSteps+1);
    optimalChargeBattery=zeros(NSteps+1);
    optimalDischargeBattery=zeros(NSteps+1);
    optimalChargeGrid =zeros(NSteps+1);
    optimalDischargeGrid=zeros(NSteps+1);
    optimalDegradation=zeros(NSteps+1);
    PV=zeros(NSteps+1);
    price=zeros(NSteps+1);
    cost=zeros(NSteps+1);
    degradationCost=zeros(NSteps+1);
    netRevenues=zeros(NSteps+1);

    for t=1:NSteps
        optimalSOC[t]=optimalPath[t].currentSOC
        optimalChargeBattery[t]=optimalPath[t].charge
        optimalDischargeBattery[t]=optimalPath[t].discharge
        optimalChargeGrid[t]=optimalPath[t].fromGrid
        optimalDischargeGrid[t]=optimalPath[t].toGrid
        optimalDegradation[t]=optimalPath[t].deg
        PV[t]=optimalPath[t].PV
        price[t]=optimalPath[t].price
        cost[t]=optimalPath[t].bat
        degradationCost[t]=optimalPath[t].batteryCost
        netRevenues[t]=optimalPath[t].netRev
    end

    optimalSOC[end]=optimalPath[end].nextSOC;

    for t=1:NStages
        table=DataFrame()
        table[!,"Steps"]= Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])
        table[!,"Energy price €/MWh"] = price[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"SOC MWh"] = optimalSOC[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Charge Battery MW"] = optimalChargeBattery[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Discharge Battery MW"]= optimalDischargeBattery[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"PV production MW"] = PV[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Charge from Grid MW"] = optimalChargeGrid[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Discharge to Grid MW"] = optimalDischargeGrid[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Degradation MWh"] = optimalDegradation[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Cost battery €/MWh"] = cost[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Revamping Cost €"] = degradationCost[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]
        table[!,"Net Revenues €"] = netRevenues[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])]

        XLSX.writetable("Stage $t.xlsx", overwrite=true,
        results = (collect(DataFrames.eachcol(table)),DataFrames.names(table))
        )

    end


    net_revenues=zeros(NStages);
    Battery_cost=zeros(NStages);
    bat_deg =zeros(NStages);
    for t=1:NStages
        net_revenues[t]=sum(netRevenues[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])])
        Battery_cost[t]=sum(degradationCost[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])])
        bat_deg[t]= sum(optimalDegradation[Int(Steps_revamping[t])+1:Int(Steps_revamping[t+1])])
    end

    table1=DataFrame()
    table1[!,"Stage"]=1:NStages
    table1[!,"Net revenues €"]=net_revenues[:]
    table1[!,"Cost replacement €"]=Battery_cost[:]
    table1[!, "Battery degradation MWh"] =bat_deg[:]

    XLSX.writetable("Final values $energy_Capacity.xlsx", overwrite=true,
        results = (collect(DataFrames.eachcol(table1)),DataFrames.names(table1))
    )

    cd(main)



end






