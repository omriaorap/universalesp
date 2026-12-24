local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

--// SETTINGS
local AnimationEnabled = true
local CooldownEnabled = true

local DefaultHitCooldown = 0.3

--// FIND FIRST TOOL
local tool = character:FindFirstChildOfClass("Tool")

if not tool then
	warn("No equipped tool found!")
	return
end

local glove = tool:WaitForChild("Glove")
local humanoid = character:WaitForChild("Humanoid")

--// ADAPT TO GLOVE COOLDOWN
local function getGloveCooldown(): number
	local attr = glove:GetAttribute("Cooldown")
	if typeof(attr) == "number" and attr >= 0 then
		return attr
	end

	local toolAttr = tool:GetAttribute("Cooldown")
	if typeof(toolAttr) == "number" and toolAttr >= 0 then
		return toolAttr
	end

	local cooldownValue = glove:FindFirstChild("Cooldown") or tool:FindFirstChild("Cooldown")
	if cooldownValue and (cooldownValue:IsA("NumberValue") or cooldownValue:IsA("IntValue")) then
		return math.max(0, cooldownValue.Value)
	end

	return DefaultHitCooldown
end

--// LOAD ANIMATION
local slapTrack

if AnimationEnabled then
	local slapAnimation = ReplicatedStorage:WaitForChild("Slap")
	local animator = humanoid:WaitForChild("Animator")

	slapTrack = animator:LoadAnimation(slapAnimation)
end

--// COOLDOWNS
local lastHit = {}
local generalHitEvent = ReplicatedStorage:WaitForChild("GeneralHit")

--// TOUCH DETECTION
glove.Touched:Connect(function(hit: BasePart)
	if not hit or not hit:IsA("BasePart") then return end

	local target = hit.Parent
	if not target or target == character then return end

	local targetHumanoid = target:FindFirstChildOfClass("Humanoid")
	if not targetHumanoid then return end

	local arena = target:FindFirstChild("isInArena")
	if not arena or arena.Value ~= true then return end

	-- Check cooldown using the glove's current cooldown
	local now = os.clock()
	local activeCooldown = getGloveCooldown()

	if CooldownEnabled then
		if lastHit[target] and (now - lastHit[target]) < activeCooldown then
			return
		end

		lastHit[target] = now
	end

	-- Play animation
	if AnimationEnabled and slapTrack then
		if not slapTrack.IsPlaying then
			slapTrack:Play()
		end
	end

	-- Send any touched body part
	generalHitEvent:FireServer(hit)
end)

print("Automatic slap enabled:", tool.Name, "| Cooldown:", getGloveCooldown())
