-- ФИОЛЕТОВОЕ МЕНЮ AURORA С ЧАМСАМИ НА ЛЕГЕНДАРНЫЕ ПРЕДМЕТЫ (по жёлтому тексту)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local keyAlreadyEntered = _G.AuroraKeyEntered == true

pcall(function()
	if PlayerGui:FindFirstChild("PurpleMenuSystem") then PlayerGui.PurpleMenuSystem:Destroy() end
end)

-- ЦВЕТА
local colors = {
	bgDeep      = Color3.fromRGB(10, 5, 20),
	bgGlass     = Color3.fromRGB(18, 12, 30),
	bgHeader    = Color3.fromRGB(25, 18, 40),
	neonPurple  = Color3.fromRGB(160, 50, 255),
	neonMagenta = Color3.fromRGB(220, 40, 200),
	neonLavender= Color3.fromRGB(180, 130, 255),
	neonViolet  = Color3.fromRGB(120, 30, 220),
	textLight   = Color3.fromRGB(245, 230, 255),
	textDim     = Color3.fromRGB(170, 140, 210),
	separator   = Color3.fromRGB(45, 45, 65),
}

-- ========== СИСТЕМА ЧАМСОВ (легендарные предметы по жёлтому тексту) ==========
local chamsEnabled = false
local highlightedObjects = {} -- таблица модель -> Highlight
local descendantConnection = nil

-- Функция определения жёлтого цвета (RGB: красный и зелёный > 0.7, синий < 0.4)
local function isYellowColor(color)
	return color.R > 0.7 and color.G > 0.7 and color.B < 0.4
end

-- Поиск модели-владельца для GUI (поднимаемся вверх, пока не найдём модель, не принадлежащую игроку)
local function findItemModel(guiObject)
	local current = guiObject.Parent
	while current and current ~= workspace do
		if current:IsA("Model") then
			-- Не подсвечиваем персонажей игроков
			if not Players:GetPlayerFromCharacter(current) then
				return current
			end
		end
		current = current.Parent
	end
	return nil
end

-- Применить чамсы к модели
local function applyChams(model)
	if highlightedObjects[model] then return end
	local highlight = Instance.new("Highlight")
	highlight.Parent = model
	highlight.FillColor = Color3.fromRGB(255, 215, 0) -- золотой
	highlight.OutlineColor = Color3.fromRGB(255, 100, 0) -- оранжевый
	highlight.FillTransparency = 0.5
	highlight.OutlineTransparency = 0.2
	highlightedObjects[model] = highlight
end

-- Удалить чамсы с модели
local function removeChams(model)
	local hl = highlightedObjects[model]
	if hl then hl:Destroy() end
	highlightedObjects[model] = nil
end

-- Очистить все чамсы
local function clearAllChams()
	for model, hl in pairs(highlightedObjects) do
		pcall(function() hl:Destroy() end)
	end
	highlightedObjects = {}
end

-- Обработка одного текстового объекта
local function processTextObject(textObj)
	if not (textObj:IsA("TextLabel") or textObj:IsA("TextButton") or textObj:IsA("TextBox")) then
		return
	end
	if isYellowColor(textObj.TextColor3) then
		local model = findItemModel(textObj)
		if model then
			applyChams(model)
		end
	end
end

-- Сканирование всех существующих объектов в игре
local function scanAllTextObjects()
	for _, obj in ipairs(game:GetDescendants()) do
		if chamsEnabled then
			processTextObject(obj)
		end
	end
end

-- Остановка сканирования
local function stopChamsScan()
	if descendantConnection then
		descendantConnection:Disconnect()
		descendantConnection = nil
	end
end

-- Запуск системы чамсов
local function startChams()
	stopChamsScan()
	clearAllChams()
	scanAllTextObjects()
	descendantConnection = game.DescendantAdded:Connect(function(desc)
		if chamsEnabled then
			task.wait(0.3) -- задержка для полной инициализации объекта
			processTextObject(desc)
		end
	end)
end

-- Полная остановка чамсов
local function stopChams()
	stopChamsScan()
	clearAllChams()
end

-- Переключение чамсов (вызывается из GUI)
local function toggleChams(enable)
	chamsEnabled = enable
	if enable then
		startChams()
	else
		stopChams()
	end
end

