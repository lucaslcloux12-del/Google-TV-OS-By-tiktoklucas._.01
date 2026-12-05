--[[
    Google TV OS By @tiktoklucas._.01
    Roblox client-side desktop-style TV interface.
    External services open in the device browser when supported by the executor.
    This does not install Android apps or run native Google TV software.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
if not player then
    warn("[Google TV OS] LocalPlayer is unavailable.")
    return
end

local GUI_NAME = "GoogleTVOS_By_tiktoklucas"
local TITLE = "Google TV OS By @tiktoklucas._.01"
local VERSION = "1.0.0"

local ENV = _G
pcall(function()
    if type(getgenv) == "function" then
        ENV = getgenv()
    end
end)

local function getParent()
    local ok, hui = pcall(function()
        if type(gethui) == "function" then
            return gethui()
        end
    end)
    if ok and hui then
        return hui
    end
    local okCore, core = pcall(function()
        return CoreGui
    end)
    if okCore and core then
        return core
    end
    return player:WaitForChild("PlayerGui")
end

local parent = getParent()
pcall(function()
    local old = parent:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

local C = {
    bg = Color3.fromRGB(12, 15, 25),
    panel = Color3.fromRGB(20, 25, 39),
    panel2 = Color3.fromRGB(27, 34, 51),
    panel3 = Color3.fromRGB(35, 43, 62),
    text = Color3.fromRGB(245, 247, 255),
    muted = Color3.fromRGB(159, 170, 193),
    blue = Color3.fromRGB(73, 139, 255),
    cyan = Color3.fromRGB(69, 206, 220),
    purple = Color3.fromRGB(145, 111, 255),
    green = Color3.fromRGB(76, 201, 139),
    red = Color3.fromRGB(242, 92, 106),
    yellow = Color3.fromRGB(255, 194, 76),
}

local function create(className, props, parentObject)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        pcall(function() object[key] = value end)
    end
    object.Parent = parentObject
    return object
end

local function addCorner(object, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, object)
end

local function addStroke(object, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or C.panel3,
        Transparency = transparency or 0,
        Thickness = thickness or 1
    }, object)
end

local function addGradient(object, first, second, rotation)
    return create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, first),
            ColorSequenceKeypoint.new(1, second)
        }),
        Rotation = rotation or 0
    }, object)
end

local function label(parentObject, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextSize = size or 14,
        TextColor3 = color or C.text,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    }, parentObject)
end

local function button(parentObject, text, size, background, callback)
    local b = create("TextButton", {
        AutoButtonColor = false,
        Text = text,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextColor3 = C.text,
        BackgroundColor3 = background or C.panel2,
        Size = size or UDim2.fromOffset(120, 36),
        BorderSizePixel = 0
    }, parentObject)
    addCorner(b, 10)
    local s = addStroke(b, Color3.fromRGB(255,255,255), 0.91, 1)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.14), {BackgroundColor3 = C.panel3}):Play()
        s.Transparency = 0.72
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.14), {BackgroundColor3 = background or C.panel2}):Play()
        s.Transparency = 0.91
    end)
    if callback then b.Activated:Connect(callback) end
    return b
end

local screen

