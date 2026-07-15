local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Modules.Net)

local module: {
	init: () -> any,
	initClient: () -> (),
	createGui: (playerGui: PlayerGui) -> (),
	updateStats: (payload: any) -> (),
	coinsLabel: TextLabel?,
	levelLabel: TextLabel?,
	priceLabel: TextLabel?
} = {} :: any

type StatsPayload = {
	Coins: number,
	Level: number,
	Multiplier: number,
	NextUpgradeCost: number,
	IsMaxLevel: boolean?,
}

local COLORS = {
	panel = Color3.fromRGB(30, 34, 48),
	accent = Color3.fromRGB(90, 170, 255),
	text = Color3.fromRGB(245, 245, 250),
	muted = Color3.fromRGB(170, 180, 200),
}

function module.init()
	if RunService:IsClient() then
		module.initClient()
	end
	return module
end

function module.initClient()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
	
	module.createGui(playerGui)
end

function module.createGui(playerGui: PlayerGui)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "EconomyGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundColor3 = COLORS.panel
	panel.BackgroundTransparency = 0.1
	panel.BorderSizePixel = 0
	panel.Position = UDim2.new(0, 16, 0, 16)
	panel.Size = UDim2.new(0, 300, 0, 150)
	panel.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = panel

	local stroke = Instance.new("UIStroke")
	stroke.Color = COLORS.accent
	stroke.Thickness = 2
	stroke.Parent = panel

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 12)
	padding.PaddingLeft = UDim.new(0, 14)
	padding.PaddingRight = UDim.new(0, 14)
	padding.Parent = panel

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = panel

	local function createLabel(name: string, bold: boolean): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 28)
		label.Font = if bold then Enum.Font.GothamBold else Enum.Font.Gotham
		label.TextSize = if bold then 22 else 18
		label.TextColor3 = if bold then COLORS.text else COLORS.muted
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Text = ""
		label.Parent = panel
		return label
	end

	local titleLabel = createLabel("TitleLabel", true)
	titleLabel.Text = "Mini Resource Collector"

	local coinsLabel = createLabel("CoinsLabel", false)
	coinsLabel.Text = "Coins: 0"
	module.coinsLabel = coinsLabel

	local levelLabel = createLabel("LevelLabel", false)
	levelLabel.Text = "Level: 1 | Multiplier: x1"
	module.levelLabel = levelLabel

	local priceLabel = createLabel("PriceLabel", false)
	priceLabel.Text = "Next Upgrade: 10 Coins"
	module.priceLabel = priceLabel


	Net.getStatsUpdateRemote().OnClientEvent:Connect(function(payload: StatsPayload)
		module.updateStats(payload)
	end)

	Net.getRequestStatsRemote():FireServer()
end

function module.updateStats(payload: StatsPayload)
	if typeof(payload) ~= "table" then
		return
	end

	if module.coinsLabel then
		module.coinsLabel.Text = string.format("Coins: %d", payload.Coins or 0)
	end

	if module.levelLabel then
		module.levelLabel.Text = string.format(
			"Level: %d | Multiplier: x%d",
			payload.Level or Config.STARTING_LEVEL,
			payload.Multiplier or 1
		)
	end

	if module.priceLabel then
		if payload.IsMaxLevel then
			module.priceLabel.Text = "Max level reached"
		else
			module.priceLabel.Text = string.format("Next Upgrade: %d Coins", payload.NextUpgradeCost or 0)
		end
	end
end

return module.init()