-- ========== РАЗМЕРЫ И ОКНО ВХОДА ==========
local W = 600
local HEADER_H = 72
local CONTENT_H = 420
local PAD = 22

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PurpleMenuSystem"
ScreenGui.ResetOnSpawn = false
ScreenGui.Enabled = false
ScreenGui.Parent = PlayerGui

-- (остальная часть скрипта с окном входа, шапкой и т.д. такая же, как у вас)
-- Я сокращу дублирование и сразу перейду к изменениям, но для полноты приведу полный код.

-- ========== ОКНО ВХОДА ==========
local loginFrame = Instance.new("Frame")
loginFrame.Size = UDim2.new(0, W, 0, 300)
loginFrame.BackgroundColor3 = colors.bgGlass
loginFrame.BackgroundTransparency = 0.15
loginFrame.BorderSizePixel = 0
loginFrame.Parent = ScreenGui
local loginCorner = Instance.new("UICorner")
loginCorner.CornerRadius = UDim.new(0, 28)
loginCorner.Parent = loginFrame
local loginOutline = Instance.new("UIStroke")
loginOutline.Color = colors.neonPurple
loginOutline.Thickness = 2.5
loginOutline.Transparency = 0.3
loginOutline.Parent = loginFrame

local loginTitle = Instance.new("TextLabel")
loginTitle.Size = UDim2.new(1, 0, 0, 60)
loginTitle.Position = UDim2.new(0, 0, 0, 20)
loginTitle.BackgroundTransparency = 1
loginTitle.Text = "✦  AURORA  ✦"
loginTitle.TextColor3 = colors.neonLavender
loginTitle.TextSize = 28
loginTitle.Font = Enum.Font.GothamBold
loginTitle.TextXAlignment = Enum.TextXAlignment.Center
loginTitle.Parent = loginFrame

local loginSub = Instance.new("TextLabel")
loginSub.Size = UDim2.new(1, 0, 0, 30)
loginSub.Position = UDim2.new(0, 0, 0, 80)
loginSub.BackgroundTransparency = 1
loginSub.Text = "enter access key"
loginSub.TextColor3 = colors.textDim
loginSub.TextSize = 14
loginSub.Font = Enum.Font.Gotham
loginSub.TextXAlignment = Enum.TextXAlignment.Center
loginSub.Parent = loginFrame

local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(0.6, 0, 0, 45)
inputBox.Position = UDim2.new(0.2, 0, 0, 130)
inputBox.BackgroundColor3 = Color3.fromRGB(15, 10, 25)
inputBox.BackgroundTransparency = 0.4
inputBox.BorderSizePixel = 0
inputBox.Text = ""
inputBox.TextColor3 = colors.textLight
inputBox.TextSize = 20
inputBox.Font = Enum.Font.GothamBold
inputBox.TextXAlignment = Enum.TextXAlignment.Center
inputBox.PlaceholderText = "•••"
inputBox.PlaceholderColor3 = colors.textDim
inputBox.ClearTextOnFocus = false
inputBox.Parent = loginFrame
local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 12)
inputCorner.Parent = inputBox
local inputStroke = Instance.new("UIStroke")
inputStroke.Color = colors.neonPurple
inputStroke.Thickness = 1.5
inputStroke.Transparency = 0.5
inputStroke.Parent = inputBox

