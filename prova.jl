using Statistics

struct optimalStage
    stage::Any
    optimalValue::Any
    price::Any
    currentSOC::Any
    nextSOC::Any
    charge::Any
    discharge::Any
    deg::Any
    netRev::Any
    batteryCost::Any
end

function saveOptimalValues(stage::Int64,optimalValue::Float64,price::Float64, curSt::Int64, nextSt::Int64, seg::Any, charge::Float64,discharge::Float64, deg::Float64, netRev::Float64 , batteryCost::Float64)
    optimalStage(stage, optimalValue, price, seg[curSt], seg[nextSt], charge, discharge ,deg, netRev, batteryCost)
end

NStages = 15
NStates = 21
seg = [1 0.95 0.90 0.85 0.80 0.75 0.70 0.65 0.60 0.55 0.5 0.45 0.40 0.35 0.30 0.25 0.20 0.15 0.10 0.05 0.00]
DoD = [0 0.25 0.5 0.75 1]
NCycles = [1500000 450000 180000 75000 36000 22000 15000 10500 8000 6200 5000 4400 3800 3400 3000 2700 2400 2100 1900 1800 1750]
Eff = 0.9
Hours=1

#Battery_cost = [175000 165000 155000 145000 135000 125000 115000 105000 95000 85000]
Battery_cost = [170 165 155 135 125 528 46 147 69.8 45.32 176.3 76.98 145 67.2 14.00]
prices = [15.34 25.96 63.15 51.64 12.35 15.34 25.96 63.15 51.64 12.35 15.34 25.96 63.15 51.64 12.35]

optimalValues=zeros(NStages+1,NStates);
#optimalValues[end,:] =seg[:]*Battery_cost[end];
optimalFromState=zeros(NStages,NStates);
val=zeros(NStages,NStates,NStates);
optimalPath =[]

charge=zeros(NStages,NStates,NStates);
discharge=zeros(NStages,NStates,NStates);
degradation =zeros(NStages,NStates,NStates);
gross_gain = zeros(NStages,NStates,NStates);
expenses= zeros(NStages,NStates,NStates);

for t=NStages:-1:1

    start=0
    final =0

    for i=1:NStates
        start =seg[i]
        
        for j=1:NStates
            final =seg[j]

            println("Stage $t starting point $start coming from $final")

            if final>start              #CHARGING PHASE
                charge[t,i,j] =abs(final-start)/(Hours*Eff)
                discharge[t,i,j] = 0
                degradation[t,i,j] = 0.5*abs(1/NCycles[i]-1/NCycles[j])
                #println("Charging phase charge", charge[t,i,j], " discharge ",discharge[t,i,j], "vdegradation", degradation[t,i,j])

            elseif final<start
                charge[t,i,j] = 0
                discharge[t,i,j] = abs(final-start)*Eff/Hours
                degradation[t,i,j] = 0.5*abs(1/NCycles[i]-1/NCycles[j])
                #println("Discharging phase charge", charge[t,i,j], " discharge ",discharge[t,i,j], " degradation", degradation[t,i,j])

            else
                charge[t,i,j] =abs(final-start)/(Hours*Eff)
                discharge[t,i,j] = 0
                degradation[t,i,j] = 0.5*abs(1/NCycles[i]-1/NCycles[j])
                #println("Idling phase charge", charge[t,i,j], " discharge ",discharge[t,i,j], " degradation", degradation[t,i,j])
            end

            val[t,i,j] = prices[t]*(discharge[t,i,j]-charge[t,i,j])-Battery_cost[t]*degradation[t,i,j]+optimalValues[t+1,j]
            gross_gain[t,i,j] =prices[t]*(discharge[t,i,j]-charge[t,i,j])
            expenses[t,i,j] = Battery_cost[t]*degradation[t,i,j]
            println("value ", val[t,i,j]," stage $t state $i coming from $j gross gain ", gross_gain[t,i,j], " cost deg ", expenses[t,i,j])
            println()
        end
        optimalValues[t,i] =findmax(val[t,i,:])[1]
        optimalFromState[t,i] = findmax(val[t,i,:])[2]
        println("Optimal value at stage $t state $i optimalValue", optimalValues[t,i], " coming from", optimalFromState[t,i])
        println()
        println()
    end
end

a = findmax(optimalValues[1,:])[2]

net_rev=0
tot_costs=0

let startingFrom=a, comingFrom=0
    for t=1:NStages
        comingFrom = Int(optimalFromState[t,startingFrom])

        optValue=optimalValues[t,startingFrom]
        ch = charge[t,startingFrom,comingFrom]
        dis = discharge[t,startingFrom,comingFrom]
        deg = degradation[t,startingFrom,comingFrom]
        pr = prices[t]
        rev = gross_gain[t,startingFrom,comingFrom]
        ex = expenses[t,startingFrom,comingFrom]
        println("Stage $t at state $startingFrom going to $comingFrom")

        push!(optimalPath,saveOptimalValues(t,optValue,pr,startingFrom,comingFrom,seg,ch,dis,deg,rev,ex))

        startingFrom=comingFrom
    end
end

#=

for t=1:NStages

    comingFrom = Int(optimalFromState[t,startingFrom])

    optValue=optimalValues[t,startingFrom]
    ch = charge[t,startingFrom,comingFrom]
    dis = discharge[t,startingFrom,comingFrom]
    deg = degradation[t,startingFrom, comingFrom]
    pr = prices[t]
    rev = gross_gain[t,startingFrom,comingFrom]
    ex = expenses[t,startingFrom,comingFrom]

    println("Stage $t at state $startingFrom going to $comingFrom")

    push!(optimalPath,saveOptimalValues(t,optValue,pr,startingFrom,comingFrom,seg,ch,dis,deg,rev,ex))

    startingFrom = comingFrom
end
=#

#show(io::IO,x::optimalStage) = print(io,"Stage:",x.stage," -> opVal = ",x.optimalValue," price = ",x.price," curSOC = ",x.currentSOC,", nextSOC = ",x.nextSOC,", charge = ",x.charge, ", discharge = ",x.discharge ,", netRevenues = ",x.netRev, ", batCost = ",x.batteryCost)



