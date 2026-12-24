-- ==========================================
-- BOB SEQUENCE (CLEANED, SAME LOGIC)
-- ==========================================

	local LocalPlayer = game:GetService("Players").LocalPlayer
	local Character, HumanoidRootPart, Humanoid

	pcall(function()
		Character = LocalPlayer.Character
	end)
	pcall(function()
		HumanoidRootPart = Character.HumanoidRootPart
	end)
	pcall(function()
		Humanoid = Character.Humanoid
	end)

	if string.find(identifyexecutor(), "Xeno") or string.find(identifyexecutor(), "Solara") then
		local FixedFunctions = loadstring(game:HttpGet("https://raw.githubusercontent.com/Articles-Hub/ROBLOXScript/refs/heads/main/SCRIPT/Fix.lua"))()
		getgenv().fireclickdetector = FixedFunctions.fireclickdetector
		getgenv().fireproximityprompt = FixedFunctions.fireproximityprompt
	end

	local SelectGlove = function(g)
		repeat
			task.wait(0.1)
			fireclickdetector(workspace.Lobby[g]:FindFirstChildWhichIsA("ClickDetector", true))
		until LocalPlayer.leaderstats.Glove.Value == g
		task.wait(0.1)
	end

	local msghint = Instance.new("Hint")
	msghint.Parent = game:GetService("CoreGui")
	msghint.Text = "Getting ready... (1/4)"

	local existingBob = workspace:FindFirstChild("ÅBOB_" .. LocalPlayer.Name)
	if existingBob then
		existingBob:Destroy()
	end

	task.spawn(function()
		repeat
			task.wait()
			HumanoidRootPart:PivotTo(CFrame.new(-125, -5, 121))
			task.wait()
		until Humanoid.Health == 0
	end)

	task.wait(2.5) -- Waiting so that player gets locked here ( very important btw )
	msghint.Text = "Getting ready... (2/4)"
	SelectGlove("Counter")
	game:GetService("ReplicatedStorage").Counter:FireServer() -- This can set isinarena to true
	repeat task.wait() until Character.isInArena.Value == true

	msghint.Text = "Getting ready... (3/4)"
	SelectGlove("Screwdriver")
	game:GetService("ReplicatedStorage").GeneralAbility:FireServer() -- This anchors humanoidrootpart
	task.wait(1)

	msghint.Text = "Getting ready... (4/4)"
	SelectGlove("Replica")
	msghint.Text = "Waiting for bob... ( Just wait, can take 30+ seconds )"

	game:GetService("RunService").RenderStepped:Connect(function()
		game:GetService("GuiService"):ClearError()
		pcall(function()
			game:GetService("CoreGui").RobloxLoadingGUI:Destroy()
		end)
	end)

	for i = 1, 200000 do
		game:GetService("ReplicatedStorage").Duplicate:FireServer(true) -- Replica can't spawn with anchored humanoidrootpart
	end

	repeat task.wait() until workspace:FindFirstChild("ÅBOB_" .. LocalPlayer.Name) -- But bob can :)))
	msghint.Text = "Bob appeared. Rejoining to revert lags..."
	task.wait(3)

	while task.wait(0.05) do
		task.spawn(function()
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
	end