local submitBtn = Instance.new("TextButton")
submitBtn.Size = UDim2.new(0.4, 0, 0, 45)
submitBtn.Position = UDim2.new(0.3, 0, 0, 195)
submitBtn.BackgroundColor3 = colors.neonPurple
submitBtn.BackgroundTransparency = 0.3
submitBtn.BorderSizePixel = 0
submitBtn.Text = "UNLOCK"
submitBtn.TextColor3 = colors.textLight
submitBtn.TextSize = 18
submitBtn.Font = Enum.Font.GothamBold
submitBtn.Parent = loginFrame
local submitCorner = Instance.new("UICorner")
submitCorner.CornerRadius = UDim.new(0, 12)
submitCorner.Parent = submitBtn
submitBtn.MouseEnter:Connect(function()
	TweenService:Create(submitBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
end)
submitBtn.MouseLeave:Connect(function()
	TweenService:Create(submitBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
end)

local closeLoginBtn = Instance.new("TextButton")
closeLoginBtn.Size = UDim2.new(0, 40, 0, 40)
closeLoginBtn.Position = UDim2.new(1, -50, 0, 15)
closeLoginBtn.BackgroundTransparency = 1
closeLoginBtn.Text = "✕"
closeLoginBtn.TextColor3 = colors.textDim
closeLoginBtn.TextSize = 24
closeLoginBtn.Font = Enum.Font.GothamBold
closeLoginBtn.Parent = loginFrame

-- ========== ОСНОВНОЕ МЕНЮ ==========
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, W, 0, HEADER_H + CONTENT_H)
mainFrame.BackgroundColor3 = colors.bgGlass
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 0
mainFrame.Parent = ScreenGui
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 28)
mainCorner.Parent = mainFrame
local mainOutline1 = Instance.new("UIStroke")
mainOutline1.Color = colors.neonPurple
mainOutline1.Thickness = 2.5
mainOutline1.Transparency = 0.3
mainOutline1.Parent = mainFrame
local mainOutline2 = Instance.new("UIStroke")
mainOutline2.Color = colors.neonMagenta
mainOutline2.Thickness = 1.5
mainOutline2.Transparency = 0.7
mainOutline2.Parent = mainFrame

local mainInner = Instance.new("Frame")
mainInner.Size = UDim2.new(1, -6, 1, -6)
mainInner.Position = UDim2.new(0, 3, 0, 3)
mainInner.BackgroundColor3 = colors.bgGlass
mainInner.BackgroundTransparency = 0.8
mainInner.BorderSizePixel = 0
mainInner.Parent = mainFrame
local mainInnerCorner = Instance.new("UICorner")
mainInnerCorner.CornerRadius = UDim.new(0, 24)
mainInnerCorner.Parent = mainInner

-- ШАПКА
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, HEADER_H)
header.BackgroundColor3 = colors.bgHeader
header.BackgroundTransparency = 0.3
header.BorderSizePixel = 0
header.Parent = mainFrame
local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 28)
headerCorner.Parent = header

-- Аватар
local avatarFrame = Instance.new("Frame")
avatarFrame.Size = UDim2.new(0, 56, 0, 56)
avatarFrame.Position = UDim2.new(0, PAD, 0.5, -28)
avatarFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)
avatarFrame.BackgroundTransparency = 0.2
avatarFrame.BorderSizePixel = 0
avatarFrame.Parent = header
local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(0, 14)
avatarCorner.Parent = avatarFrame
local avatarStroke = Instance.new("UIStroke")
avatarStroke.Color = colors.neonPurple
avatarStroke.Thickness = 2
avatarStroke.Transparency = 0.5
avatarStroke.Parent = avatarFrame
local avatarImg = Instance.new("ImageLabel")
avatarImg.Size = UDim2.new(1, -6, 1, -6)
avatarImg.Position = UDim2.new(0, 3, 0, 3)
avatarImg.BackgroundTransparency = 1
avatarImg.Parent = avatarFrame
local imgCorner = Instance.new("UICorner")
imgCorner.CornerRadius = UDim.new(0, 11)
imgCorner.Parent = avatarImg
local userId = Players.LocalPlayer.UserId
local avatarUrl = "https://www.roblox.com/headshot-thumbnail/image?userId="..userId.."&width=150&height=150&format=png"
pcall(function() avatarUrl = Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
avatarImg.Image = avatarUrl

-- Заголовок
local mainTitle = Instance.new("TextLabel")
mainTitle.Size = UDim2.new(1, -PAD*2 - 80, 1, 0)
mainTitle.Position = UDim2.new(0, PAD + 70, 0, 0)
mainTitle.BackgroundTransparency = 1
mainTitle.Text = "✦  AURORA  ✦"
mainTitle.TextColor3 = colors.neonLavender
mainTitle.TextSize = 26
mainTitle.Font = Enum.Font.GothamBold
mainTitle.TextXAlignment = Enum.TextXAlignment.Left
mainTitle.TextYAlignment = Enum.TextYAlignment.Center
mainTitle.Parent = header

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -PAD*2 - 80, 0, 22)
sub.Position = UDim2.new(0, PAD + 70, 0.6, 0)
sub.BackgroundTransparency = 1
sub.Text = "purple nebula edition"
sub.TextColor3 = colors.textDim
sub.TextSize = 13
sub.Font = Enum.Font.Gotham
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = header

