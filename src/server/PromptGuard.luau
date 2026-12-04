-- PromptGuard.luau
-- Makes a ProximityPrompt's hold time count on the server. Roblox only makes
-- honest players hold the button; a cheat can fire Triggered straight away.
-- Watch(prompt) returns a check to call first thing in Triggered: it's true
-- only if this player started holding at least HoldDuration ago (minus a small
-- allowance for lag), so steals can't skip the hold or the owner's warning.

local PromptGuard = {}

local SLACK = 0.25 -- seconds of lag allowance
local MAX_AGE = 10 -- a hold that started longer ago than this doesn't count

function PromptGuard.Watch(prompt: ProximityPrompt): (Player) -> boolean
	local began: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
	prompt.PromptButtonHoldBegan:Connect(function(player)
		began[player] = os.clock()
	end)
	return function(player: Player): boolean
		if prompt.HoldDuration <= 0 then
			return true
		end
		local started = began[player]
		began[player] = nil
		if not started then
			return false
		end
		local held = os.clock() - started
		return held >= prompt.HoldDuration - SLACK and held <= prompt.HoldDuration + MAX_AGE
	end
end

return PromptGuard