local function notify(message)
    local toast = create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -22, 1, -22),
        Size = UDim2.fromOffset(300, 58),
        BackgroundColor3 = C.panel2,
        BorderSizePixel = 0,
        ZIndex = 100
    }, screen)
    addCorner(toast, 13)
    addStroke(toast, C.blue, 0.35, 1)
    local t = label(toast, message, 13, C.text, Enum.Font.GothamMedium)
    t.Position = UDim2.fromOffset(15, 5)
    t.Size = UDim2.new(1, -30, 1, -10)
    t.ZIndex = 101
    TweenService:Create(toast, TweenInfo.new(0.2), {Position = UDim2.new(1, -22, 1, -22)}):Play()
    task.delay(2.6, function()
        if toast and toast.Parent then
            TweenService:Create(toast, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
            task.wait(0.22)
            if toast then toast:Destroy() end
        end
    end)
end

local function openExternal(url)
    local openers = {}
    pcall(function()
        if type(ENV.openurl) == "function" then table.insert(openers, ENV.openurl) end
        if type(ENV.open_url) == "function" then table.insert(openers, ENV.open_url) end
        if type(ENV.openUrl) == "function" then table.insert(openers, ENV.openUrl) end
        if type(ENV.syn) == "table" and type(ENV.syn.open_url) == "function" then
            table.insert(openers, ENV.syn.open_url)
        end
    end)

    for _, opener in ipairs(openers) do
        local ok = pcall(opener, url)
        if ok then
            notify("Abrindo no navegador externo...")
            return true
        end
    end

    local browserOk = pcall(function()
        GuiService:OpenBrowserWindow(url)
    end)
    if browserOk then
        notify("Solicitação enviada ao navegador.")
        return true
    end

    local copied = false
    pcall(function()
        if type(ENV.setclipboard) == "function" then
            ENV.setclipboard(url)
            copied = true
        elseif type(setclipboard) == "function" then
            setclipboard(url)
            copied = true
        end
    end)
    if copied then
        notify("Este executor não abriu o navegador. Link copiado!")
    else
        notify("Não foi possível abrir o navegador neste executor.")
    end
    return false
end

local apps = {
    {name="YouTube", short="YT", icon="▶", color=Color3.fromRGB(245,65,75), desc="Vídeos, canais e transmissões", url="https://www.youtube.com/"},
    {name="Netflix", short="N", icon="N", color=Color3.fromRGB(220,35,50), desc="Filmes e séries", url="https://www.netflix.com/"},
    {name="Prime Video", short="P", icon="▶", color=Color3.fromRGB(36,153,219), desc="Filmes, séries e originais", url="https://www.primevideo.com/"},
    {name="Disney+", short="D+", icon="✦", color=Color3.fromRGB(64,91,201), desc="Histórias Disney, Pixar, Marvel e mais", url="https://www.disneyplus.com/"},
    {name="Spotify", short="S", icon="≋", color=Color3.fromRGB(30,184,105), desc="Música e podcasts", url="https://open.spotify.com/"},
    {name="Google Play", short="▶", icon="▶", color=Color3.fromRGB(57,157,219), desc="Explore jogos e aplicativos na Play Store", url="https://play.google.com/store"},
    {name="Google", short="G", icon="G", color=Color3.fromRGB(75,139,255), desc="Pesquisa na web", url="https://www.google.com/"},
    {name="Google Fotos", short="F", icon="✿", color=Color3.fromRGB(245,174,67), desc="Fotos e vídeos na sua conta", url="https://photos.google.com/"},
    {name="Twitch", short="T", icon="▣", color=Color3.fromRGB(145,85,232), desc="Lives e comunidades", url="https://www.twitch.tv/"},
    {name="Max", short="M", icon="M", color=Color3.fromRGB(89,83,190), desc="Entretenimento e séries", url="https://www.max.com/"},
    {name="Crunchyroll", short="C", icon="◉", color=Color3.fromRGB(238,126,36), desc="Anime e simulcasts", url="https://www.crunchyroll.com/"},
    {name="Apple TV", short="TV", icon="", color=Color3.fromRGB(73,79,94), desc="Apple TV na web", url="https://tv.apple.com/"},
}

local history = {}
local activeApp = nil
local currentPage = "Início"
local accent = C.blue
local maximized = false
local previousSize, previousPosition

screen = create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999999
}, parent)

local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local initialW = math.clamp(math.floor(viewport.X * 0.78), 650, 1040)
local initialH = math.clamp(math.floor(viewport.Y * 0.78), 430, 700)

local window = create("Frame", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(initialW, initialH),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, screen)
addCorner(window, 18)
addStroke(window, Color3.fromRGB(105,132,190), 0.48, 1.2)

local topbar = create("Frame", {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundColor3 = Color3.fromRGB(17, 22, 35),
    BorderSizePixel = 0
}, window)