-- INSERT надпись
local insertLabel = Instance.new("TextLabel")
insertLabel.Size = UDim2.new(0, 120, 1, 0)
insertLabel.Position = UDim2.new(1, -130, 0, 0)
insertLabel.BackgroundTransparency = 1
insertLabel.Text = "✧ INSERT ✧"
insertLabel.TextColor3 = colors.neonMagenta
insertLabel.TextSize = 16
insertLabel.Font = Enum.Font.GothamBold
insertLabel.TextXAlignment = Enum.TextXAlignment.Right
insertLabel.TextYAlignment = Enum.TextYAlignment.Center
insertLabel.Parent = header
task.spawn(function()
	while true do
		for _, trans in ipairs({0.2,0.7,0.2}) do
			TweenService:Create(insertLabel, TweenInfo.new(1), {TextTransparency = trans}):Play()
			task.wait(1)
		end
	end
end)

-- Анимированная линия
local magicLine = Instance.new("Frame")
magicLine.Size = UDim2.new(1, -PAD*2, 0, 3)
magicLine.Position = UDim2.new(0, PAD, 1, -3)
magicLine.BackgroundColor3 = colors.neonPurple
magicLine.BorderSizePixel = 0
magicLine.Parent = header
local lineGrad = Instance.new("UIGradient")
lineGrad.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, colors.neonViolet),
	ColorSequenceKeypoint.new(0.3, colors.neonMagenta),
	ColorSequenceKeypoint.new(0.7, colors.neonLavender),
	ColorSequenceKeypoint.new(1, colors.neonViolet)
}
lineGrad.Parent = magicLine
task.spawn(function()
	local offset = 0
	while true do
		offset = (offset + 0.015) % 1
		lineGrad.Offset = Vector2.new(offset, 0)
		task.wait(0.05)
	end
end)

-- ========== НИЖНЯЯ ПАНЕЛЬ (название игры) ==========
local bottomBar = Instance.new("Frame")
bottomBar.Size = UDim2.new(1, 0, 0, 42)
bottomBar.Position = UDim2.new(0, 0, 1, -42)
bottomBar.BackgroundColor3 = Color3.fromRGB(12, 6, 22)
bottomBar.BackgroundTransparency = 0.6
bottomBar.BorderSizePixel = 0
bottomBar.Parent = mainFrame
local bottomBarCorner = Instance.new("UICorner")
bottomBarCorner.CornerRadius = UDim.new(0, 12)
bottomBarCorner.Parent = bottomBar

local topLine = Instance.new("Frame")
topLine.Size = UDim2.new(1, -PAD*2, 0, 1)
topLine.Position = UDim2.new(0, PAD, 0, 0)
topLine.BackgroundColor3 = colors.separator
topLine.BorderSizePixel = 0
topLine.Parent = bottomBar

local gameInfoLabel = Instance.new("TextLabel")
gameInfoLabel.Size = UDim2.new(1, -PAD*2, 1, 0)
gameInfoLabel.Position = UDim2.new(0, PAD, 0, 0)
gameInfoLabel.BackgroundTransparency = 1
gameInfoLabel.Text = "GAME: ..."
gameInfoLabel.TextColor3 = colors.neonLavender
gameInfoLabel.TextSize = 18
gameInfoLabel.Font = Enum.Font.GothamBold
gameInfoLabel.TextXAlignment = Enum.TextXAlignment.Center
gameInfoLabel.TextYAlignment = Enum.TextYAlignment.Center
gameInfoLabel.Parent = bottomBar

local function updateGameName()
	local placeId = game.PlaceId
	local success, result = pcall(function()
		return MarketplaceService:GetProductInfo(placeId)
	end)
	if success and result and result.Name then
		gameInfoLabel.Text = string.upper(result.Name) .. " • " .. placeId
	else
		gameInfoLabel.Text = "GAME ID: " .. placeId
	end
end
task.spawn(updateGameName)

-- ========== КОНТЕНТ (ВКЛАДКИ) ==========
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 0, CONTENT_H - 42)
contentFrame.Position = UDim2.new(0, 0, 0, HEADER_H)
contentFrame.BackgroundColor3 = Color3.fromRGB(8, 4, 18)
contentFrame.BackgroundTransparency = 0.4
contentFrame.BorderSizePixel = 0
contentFrame.ClipsDescendants = true
contentFrame.Parent = mainFrame
local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 28)
contentCorner.Parent = contentFrame

