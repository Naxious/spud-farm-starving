local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
local characterConnections = {}
local toolActivatedConnection = nil

local equippedTool = nil

local function methodCall(obj, methodName, ...)
	if obj and typeof(obj[methodName]) == "function" then
		obj[methodName](...)
	elseif obj then
		warn(`Tool Module {obj.Name} does not have method {methodName}`)
	else
		warn(`Tool Module is nil, cannot call method {methodName}`)
	end
end

local function characterAdded(character: Model)
	for _, connection in characterConnections do
		connection:Disconnect()
	end

	local toolListener = character.ChildAdded:Connect(function(child)
		assert(not equippedTool, "A tool is already equipped. Unequip it before equipping another.")

		if not child:IsA("Tool") then
			return
		end
		equippedTool = child

		local toolModuleName = child:GetAttribute("ToolModuleName")

		local toolModule = toolModuleName and script:FindFirstChild(toolModuleName)
		if not toolModule or not toolModule:IsA("ModuleScript") then
			warn(`Tool module {toolModuleName} not found for tool {child.Name}.`)
			return
		end

		local requiredToolModule = require(toolModule)

		methodCall(requiredToolModule, "OnEquip", localPlayer, child)

		toolActivatedConnection = child.Activated:Connect(function()
			if not equippedTool then
				return
			end

			methodCall(requiredToolModule, "OnActivate", localPlayer, child)
		end)
	end)

	local toolRemovedListener = character.ChildRemoved:Connect(function(child)
		if not (child == equippedTool) then
			return
		end
		equippedTool = nil

		local toolModuleName = child:GetAttribute("ToolModuleName")

		local toolModule = toolModuleName and script:FindFirstChild(toolModuleName)
		if not toolModule or not toolModule:IsA("ModuleScript") then
			warn(`Tool module {toolModuleName} not found for tool {child.Name}.`)
			return
		end

		local requiredToolModule = require(toolModule)

		methodCall(requiredToolModule, "OnUnequip", localPlayer, child)

		if toolActivatedConnection then
			toolActivatedConnection:Disconnect()
			toolActivatedConnection = nil
		end
	end)

	table.insert(characterConnections, toolListener)
	table.insert(characterConnections, toolRemovedListener)
end

local ToolHandler = {}

function ToolHandler:Init()
	if localPlayer.Character then
		characterAdded(localPlayer.Character)
	end

	localPlayer.CharacterAdded:Connect(function(character)
		characterAdded(character)
	end)
end

return ToolHandler
