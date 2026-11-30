local Maps={Needed={}}
function Maps:GetWins()return {Survivor=0,Killer=0}end
function Maps:IsUnlocked(_,name)return type(name)=="string"end
function Maps:GetPlayableMaps()return {}end
return Maps