local logo = create("Frame", {
    Position = UDim2.fromOffset(15, 10),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = Color3.fromRGB(255,255,255),
    BorderSizePixel = 0
}, topbar)
addCorner(logo, 11)
addGradient(logo, Color3.fromRGB(66,133,244), Color3.fromRGB(52,211,153), 35)
local logoG = label(logo, "G", 23, Color3.new(1,1,1), Enum.Font.GothamBold)
logoG.Size = UDim2.fromScale(1,1)
logoG.TextXAlignment = Enum.TextXAlignment.Center
local logoPlay = label(logo, "▶", 8, Color3.new(1,1,1), Enum.Font.GothamBold)
logoPlay.AnchorPoint = Vector2.new(1,1)
logoPlay.Position = UDim2.new(1,-3,1,-3)
logoPlay.Size = UDim2.fromOffset(11,11)
logoPlay.TextXAlignment = Enum.TextXAlignment.Center

local titleLabel = label(topbar, TITLE, 14, C.text, Enum.Font.GothamBold)
titleLabel.Position = UDim2.fromOffset(59, 0)
titleLabel.Size = UDim2.new(1, -230, 1, 0)
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd

local controlArea = create("Frame", {
    AnchorPoint = Vector2.new(1,0),
    Position = UDim2.new(1,-10,0,0),
    Size = UDim2.fromOffset(150,54),
    BackgroundTransparency = 1
}, topbar)

local minimizeButton = button(controlArea, "—", UDim2.fromOffset(38,32), C.panel2, function()
    window.Visible = false
    local bubble = create("TextButton", {
        Name = "RestoreBubble",
        Text = "G",
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        TextColor3 = C.text,
        BackgroundColor3 = C.blue,
        Size = UDim2.fromOffset(54,54),
        Position = UDim2.new(0,20,1,-74),
        BorderSizePixel = 0,
        ZIndex = 200
    }, screen)
    addCorner(bubble, 18)
    addStroke(bubble, Color3.fromRGB(255,255,255), 0.55, 1)
    bubble.Activated:Connect(function()
        window.Visible = true
        bubble:Destroy()
        TweenService:Create(window, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = maximized and UDim2.fromScale(1,1) or (previousSize or UDim2.fromOffset(initialW,initialH))
        }):Play()
    end)
end)
minimizeButton.Position = UDim2.fromOffset(0,11)

local maximizeButton = button(controlArea, "□", UDim2.fromOffset(38,32), C.panel2, function()
    if not maximized then
        previousSize = window.Size
        previousPosition = window.Position
        maximized = true
        window.AnchorPoint = Vector2.new(0,0)
        TweenService:Create(window, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = UDim2.fromScale(0,0),
            Size = UDim2.fromScale(1,1)
        }):Play()
        maximizeButton.Text = "❐"
    else
        maximized = false
        window.AnchorPoint = Vector2.new(0.5,0.5)
        TweenService:Create(window, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = previousPosition or UDim2.fromScale(0.5,0.5),
            Size = previousSize or UDim2.fromOffset(initialW,initialH)
        }):Play()
        maximizeButton.Text = "□"
    end
end)
maximizeButton.Position = UDim2.fromOffset(43,11)

local closeButton = button(controlArea, "×", UDim2.fromOffset(38,32), Color3.fromRGB(115,40,54), function()
    screen:Destroy()
end)
closeButton.Position = UDim2.fromOffset(86,11)
closeButton.TextSize = 20

local body = create("Frame", {
    Position = UDim2.fromOffset(0,54),
    Size = UDim2.new(1,0,1,-54),
    BackgroundTransparency = 1
}, window)

local sidebar = create("Frame", {
    Size = UDim2.new(0,174,1,0),
    BackgroundColor3 = Color3.fromRGB(16,21,33),
    BorderSizePixel = 0
}, body)

local sideBrand = label(sidebar, "GOOGLE TV", 11, C.muted, Enum.Font.GothamBold)
sideBrand.Position = UDim2.fromOffset(19,18)
sideBrand.Size = UDim2.new(1,-35,0,22)

