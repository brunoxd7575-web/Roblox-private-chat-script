--[[ 
  PRIVATE CHAT - LOCAL SCRIPT
  Só quem tem este script consegue usar o chat
  Requer um RemoteEvent chamado "PrivateChatEvent" em ReplicatedStorage
--]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local EVENT = ReplicatedStorage:WaitForChild("PrivateChatEvent")

local SECRET_KEY = "CHAT_SECRETO_123" -- mesma chave do servidor

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "PrivateChatGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Parent = gui
main.Size = UDim2.new(0, 450, 0, 250)
main.Position = UDim2.new(0, 10, 1, -260)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
main.BorderSizePixel = 0

local corner = Instance.new("UICorner", main)
corner.CornerRadius = UDim.new(0, 10)

-- Área das mensagens
local messagesFrame = Instance.new("ScrollingFrame")
messagesFrame.Parent = main
messagesFrame.Size = UDim2.new(1, -10, 1, -55)
messagesFrame.Position = UDim2.new(0, 5, 0, 5)
messagesFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
messagesFrame.ScrollBarImageTransparency = 0.2
messagesFrame.BackgroundTransparency = 1

local layout = Instance.new("UIListLayout")
layout.Parent = messagesFrame
layout.Padding = UDim.new(0, 6)

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	messagesFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
	messagesFrame.CanvasPosition = Vector2.new(
		0,
		math.max(0, messagesFrame.CanvasSize.Y.Offset - messagesFrame.AbsoluteWindowSize.Y)
	)
end)

-- Caixa de texto
local box = Instance.new("TextBox")
box.Parent = main
box.Size = UDim2.new(1, -10, 0, 40)
box.Position = UDim2.new(0, 5, 1, -45)
box.PlaceholderText = "Digite uma mensagem..."
box.ClearTextOnFocus = false
box.TextSize = 14
box.TextColor3 = Color3.new(1, 1, 1)
box.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
box.BorderSizePixel = 0

local boxCorner = Instance.new("UICorner", box)
boxCorner.CornerRadius = UDim.new(0, 8)

-- Função para adicionar mensagem
local function addMessage(sender, text)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -10, 0, 20)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextSize = 14
	label.Text = sender .. ": " .. text
	label.Parent = messagesFrame
end

-- Enviar mensagem (Enter)
box.FocusLost:Connect(function(enter)
	if enter and box.Text ~= "" then
		EVENT:FireServer(SECRET_KEY, box.Text)
		box.Text = ""
	end
end)

-- Receber mensagem
EVENT.OnClientEvent:Connect(function(sender, text)
	addMessage(sender, text)
end)

-- Atalho "/" igual chat normal
UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.Slash then
		box:CaptureFocus()
	end
end)