-- Панель вкладок
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 52)
tabBar.BackgroundColor3 = Color3.fromRGB(12, 6, 22)
tabBar.BackgroundTransparency = 0.6
tabBar.BorderSizePixel = 0
tabBar.Parent = contentFrame
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local TABS = {"МЕНЮ", "ЧАМСЫ", "3", "4"}
local TAB_W = W / #TABS
local tabButtons = {}
local currentTab = 1

local tabContentContainer = Instance.new("Frame")
tabContentContainer.Size = UDim2.new(1, 0, 1, -52)
tabContentContainer.Position = UDim2.new(0, 0, 0, 52)
tabContentContainer.BackgroundTransparency = 1
tabContentContainer.Parent = contentFrame

local function clearTabContent()
	for _, child in ipairs(tabContentContainer:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextLabel") or child:IsA("TextButton") then
			child:Destroy()
		end
	end
end

-- Вкладка МЕНЮ (фиолетовый текст, время, ник, кнопка)
local function createMenuTab()
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -40, 1, -40)
	container.Position = UDim2.new(0, 20, 0, 20)
	container.BackgroundTransparency = 1
	container.Parent = tabContentContainer

	local function updateTime() return os.date("%H:%M:%S", os.time()) end
	local timeLabel = Instance.new("TextLabel")
	timeLabel.Size = UDim2.new(1, 0, 0, 50)
	timeLabel.Position = UDim2.new(0, 0, 0, 0)
	timeLabel.BackgroundTransparency = 1
	timeLabel.Text = "Время: " .. updateTime()
	timeLabel.TextColor3 = colors.neonLavender
	timeLabel.TextSize = 24
	timeLabel.Font = Enum.Font.GothamBold
	timeLabel.TextXAlignment = Enum.TextXAlignment.Left
	timeLabel.Parent = container
	task.spawn(function()
		while true do
			task.wait(1)
			if currentTab == 1 then timeLabel.Text = "Время: " .. updateTime() end
		end
	end)

	local playerLabel = Instance.new("TextLabel")
	playerLabel.Size = UDim2.new(1, 0, 0, 50)
	playerLabel.Position = UDim2.new(0, 0, 0, 55)
	playerLabel.BackgroundTransparency = 1
	playerLabel.Text = "Игрок: " .. Players.LocalPlayer.Name
	playerLabel.TextColor3 = colors.neonLavender
	playerLabel.TextSize = 24
	playerLabel.Font = Enum.Font.GothamBold
	playerLabel.TextXAlignment = Enum.TextXAlignment.Left
	playerLabel.Parent = container

	local copyButton = Instance.new("TextButton")
	copyButton.Size = UDim2.new(0.6, 0, 0, 55)
	copyButton.Position = UDim2.new(0, 0, 0, 120)
	copyButton.BackgroundColor3 = colors.bgHeader
	copyButton.BackgroundTransparency = 0.2
	copyButton.BorderSizePixel = 0
	copyButton.Text = "AuroraTsumV1"
	copyButton.TextColor3 = colors.neonMagenta
	copyButton.TextSize = 22
	copyButton.Font = Enum.Font.GothamBold
	copyButton.Parent = container
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = copyButton
	copyButton.MouseButton1Click:Connect(function() pcall(function() setclipboard("AuroraTsumV1") end) end)
	copyButton.MouseEnter:Connect(function() TweenService:Create(copyButton, TweenInfo.new(0.2), {BackgroundTransparency = 0.05}):Play() end)
	copyButton.MouseLeave:Connect(function() TweenService:Create(copyButton, TweenInfo.new(0.2), {BackgroundTransparency = 0.2}):Play() end)
end

