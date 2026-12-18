local AI={}
AI.levels={
 Easy={.65,60,3,0},
 Normal={.40,90,5,.35},
 Hard={.25,120,8,.7},
 Nightmare={.15,150,12,1},
}
function AI.estimate(old,dt,speed,max,loss,gain,delay)
 if speed>17 then return math.max(0,old-loss*dt) end
 return math.min(max,old+gain*math.max(0,dt-delay))
end
function AI.choose(s)
 if s.block then return "Wait","Block spotted" end
 if s.danger and s.rageReady then return "RagingPace","Anticipated stun" end
 if s.danger then return "Back","Dodge windup" end
 if s.behead and s.lethal then return "Behead","Lethal opportunity" end
 if s.behead and s.tired and s.low then return "Behead","Both winded" end
 if s.gash and (s.recovery or s.juke or s.stationary) then
  return "GashingWound",s.recovery and "Punish recovery" or s.juke and "Predict crossover" or "Stationary target"
 end
 if s.bait and s.slash and not s.low then return "Bait","Testing early block" end
 if s.slash then return "Slash",s.low and "Estimated exhaustion" or "Target committed" end
 if s.rageReady and s.tired and s.distance>7 and s.distance<38 then return "RagingPace","Recover stamina" end
 return "Pursue","Closing distance"
end
return AI
