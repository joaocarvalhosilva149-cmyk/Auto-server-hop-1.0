--[[ Auto Server Hopper v1.0 - Troca de servidor automática a cada 15 minutos --]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer

local ativo = true
local intervalo = 900 -- 15 minutos em segundos (15 * 60)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "ServerHopperGUI"
gui.Parent = player:WaitForChild("PlayerGui")

-- Botão flutuante (minimizado)
local floatingBtn = Instance.new("ImageButton")
floatingBtn.Size = UDim2.new(0, 50, 0, 50)
floatingBtn.Position = UDim2.new(0, 20, 0, 100)
floatingBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
floatingBtn.Image = "rbxassetid://3926305904"
floatingBtn.ImageColor3 = Color3.fromRGB(0, 255, 200)
floatingBtn.Visible = false
floatingBtn.Parent = gui

local floatingCorner = Instance.new("UICorner")
floatingCorner.CornerRadius = UDim.new(1, 0)
floatingCorner.Parent = floatingBtn

-- Interface principal
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 280, 0, 180)
mainFrame.Position = UDim2.new(0.5, -140, 0.5, -90)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BackgroundTransparency = 0.08
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local border = Instance.new("Frame")
border.Size = UDim2.new(1, 0, 1, 0)
border.BackgroundTransparency = 1
border.BorderSizePixel = 2
border.BorderColor3 = Color3.fromRGB(0, 255, 200)
border.Parent = mainFrame

-- Barra de título
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundTransparency = 1
titleBar.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 0, 35)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🔄 Auto Server Hopper"
title.TextColor3 = Color3.fromRGB(0, 255, 200)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextYAlignment = Enum.TextYAlignment.Center
title.Parent = titleBar

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -40, 0, 3)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
minimizeBtn.Text = "−"
minimizeBtn.TextColor3 = Color3.fromRGB(0, 255, 200)
minimizeBtn.TextSize = 20
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = titleBar

local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 6)
minimizeCorner.Parent = minimizeBtn

-- Botão ativar/desativar
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 240, 0, 45)
toggleBtn.Position = UDim2.new(0.5, -120, 0, 55)
toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 100)
toggleBtn.Text = "🟢 ATIVADO - Trocando a cada 15 min"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 12
toggleBtn.Font = Enum.Font.GothamSemibold
toggleBtn.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleBtn

-- Status
local statusFrame = Instance.new("Frame")
statusFrame.Size = UDim2.new(0, 240, 0, 45)
statusFrame.Position = UDim2.new(0.5, -120, 0, 115)
statusFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
statusFrame.BackgroundTransparency = 0.5
statusFrame.Parent = mainFrame

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 8)
statusCorner.Parent = statusFrame

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(1, -10, 1, -10)
statusText.Position = UDim2.new(0, 5, 0, 5)
statusText.BackgroundTransparency = 1
statusText.Text = "✅ Próxima troca em 15:00"
statusText.TextColor3 = Color3.fromRGB(200, 200, 200)
statusText.TextSize = 11
statusText.TextWrapped = true
statusText.Font = Enum.Font.Gotham
statusText.Parent = statusFrame

-- Notificação flutuante
local notifFrame = Instance.new("Frame")
notifFrame.Size = UDim2.new(0, 260, 0, 40)
notifFrame.Position = UDim2.new(1, -280, 0, 60)
notifFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
notifFrame.BackgroundTransparency = 0.1
notifFrame.Visible = false
notifFrame.Parent = gui

local notifCorner = Instance.new("UICorner")
notifCorner.CornerRadius = UDim.new(0, 8)
notifCorner.Parent = notifFrame

local notifText = Instance.new("TextLabel")
notifText.Size = UDim2.new(1, -10, 1, -10)
notifText.Position = UDim2.new(0, 5, 0, 5)
notifText.BackgroundTransparency = 1
notifText.Text = ""
notifText.TextColor3 = Color3.fromRGB(0, 255, 200)
notifText.TextSize = 11
notifText.Font = Enum.Font.Gotham
notifText.Parent = notifFrame

local function mostrarNotificacao(msg)
    notifText.Text = msg
    notifFrame.Visible = true
    task.wait(2.5)
    notifFrame.Visible = false
end