-- Вкладка ЧАМСЫ (полноценная работа)
local function createChamsTab()
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -40, 1, -40)
	container.Position = UDim2.new(0, 20, 0, 20)
	container.BackgroundTransparency = 1
	container.Parent = tabContentContainer

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 50)
	title.Position = UDim2.new(0, 0, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = "⚡ ЛЕГЕНДАРНЫЕ ЧАМСЫ"
	title.TextColor3 = colors.neonLavender
	title.TextSize = 24
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.Parent = container

	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(1, 0, 0, 60)
	desc.Position = UDim2.new(0, 0, 0, 60)
	desc.BackgroundTransparency = 1
	desc.Text = "Автоматически подсвечивает предметы\nс ЖЁЛТЫМ названием (легендарные)"
	desc.TextColor3 = colors.textDim
	desc.TextSize = 16
	desc.Font = Enum.Font.Gotham
	desc.TextXAlignment = Enum.TextXAlignment.Center
	desc.TextYAlignment = Enum.TextYAlignment.Top
	desc.Parent = container

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.new(0.5, 0, 0, 55)
	toggleBtn.Position = UDim2.new(0.25, 0, 0, 140)
	toggleBtn.BackgroundColor3 = colors.bgHeader
	toggleBtn.BackgroundTransparency = 0.2
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Text = "ВКЛЮЧИТЬ"
	toggleBtn.TextColor3 = colors.neonMagenta
	toggleBtn.TextSize = 20
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.Parent = container
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = toggleBtn

	local chamsActive = false
	toggleBtn.MouseButton1Click:Connect(function()
		chamsActive = not chamsActive
		toggleChams(chamsActive)
		toggleBtn.Text = chamsActive and "ВЫКЛЮЧИТЬ" or "ВКЛЮЧИТЬ"
		toggleBtn.TextColor3 = chamsActive and colors.neonMagenta or colors.textDim
	end)
end

-- Пустые вкладки (3,4)
local function createEmptyTab()
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -40, 1, -40)
	container.Position = UDim2.new(0, 20, 0, 20)
	container.BackgroundTransparency = 1
	container.Parent = tabContentContainer
	local emptyLabel = Instance.new("TextLabel")
	emptyLabel.Size = UDim2.new(1, 0, 1, 0)
	emptyLabel.BackgroundTransparency = 1
	emptyLabel.Text = "⚡ пусто"
	emptyLabel.TextColor3 = colors.neonLavender
	emptyLabel.TextSize = 24
	emptyLabel.Font = Enum.Font.Gotham
	emptyLabel.TextXAlignment = Enum.TextXAlignment.Center
	emptyLabel.TextYAlignment = Enum.TextYAlignment.Center
	emptyLabel.Parent = container
end

local function switchTab(tabIndex)
	currentTab = tabIndex
	clearTabContent()
	if tabIndex == 1 then createMenuTab()
	elseif tabIndex == 2 then createChamsTab()
	else createEmptyTab() end
end

-- Создание кнопок вкладок
for i, name in ipairs(TABS) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, TAB_W, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(20, 12, 35)
	btn.BackgroundTransparency = 0.85
	btn.BorderSizePixel = 0
	btn.Text = name
	btn.TextColor3 = (i == currentTab) and colors.neonLavender or colors.textDim
	btn.TextSize = 22
	btn.Font = Enum.Font.GothamBold
	btn.AutoButtonColor = false
	btn.LayoutOrder = i
	btn.Parent = tabBar
	local underline = Instance.new("Frame")
	underline.Size = UDim2.new(0.5, 0, 0, 3)
	underline.Position = UDim2.new(0.25, 0, 1, -6)
	underline.BackgroundColor3 = colors.neonMagenta
	underline.BorderSizePixel = 0
	underline.BackgroundTransparency = i == currentTab and 0.2 or 1
	underline.Parent = btn
	underline.Name = "Underline"

	btn.MouseEnter:Connect(function()
		if i == currentTab then return end
		TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = colors.neonMagenta}):Play()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.7}):Play()
	end)
	btn.MouseLeave:Connect(function()
		if i == currentTab then return end
		TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = colors.textDim}):Play()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.85}):Play()
	end)
	btn.MouseButton1Click:Connect(function()
		if i == currentTab then return end
		for j, b in ipairs(tabButtons) do
			local active = (j == i)
			TweenService:Create(b, TweenInfo.new(0.2), {TextColor3 = active and colors.neonLavender or colors.textDim}):Play()
			TweenService:Create(b, TweenInfo.new(0.2), {BackgroundTransparency = active and 0.7 or 0.85}):Play()
			local line = b:FindFirstChild("Underline")
			if line then
				TweenService:Create(line, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = active and 0.2 or 1}):Play()
			end
		end
		switchTab(i)
	end)
	tabButtons[i] = btn
end

switchTab(1)