local navHolder = create("Frame", {
    Position = UDim2.fromOffset(10,54),
    Size = UDim2.new(1,-20,1,-116),
    BackgroundTransparency = 1
}, sidebar)
create("UIListLayout", {
    Padding = UDim.new(0,7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, navHolder)

local sideBottom = label(sidebar, "v" .. VERSION .. "  •  By @tiktoklucas._.01", 9, C.muted)
sideBottom.Position = UDim2.new(0,16,1,-44)
sideBottom.Size = UDim2.new(1,-25,0,25)

local contentArea = create("Frame", {
    Position = UDim2.new(0,174,0,0),
    Size = UDim2.new(1,-174,1,0),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
}, body)

local topContent = create("Frame", {
    Size = UDim2.new(1,0,0,58),
    BackgroundTransparency = 1
}, contentArea)

local pageTitle = label(topContent, "Início", 20, C.text, Enum.Font.GothamBold)
pageTitle.Position = UDim2.fromOffset(22,7)
pageTitle.Size = UDim2.new(0.45,0,0,27)

local pageSubtitle = label(topContent, "Seu entretenimento em um só lugar", 10, C.muted)
pageSubtitle.Position = UDim2.fromOffset(23,33)
pageSubtitle.Size = UDim2.new(0.52,0,0,18)

local searchBox = create("TextBox", {
    PlaceholderText = "Pesquisar...",
    Text = "",
    ClearTextOnFocus = false,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextColor3 = C.text,
    PlaceholderColor3 = C.muted,
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(150,32),
    Position = UDim2.new(1,-194,0,13)
}, topContent)
addCorner(searchBox, 10)
addStroke(searchBox, C.panel3, 0.3, 1)

local searchButton = button(topContent, "⌕", UDim2.fromOffset(32,32), C.panel2, function()
    local query = searchBox.Text
    if query and query:gsub("%s","") ~= "" then
        openExternal("https://www.google.com/search?q=" .. query:gsub(" ","+"))
    else
        notify("Digite algo para pesquisar.")
    end
end)
searchButton.Position = UDim2.new(1,-37,0,13)
searchButton.TextSize = 21

searchBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        searchButton:Activate()
    end
end)

local pageHolder = create("Frame", {
    Position = UDim2.fromOffset(0,58),
    Size = UDim2.new(1,0,1,-58),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, contentArea)

local navButtons = {}
local renderPage

local function makeScroll()
    local scroller = create("ScrollingFrame", {
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.blue,
        CanvasSize = UDim2.new(0,0,0,0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    }, pageHolder)
    create("UIPadding", {
        PaddingTop = UDim.new(0,12),
        PaddingBottom = UDim.new(0,22),
        PaddingLeft = UDim.new(0,20),
        PaddingRight = UDim.new(0,20)
    }, scroller)
    return scroller
end

local function section(parentObject, text, top)
    local h = label(parentObject, text, 15, C.text, Enum.Font.GothamBold)
    h.Position = UDim2.fromOffset(0, top or 0)
    h.Size = UDim2.new(1,0,0,25)
    return h
end

local function openApp(app)
    activeApp = app
    table.insert(history, 1, app)
    while #history > 8 do table.remove(history) end
    currentPage = "Aplicativo"
    renderPage("Aplicativo")
end

local function appCard(parentObject, app, width, height)
    local card = create("Frame", {
        Size = UDim2.fromOffset(width or 145, height or 150),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0
    }, parentObject)
    addCorner(card, 14)
    addStroke(card, Color3.fromRGB(255,255,255), 0.93, 1)

    local iconBox = create("Frame", {
        Position = UDim2.fromOffset(13,13),
        Size = UDim2.fromOffset(43,43),
        BackgroundColor3 = app.color,
        BorderSizePixel = 0
    }, card)
    addCorner(iconBox, 13)
    local iconText = label(iconBox, app.icon, 19, Color3.new(1,1,1), Enum.Font.GothamBold)
    iconText.Size = UDim2.fromScale(1,1)
    iconText.TextXAlignment = Enum.TextXAlignment.Center

    local name = label(card, app.name, 13, C.text, Enum.Font.GothamBold)
    name.Position = UDim2.fromOffset(13,65)
    name.Size = UDim2.new(1,-25,0,22)
    local desc = label(card, app.desc, 9, C.muted)
    desc.Position = UDim2.fromOffset(13,88)
    desc.Size = UDim2.new(1,-25,0,30)
    desc.TextYAlignment = Enum.TextYAlignment.Top

    local launch = button(card, "Abrir aplicativo  ↗", UDim2.new(1,-26,0,28), C.panel2, function()
        openApp(app)
    end)
    launch.Position = UDim2.new(0,13,1,-39)
    launch.TextSize = 10
    return card
end

local function addGrid(parentObject, appList, columns, cardHeight)
    local gridWrap = create("Frame", {
        Size = UDim2.new(1,0,0,0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1
    }, parentObject)
    local grid = create("UIGridLayout", {
        CellSize = UDim2.new(1/columns, -9, 0, cardHeight or 150),
        CellPadding = UDim2.fromOffset(10,10),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, gridWrap)
    for _, app in ipairs(appList) do
        appCard(gridWrap, app)
    end
    return gridWrap
end

local function heroCard(parentObject)
    local hero = create("Frame", {
        Size = UDim2.new(1,0,0,178),
        BackgroundColor3 = Color3.fromRGB(42,57,101),
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, parentObject)
    addCorner(hero, 17)
    addGradient(hero, Color3.fromRGB(37,89,153), Color3.fromRGB(105,67,161), 20)

    local orb1 = create("Frame", {
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(1,-85,0.5,0),
        Size = UDim2.fromOffset(190,190),
        BackgroundColor3 = Color3.fromRGB(255,255,255),
        BackgroundTransparency = 0.91,
        BorderSizePixel = 0
    }, hero)
    addCorner(orb1, 100)
    local orb2 = create("Frame", {
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(1,-85,0.5,0),
        Size = UDim2.fromOffset(125,125),
        BackgroundColor3 = Color3.fromRGB(255,255,255),
        BackgroundTransparency = 0.91,
        BorderSizePixel = 0
    }, hero)
    addCorner(orb2, 100)

    local kicker = label(hero, "GOOGLE TV EXPERIENCE", 9, Color3.fromRGB(206,223,255), Enum.Font.GothamBold)
    kicker.Position = UDim2.fromOffset(22,20)
    kicker.Size = UDim2.new(0.7,0,0,18)

    local headline = label(hero, "Tudo começa aqui.", 24, C.text, Enum.Font.GothamBold)
    headline.Position = UDim2.fromOffset(21,43)
    headline.Size = UDim2.new(0.72,0,0,37)

    local sub = label(hero, "Explore seus aplicativos e descubra o que assistir.", 11, Color3.fromRGB(226,233,255))
    sub.Position = UDim2.fromOffset(22,82)
    sub.Size = UDim2.new(0.72,0,0,28)

    local explore = button(hero, "Explorar aplicativos  →", UDim2.fromOffset(164,33), Color3.fromRGB(35,49,80), function()
        currentPage = "Aplicativos"
        renderPage("Aplicativos")
    end)
    explore.Position = UDim2.fromOffset(22,128)
    return hero
end

renderPage = function(page)
    for _, child in ipairs(pageHolder:GetChildren()) do
        child:Destroy()
    end
    currentPage = page
    pageTitle.Text = page
    local subtitles = {
        ["Início"]="Seu entretenimento em um só lugar",
        ["Aplicativos"]="Seus serviços favoritos, reunidos aqui",
        ["Pesquisar"]="Encontre algo para assistir ou explorar",
        ["Biblioteca"]="Aplicativos abertos recentemente",
        ["Configurações"]="Personalize sua experiência",
        ["Sobre"]="Informações desta versão",
        ["Aplicativo"]="Detalhes do aplicativo"
    }
    pageSubtitle.Text = subtitles[page] or "Google TV OS"

    local scroll = makeScroll()

    if page == "Início" then
        heroCard(scroll)
        local gap = create("Frame", {Size=UDim2.new(1,0,0,12), BackgroundTransparency=1}, scroll)
        section(scroll, "Seus aplicativos", 0)
        local appSlice = {apps[1],apps[2],apps[3],apps[4],apps[5],apps[6]}
        local grid = addGrid(scroll, appSlice, 3, 150)
        grid.LayoutOrder = 3
        local hint = label(scroll, "Dica: os aplicativos abrem no navegador externo quando o executor oferece suporte.", 10, C.muted)
        hint.Size = UDim2.new(1,0,0,35)
        hint.LayoutOrder = 4
        create("UIListLayout", {Padding=UDim.new(0,12), SortOrder=Enum.SortOrder.LayoutOrder}, scroll)
        hero.LayoutOrder = 1
        gap.LayoutOrder = 2
    elseif page == "Aplicativos" then
        section(scroll, "Todos os aplicativos", 0)
        local grid = addGrid(scroll, apps, 3, 150)
        grid.Position = UDim2.fromOffset(0,34)
        grid.Size = UDim2.new(1,0,0,0)
        grid.AutomaticSize = Enum.AutomaticSize.Y
    elseif page == "Pesquisar" then
        local panel = create("Frame", {
            Size = UDim2.new(1,0,0,160),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0
        }, scroll)
        addCorner(panel, 15)
        local h = label(panel, "Pesquisar na web", 18, C.text, Enum.Font.GothamBold)
        h.Position = UDim2.fromOffset(18,16)
        h.Size = UDim2.new(1,-36,0,30)
        local box = create("TextBox", {
            PlaceholderText = "Digite sua pesquisa...",
            Text = "",
            ClearTextOnFocus = false,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextColor3 = C.text,
            PlaceholderColor3 = C.muted,
            BackgroundColor3 = C.bg,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(18,57),
            Size = UDim2.new(1,-36,0,38)
        }, panel)
        addCorner(box, 10)
        local go = button(panel, "Pesquisar no Google  ↗", UDim2.fromOffset(175,32), C.blue, function()
            if box.Text:gsub("%s","") == "" then
                notify("Digite algo para pesquisar.")
            else
                openExternal("https://www.google.com/search?q=" .. box.Text:gsub(" ","+"))
            end
        end)
        go.Position = UDim2.fromOffset(18,108)
        local info = label(scroll, "A pesquisa será aberta fora do Roblox. O conteúdo de sites externos não é incorporado nesta janela.", 10, C.muted)
        info.Position = UDim2.fromOffset(0,174)
        info.Size = UDim2.new(1,0,0,42)
    elseif page == "Biblioteca" then
        section(scroll, "Abertos recentemente", 0)
        if #history == 0 then
            local empty = label(scroll, "Você ainda não abriu nenhum aplicativo.", 12, C.muted)
            empty.Position = UDim2.fromOffset(0,42)
            empty.Size = UDim2.new(1,0,0,40)
        else
            local list = create("Frame", {
                Position = UDim2.fromOffset(0,36),
                Size = UDim2.new(1,0,0,#history*62),
                BackgroundTransparency = 1
            }, scroll)
            create("UIListLayout", {Padding=UDim.new(0,7)}, list)
            for _, app in ipairs(history) do
                local row = create("Frame", {
                    Size = UDim2.new(1,0,0,55),
                    BackgroundColor3 = C.panel,
                    BorderSizePixel = 0
                }, list)
                addCorner(row, 11)
                local ic = create("Frame", {Position=UDim2.fromOffset(9,8),Size=UDim2.fromOffset(38,38),BackgroundColor3=app.color,BorderSizePixel=0},row)
                addCorner(ic,10)
                local il = label(ic,app.icon,16,Color3.new(1,1,1),Enum.Font.GothamBold)
                il.Size=UDim2.fromScale(1,1)
                il.TextXAlignment=Enum.TextXAlignment.Center
                local nm = label(row,app.name,12,C.text,Enum.Font.GothamBold)
                nm.Position=UDim2.fromOffset(57,0)
                nm.Size=UDim2.new(1,-170,1,0)
                local reopen = button(row,"Abrir",UDim2.fromOffset(75,30),C.panel2,function() openApp(app) end)
                reopen.Position=UDim2.new(1,-86,0.5,-15)
            end
        end
    elseif page == "Configurações" then
        section(scroll, "Preferências", 0)
        local appearance = create("Frame", {Position=UDim2.fromOffset(0,36),Size=UDim2.new(1,0,0,90),BackgroundColor3=C.panel,BorderSizePixel=0},scroll)
        addCorner(appearance,13)
        local ah = label(appearance,"Cor de destaque",13,C.text,Enum.Font.GothamBold)
        ah.Position=UDim2.fromOffset(15,10)
        ah.Size=UDim2.new(1,-30,0,23)
        local choices = {
            {name="Azul",color=C.blue},
            {name="Roxo",color=C.purple},
            {name="Verde",color=C.green},
            {name="Ciano",color=C.cyan}
        }
        for i,choice in ipairs(choices) do
            local dot = button(appearance,choice.name,UDim2.fromOffset(72,30),choice.color,function()
                accent = choice.color
                notify("Destaque alterado para "..choice.name..".")
            end)
            dot.Position=UDim2.fromOffset(15+(i-1)*82,45)
            dot.TextSize=10
        end
        local note = create("Frame", {Position=UDim2.fromOffset(0,140),Size=UDim2.new(1,0,0,100),BackgroundColor3=C.panel,BorderSizePixel=0},scroll)
        addCorner(note,13)
        local nh = label(note,"Controles da janela",13,C.text,Enum.Font.GothamBold)
        nh.Position=UDim2.fromOffset(15,10)
        nh.Size=UDim2.new(1,-30,0,22)
        local nt = label(note,"Use □ para maximizar e ❐ para restaurar. O botão — minimiza para um atalho flutuante; × fecha o sistema.",10,C.muted)
        nt.Position=UDim2.fromOffset(15,36)
        nt.Size=UDim2.new(1,-30,0,48)
        nt.TextYAlignment=Enum.TextYAlignment.Top
    elseif page == "Sobre" then
        local about = create("Frame", {Size=UDim2.new(1,0,0,230),BackgroundColor3=C.panel,BorderSizePixel=0},scroll)
        addCorner(about,16)
        addStroke(about,C.blue,0.55,1)
        local mark = create("Frame", {Position=UDim2.fromOffset(18,18),Size=UDim2.fromOffset(55,55),BackgroundColor3=C.blue,BorderSizePixel=0},about)
        addCorner(mark,16)
        addGradient(mark,C.blue,C.green,35)
        local mg=label(mark,"G",30,Color3.new(1,1,1),Enum.Font.GothamBold)
        mg.Size=UDim2.fromScale(1,1)
        mg.TextXAlignment=Enum.TextXAlignment.Center
        local name = label(about,TITLE,15,C.text,Enum.Font.GothamBold)
        name.Position=UDim2.fromOffset(86,18)
        name.Size=UDim2.new(1,-104,0,28)
        local ver = label(about,"Versão "..VERSION,10,C.muted)
        ver.Position=UDim2.fromOffset(87,46)
        ver.Size=UDim2.new(1,-105,0,20)
        local aboutText = label(about,"Uma interface inspirada em sistemas de TV, criada para funcionar como uma central de aplicativos dentro do Roblox.",11,C.muted)
        aboutText.Position=UDim2.fromOffset(18,91)
        aboutText.Size=UDim2.new(1,-36,0,48)
        aboutText.TextYAlignment=Enum.TextYAlignment.Top
        local limitation = label(about,"Observação: serviços externos abrem no navegador do dispositivo. O Roblox não executa aplicativos Android/Google TV nativos nem incorpora todos os seus conteúdos nesta interface.",10,C.muted)
        limitation.Position=UDim2.fromOffset(18,148)
        limitation.Size=UDim2.new(1,-36,0,65)
        limitation.TextYAlignment=Enum.TextYAlignment.Top
    elseif page == "Aplicativo" and activeApp then
        local panel = create("Frame", {
            Size = UDim2.new(1,0,0,245),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0
        }, scroll)
        addCorner(panel,16)
        addStroke(panel,activeApp.color,0.55,1)
        local iconBox=create("Frame",{Position=UDim2.fromOffset(20,20),Size=UDim2.fromOffset(66,66),BackgroundColor3=activeApp.color,BorderSizePixel=0},panel)
        addCorner(iconBox,17)
        local iconText=label(iconBox,activeApp.icon,27,Color3.new(1,1,1),Enum.Font.GothamBold)
        iconText.Size=UDim2.fromScale(1,1)
        iconText.TextXAlignment=Enum.TextXAlignment.Center
        local appName=label(panel,activeApp.name,20,C.text,Enum.Font.GothamBold)
        appName.Position=UDim2.fromOffset(102,20)
        appName.Size=UDim2.new(1,-122,0,32)
        local appDesc=label(panel,activeApp.desc,11,C.muted)
        appDesc.Position=UDim2.fromOffset(103,53)
        appDesc.Size=UDim2.new(1,-125,0,38)
        local launch=button(panel,"Abrir "..activeApp.name.."  ↗",UDim2.fromOffset(180,38),C.blue,function()
            openExternal(activeApp.url)
        end)
        launch.Position=UDim2.fromOffset(20,112)
        local copy=button(panel,"Copiar link",UDim2.fromOffset(130,38),C.panel2,function()
            local done=false
            pcall(function()
                if type(ENV.setclipboard)=="function" then ENV.setclipboard(activeApp.url) done=true end
            end)
            notify(done and "Link copiado." or activeApp.url)
        end)
        copy.Position=UDim2.fromOffset(210,112)
        local disclaimer=label(panel,"Este botão abre a versão web oficial do serviço quando o executor permite. Login, assinatura e disponibilidade dependem do próprio serviço.",10,C.muted)
        disclaimer.Position=UDim2.fromOffset(20,166)
        disclaimer.Size=UDim2.new(1,-40,0,56)
        disclaimer.TextYAlignment=Enum.TextYAlignment.Top
        local back=button(scroll,"← Voltar aos aplicativos",UDim2.fromOffset(180,34),C.panel2,function()
            renderPage("Aplicativos")
        end)
        back.Position=UDim2.fromOffset(0,260)
    end
end

local navItems = {
    {name="Início",icon="⌂"},
    {name="Aplicativos",icon="▦"},
    {name="Pesquisar",icon="⌕"},
    {name="Biblioteca",icon="▤"},
    {name="Configurações",icon="⚙"},
    {name="Sobre",icon="ⓘ"}
}

for index, item in ipairs(navItems) do
    local nav = create("TextButton", {
        Name = "Nav_"..item.name,
        Size = UDim2.new(1,0,0,39),
        BackgroundColor3 = item.name == "Início" and C.panel2 or Color3.fromRGB(16,21,33),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index
    }, navHolder)
    addCorner(nav,10)
    local icon = label(nav,item.icon,17,item.name=="Início" and C.blue or C.muted,Enum.Font.GothamBold)
    icon.Position=UDim2.fromOffset(10,0)
    icon.Size=UDim2.fromOffset(25,39)
    icon.TextXAlignment=Enum.TextXAlignment.Center
    local textLabel = label(nav,item.name,11,item.name=="Início" and C.text or C.muted,Enum.Font.GothamSemibold)
    textLabel.Position=UDim2.fromOffset(43,0)
    textLabel.Size=UDim2.new(1,-50,1,0)
    navButtons[item.name]={button=nav,icon=icon,text=textLabel}
    nav.Activated:Connect(function()
        for navName, entry in pairs(navButtons) do
            local selected = navName == item.name
            entry.button.BackgroundColor3 = selected and C.panel2 or Color3.fromRGB(16,21,33)
            entry.icon.TextColor3 = selected and C.blue or C.muted
            entry.text.TextColor3 = selected and C.text or C.muted
        end
        renderPage(item.name)
    end)
end

-- Drag the window from its title bar. Dragging is disabled while maximized.
local dragging = false
local dragStart
local startPosition
topbar.InputBegan:Connect(function(input)
    if maximized then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

-- Make the floating restore shortcut draggable as well.
screen.DescendantAdded:Connect(function(object)
    if object.Name == "RestoreBubble" and object:IsA("TextButton") then
        local move = false
        local beginAt, beginPos
        object.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                move = true
                beginAt = input.Position
                beginPos = object.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then move = false end
                end)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if move and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - beginAt
                object.Position = UDim2.new(beginPos.X.Scale,beginPos.X.Offset+delta.X,beginPos.Y.Scale,beginPos.Y.Offset+delta.Y)
            end
        end)
    end
end)

renderPage("Início")
notify("Google TV OS carregado. Bem-vindo!")
print("[Google TV OS] " .. TITLE .. " v" .. VERSION .. " loaded.")