-- Função para trocar de servidor
local function trocarServidor()
    if not ativo then return end
    
    mostrarNotificacao("🔄 Trocando de servidor...")
    statusText.Text = "🔄 Trocando de servidor..."
    
    -- Aguarda um momento para garantir que a notificação apareça
    task.wait(0.5)
    
    -- Pega o ID do jogo atual
    local placeId = game.PlaceId
    
    -- Teleporta para um servidor aleatório
    TeleportService:Teleport(placeId)
end

-- Contador regressivo
local loopTask
local tempoRestante = intervalo

local function atualizarStatus()
    local minutos = math.floor(tempoRestante / 60)
    local segundos = tempoRestante % 60
    local tempoStr = string.format("%02d:%02d", minutos, segundos)
    
    if ativo then
        statusText.Text = "✅ Próxima troca em " .. tempoStr
    else
        statusText.Text = "⏸️ Sistema pausado"
    end
end

local function iniciarLoop()
    if loopTask then task.cancel(loopTask) end
    
    loopTask = task.spawn(function()
        while ativo do
            tempoRestante = intervalo
            
            -- Contagem regressiva
            while ativo and tempoRestante > 0 do
                atualizarStatus()
                task.wait(1)
                tempoRestante = tempoRestante - 1
            end
            
            -- Se ainda estiver ativo, troca de servidor
            if ativo then
                trocarServidor()
                -- O script para aqui porque o jogador vai ser teleportado
                break
            end
        end
    end)
end

-- Toggle ligar/desligar
toggleBtn.MouseButton1Click:Connect(function()
    ativo = not ativo
    
    if ativo then
        toggleBtn.Text = "🟢 ATIVADO - Trocando a cada 15 min"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 100)
        tempoRestante = intervalo
        iniciarLoop()
        mostrarNotificacao("✅ Auto Server Hopper ATIVADO")
        atualizarStatus()
    else
        toggleBtn.Text = "🔴 DESATIVADO"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
        if loopTask then task.cancel(loopTask) end
        statusText.Text = "⏸️ Sistema pausado"
        mostrarNotificacao("❌ Auto Server Hopper DESATIVADO")
    end
end)

-- Minimizar/Restaurar
local minimizado = false

minimizeBtn.MouseButton1Click:Connect(function()
    minimizado = not minimizado
    mainFrame.Visible = not minimizado
    floatingBtn.Visible = minimizado
    
    if minimizado then
        mostrarNotificacao("📌 Minimizado")
    else
        mostrarNotificacao("📂 Restaurado")
    end
end)

floatingBtn.MouseButton1Click:Connect(function()
    minimizado = false
    mainFrame.Visible = true
    floatingBtn.Visible = false
    mostrarNotificacao("📂 Interface restaurada")
end)

-- Arrastar interface principal
local dragging = false
local dragStart, frameStart

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        frameStart = mainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            frameStart.X.Scale, 
            frameStart.X.Offset + delta.X,
            frameStart.Y.Scale, 
            frameStart.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Arrastar botão flutuante
local floatDragging = false
local floatDragStart, floatFrameStart

floatingBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        floatDragging = true
        floatDragStart = input.Position
        floatFrameStart = floatingBtn.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if floatDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - floatDragStart
        floatingBtn.Position = UDim2.new(
            floatFrameStart.X.Scale,
            floatFrameStart.X.Offset + delta.X,
            floatFrameStart.Y.Scale,
            floatFrameStart.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        floatDragging = false
    end
end)

-- Animação da borda
task.spawn(function()
    while true do
        for i = 0, 1, 0.05 do
            local t = 0.5 + math.sin(i * math.pi) * 0.5
            local cor = Color3.fromRGB(0, 255 * t, 200 * (1 - t))
            border.BorderColor3 = cor
            if floatingBtn.Visible then
                floatingBtn.ImageColor3 = cor
            end
            task.wait(0.05)
        end
    end
end)

-- Inicialização
task.spawn(function()
    task.wait(1)
    mostrarNotificacao("🚀 Auto Server Hopper carregado!")
    mostrarNotificacao("⏰ Primeira troca em 15 minutos")
    iniciarLoop()
    atualizarStatus()
end)

print("✅ Auto Server Hopper v1.0 - Troca de servidor automática a cada 15 minutos")
