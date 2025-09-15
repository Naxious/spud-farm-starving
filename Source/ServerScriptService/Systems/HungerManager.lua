local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PlayerData = require(ServerScriptService.Systems.PlayerData)

local CHECK_INTERVAL = 1
local BASE_DRAIN = 1 -- Hunger drained per interval
local TIME_TO_STARVE = 60 * 5 -- Time in seconds before player dies from starvation

local HungerManager = {
	Priority = 1,
	Name = "HungerManager",
	Icon = "🥔",
}

function HungerManager:ResetHunger(player: Player)
	local profile = PlayerData:GetProfile(player).Data
	if not profile then
		return
	end

	profile.Stats.Hunger.Current = profile.Stats.Hunger.Max
	profile.Starving = false
	profile.StartedStarvingAt = nil
end

function HungerManager:UpdateHunger(player: Player)
	local profile = PlayerData:GetProfile(player).Data
	if not profile then
		return
	end

	local hungerDrain =
		math.clamp(math.floor((BASE_DRAIN - profile.Heartiness * 0.01) * 100 + 0.5) / 100, 0.01, BASE_DRAIN)
	-- print(`drain rate: {hungerDrain}`)
	profile.Stats.Hunger.Current = math.clamp(
		math.floor((profile.Stats.Hunger.Current - hungerDrain) * 100 + 0.5) / 100,
		0,
		profile.Stats.Hunger.Max
	)
	-- print(`{player.Name}'s hunger is now {profile.Stats.Hunger.Current}`)

	if profile.Stats.Hunger.Current <= 0 then
		profile.Starving = true
	else
		profile.Starving = false
	end

	if profile.Starving then
		if not profile.StartedStarvingAt then
			profile.StartedStarvingAt = os.time()
			print(`{player.Name} has started starving.`)
		end

		if os.time() - (profile.StartedStarvingAt or os.time()) >= TIME_TO_STARVE then
			print(`{player.Name} has died from starvation!`)
			-- TODO: Handle player death
			-- For now, just reset hunger
			HungerManager:ResetHunger(player)
		end
	else
		profile.StartedStarvingAt = nil
	end
end

function HungerManager:Init()
	local checkCount = 0
	RunService.Heartbeat:Connect(function(deltaTime)
		checkCount += deltaTime
		if checkCount < CHECK_INTERVAL then
			return
		end
		checkCount -= CHECK_INTERVAL

		for _, player in Players:GetPlayers() do
			HungerManager:UpdateHunger(player)
		end
	end)
end

return HungerManager