-- Звёздный декор
local starContainer = Instance.new("Frame")
starContainer.Size = UDim2.new(1, 0, 1, -52)
starContainer.Position = UDim2.new(0, 0, 0, 52)
starContainer.BackgroundTransparency = 1
starContainer.Parent = contentFrame
for _ = 1, 20 do
	local star = Instance.new("Frame")
	star.Size = UDim2.new(0, 3, 0, 3)
	star.Position = UDim2.new(math.random(), 0, math.random(), 0)
	star.BackgroundColor3 = colors.neonLavender
	star.BorderSizePixel = 0
	star.BackgroundTransparency = 0.6
	star.Parent = starContainer
	local starCorner = Instance.new("UICorner")
	starCorner.CornerRadius = UDim.new(1,0)
	starCorner.Parent = star
	task.spawn(function()
		while true do
			task.wait(math.random(2,6))
			local newX = math.random()
			local newY = math.random()
			TweenService:Create(star, TweenInfo.new(2.5, Enum.EasingStyle.Sine), {Position = UDim2.new(newX,0,newY,0)}):Play()
			TweenService:Create(star, TweenInfo.new(0.8), {BackgroundTransparency = 0.2}):Play()
			task.wait(0.8)
			TweenService:Create(star, TweenInfo.new(0.8), {BackgroundTransparency = 0.7}):Play()
		end
	end)
end

-- ========== АНИМАЦИИ И УПРАВЛЕНИЕ (Insert и т.д.) ==========
local loginOpen = true
local mainOpen = false
local loginClosedPos = UDim2.new(0.5, -W/2, 1, 50)
local loginOpenPos   = UDim2.new(0.5, -W/2, 0.5, -150)
local mainClosedPos = UDim2.new(0.5, -W/2, 1, 50)
local mainOpenPos   = UDim2.new(0.5, -W/2, 0.5, -(HEADER_H+CONTENT_H)/2)

loginFrame.Position = loginClosedPos
mainFrame.Position = mainClosedPos
loginFrame.BackgroundTransparency = 1
mainFrame.BackgroundTransparency = 1

local function animateLogin(open)
	local targetPos = open and loginOpenPos or loginClosedPos
	local tweenPos = TweenService:Create(loginFrame, TweenInfo.new(0.45, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {Position = targetPos})
	local tweenAlpha = TweenService:Create(loginFrame, TweenInfo.new(0.3), {BackgroundTransparency = open and 0.15 or 1})
	tweenPos:Play()
	tweenAlpha:Play()
	loginOpen = open
end

local function animateMain(open)
	local targetPos = open and mainOpenPos or mainClosedPos
	local tweenPos = TweenService:Create(mainFrame, TweenInfo.new(0.45, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {Position = targetPos})
	local tweenAlpha = TweenService:Create(mainFrame, TweenInfo.new(0.3), {BackgroundTransparency = open and 0.15 or 1})
	tweenPos:Play()
	tweenAlpha:Play()
	mainOpen = open
end

if not keyAlreadyEntered then
	submitBtn.MouseButton1Click:Connect(function()
		if inputBox.Text == "123" then
			_G.AuroraKeyEntered = true
			keyAlreadyEntered = true
			animateLogin(false)
			task.wait(0.3)
			animateMain(true)
			loginFrame.Visible = false
		else
			inputBox.Text = ""
			inputBox.PlaceholderText = "wrong key"
			task.wait(1)
			inputBox.PlaceholderText = "•••"
		end
	end)
	closeLoginBtn.MouseButton1Click:Connect(function()
		animateLogin(false)
	end)
else
	loginFrame.Visible = false
	animateMain(true)
	mainOpen = true
	loginOpen = false
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.Insert then
		if mainOpen then
			animateMain(false)
		elseif loginOpen and not keyAlreadyEntered then
			animateLogin(false)
		elseif not mainOpen and not loginOpen and keyAlreadyEntered then
			animateMain(true)
		elseif not mainOpen and not loginOpen and not keyAlreadyEntered then
			loginFrame.Visible = true
			animateLogin(true)
		end
	end
end)

ScreenGui.Enabled = true
if keyAlreadyEntered then
	-- уже открыто
else
	loginFrame.Visible = true
	task.wait(0.05)
	animateLogin(true)
	StarterGui:SetCore("SendNotification", {
		Title = "✦ AURORA ✦",
		Text = "Введите ключ 123. Insert для закрытия.",
		Duration = 4,
	})
end
