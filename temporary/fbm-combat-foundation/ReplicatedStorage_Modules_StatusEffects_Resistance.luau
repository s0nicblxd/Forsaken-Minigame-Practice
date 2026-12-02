return {
	Data = {
		Duration = 10,
		MaxLevel = 10,
		Stackable = false,
		Description = "Makes you less susceptible to damage.\nEvery level of this status makes you receive 20% less damage."
	},
	Applied = function(p1) -- line: 11
		if game["Run Service"]:IsServer() and p1.Character then
			local num = tonumber(p1.Level * 20)

			if num then
				require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p1.Character, num, "ResistanceStatus", p1.Data.Duration)
			end
		end
	end,
	Removed = function(p2) -- line: 21
		if game["Run Service"]:IsServer() and p2.Character then
            local folder = p2.Character:FindFirstChild("ResistanceMultipliers")
            local multiplier = folder and folder:FindFirstChild("ResistanceStatus")
            if multiplier then multiplier:Destroy() end
		end
	end
}

