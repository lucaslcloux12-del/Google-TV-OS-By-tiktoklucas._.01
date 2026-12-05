--[[
    Google TV OS By @tiktoklucas._.01
    Version 2.0.0
    Client-side Google TV-inspired interface for Roblox.

    IMPORTANT:
    Roblox ScreenGuis cannot run native Android apps or embed arbitrary websites.
    App pages below are in-client interfaces. Video playback accepts Roblox-hosted
    Video assets only; it does not stream YouTube/Netflix/other external services.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
if not player then
    warn("[Google TV OS] LocalPlayer unavailable.")
    return
end

local GUI_NAME = "GoogleTVOS_By_tiktoklucas"
local TITLE = "Google TV OS By @tiktoklucas._.01"
local VERSION = "2.0.0"

local env = _G
pcall(function()
    if type(getgenv) == "function" then env = getgenv() end
end)

local function getGuiParent()
    local ok, hui = pcall(function()
        if type(gethui) == "function" then return gethui() end
    end)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return CoreGui end)
    if ok2 and core then return core end
    return player:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
pcall(function()
    local old = guiParent:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

local Theme = {
    bg = Color3.fromRGB(13, 15, 20),
    top = Color3.fromRGB(19, 22, 29),
    rail = Color3.fromRGB(16, 19, 25),
    card = Color3.fromRGB(27, 31, 40),
    card2 = Color3.fromRGB(35, 40, 51),
    text = Color3.fromRGB(245, 246, 250),
    muted = Color3.fromRGB(157, 164, 178),
    blue = Color3.fromRGB(66, 133, 244),
    red = Color3.fromRGB(232, 58, 68),
    green = Color3.fromRGB(49, 190, 129),
    purple = Color3.fromRGB(145, 105, 242),
    cyan = Color3.fromRGB(53, 185, 211),
    gold = Color3.fromRGB(232, 176, 75),
}

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        pcall(function() obj[k] = v end)
    end
    obj.Parent = parent
    return obj
end

local function corner(obj, px)
    make("UICorner", {CornerRadius = UDim.new(0, px or 12)}, obj)
end

local function stroke(obj, color, transparency, thickness)
    return make("UIStroke", {
        Color = color or Color3.new(1,1,1),
        Transparency = transparency == nil and 0.9 or transparency,
        Thickness = thickness or 1
    }, obj)
end

local function gradient(obj, c1, c2, rotation)
    make("UIGradient", {
        Color = ColorSequence.new(c1, c2),
        Rotation = rotation or 0
    }, obj)
end

local function text(parent, value, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = value or "",
        TextSize = size or 13,
        TextColor3 = color or Theme.text,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    }, parent)
end

local function actionButton(parent, value, width, height, bg, callback)
    local b = make("TextButton", {
        AutoButtonColor = false,
        Text = value,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextColor3 = Theme.text,
        BackgroundColor3 = bg or Theme.card2,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(width or 120, height or 34)
    }, parent)
    corner(b, 9)
    local line = stroke(b, Color3.new(1,1,1), 0.93, 1)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = Theme.card2}):Play()
        line.Transparency = 0.78
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = bg or Theme.card2}):Play()
        line.Transparency = 0.93
    end)
    if callback then b.Activated:Connect(callback) end
    return b
end

local apps = {
    {name="YouTube", icon="▶", color=Color3.fromRGB(244,52,62), description="Vídeos e canais", category="Vídeos"},
    {name="Netflix", icon="N", color=Color3.fromRGB(215,27,43), description="Filmes e séries", category="Streaming"},
    {name="Prime Video", icon="▶", color=Color3.fromRGB(35,151,218), description="Filmes e originais", category="Streaming"},
    {name="Disney+", icon="✦", color=Color3.fromRGB(61,82,191), description="Disney, Pixar e mais", category="Streaming"},
    {name="Spotify", icon="≋", color=Color3.fromRGB(28,184,105), description="Música e podcasts", category="Música"},
    {name="Max", icon="M", color=Color3.fromRGB(91,81,185), description="Filmes e séries", category="Streaming"},
    {name="Twitch", icon="▣", color=Color3.fromRGB(145,84,230), description="Lives e comunidades", category="Vídeos"},
    {name="Crunchyroll", icon="◉", color=Color3.fromRGB(235,125,34), description="Anime", category="Streaming"},
    {name="Google Play", icon="▶", color=Color3.fromRGB(60,160,218), description="Central de aplicativos", category="Sistema"},
    {name="Google Fotos", icon="✿", color=Color3.fromRGB(242,174,66), description="Fotos e memórias", category="Sistema"},
    {name="Configurações", icon="⚙", color=Color3.fromRGB(100,116,139), description="Preferências do sistema", category="Sistema"},
    {name="Media Player", icon="▸", color=Color3.fromRGB(50,174,156), description="Vídeos hospedados no Roblox", category="Sistema"},
}

local featured = {
    {title="Além do Horizonte", subtitle="Filme • Aventura", colors={Color3.fromRGB(35,92,133),Color3.fromRGB(20,32,65)}},
    {title="Planeta Azul", subtitle="Documentário • Natureza", colors={Color3.fromRGB(22,130,145),Color3.fromRGB(13,52,82)}},
    {title="Entre Estrelas", subtitle="Série • Ficção", colors={Color3.fromRGB(93,66,153),Color3.fromRGB(27,27,66)}},
    {title="Cidade Invisível", subtitle="Série • Mistério", colors={Color3.fromRGB(148,80,74),Color3.fromRGB(48,35,53)}},
    {title="Próxima Parada", subtitle="Filme • Comédia", colors={Color3.fromRGB(190,131,55),Color3.fromRGB(89,52,34)}},
    {title="O Grande Jogo", subtitle="Esporte • Destaque", colors={Color3.fromRGB(39,123,90),Color3.fromRGB(16,54,47)}},
}

local recent = {}
local favorites = {}
local currentTab = "Para você"
local currentApp = nil
local currentMedia = nil
local activePlayer = nil
local windowMaximized = false
local restoredSize, restoredPosition

local screen = make("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999999
}, guiParent)

local camera = workspace.CurrentCamera
local vp = camera and camera.ViewportSize or Vector2.new(1280,720)
local startW = math.clamp(math.floor(vp.X * 0.84), 720, 1180)
local startH = math.clamp(math.floor(vp.Y * 0.84), 480, 760)

local window = make("Frame", {
    Name = "GoogleTVWindow",
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.5),
    Size = UDim2.fromOffset(startW,startH),
    BackgroundColor3 = Theme.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, screen)
corner(window, 17)
stroke(window, Color3.fromRGB(93,109,139), 0.52, 1)

local titleBar = make("Frame", {
    Name = "WindowTitleBar",
    Size = UDim2.new(1,0,0,43),
    BackgroundColor3 = Theme.top,
    BorderSizePixel = 0
}, window)

-- Google TV-inspired multi-colour play mark.
local logo = make("Frame", {
    Position = UDim2.fromOffset(12,7),
    Size = UDim2.fromOffset(29,29),
    BackgroundColor3 = Color3.fromRGB(255,255,255),
    BorderSizePixel = 0
}, titleBar)
corner(logo, 9)
gradient(logo, Color3.fromRGB(66,133,244), Color3.fromRGB(52,190,151), 40)
local logoGlyph = text(logo, "G", 19, Color3.new(1,1,1), Enum.Font.GothamBold)
logoGlyph.Size = UDim2.fromScale(1,1)
logoGlyph.TextXAlignment = Enum.TextXAlignment.Center
local titleText = text(titleBar, TITLE, 12, Theme.text, Enum.Font.GothamBold)
titleText.Position = UDim2.fromOffset(50,0)
titleText.Size = UDim2.new(1,-210,1,0)
titleText.TextTruncate = Enum.TextTruncate.AtEnd

local controls = make("Frame", {
    AnchorPoint = Vector2.new(1,0),
    Position = UDim2.new(1,-8,0,0),
    Size = UDim2.fromOffset(144,43),
    BackgroundTransparency = 1
}, titleBar)

local function tinyControl(symbol, x, bg, callback)
    local b = make("TextButton", {
        Position = UDim2.fromOffset(x,7),
        Size = UDim2.fromOffset(39,29),
        BackgroundColor3 = bg,
        BorderSizePixel = 0,
        Text = symbol,
        TextColor3 = Theme.text,
        TextSize = symbol == "×" and 19 or 14,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false
    }, controls)
    corner(b, 8)
    b.Activated:Connect(callback)
    return b
end

local restoreButton
local minimizeButton = tinyControl("—",0,Theme.card,function()
    window.Visible = false
    local bubble = make("TextButton", {
        Name = "RestoreBubble",
        Position = UDim2.new(0,18,1,-75),
        Size = UDim2.fromOffset(52,52),
        BackgroundColor3 = Theme.blue,
        BorderSizePixel = 0,
        Text = "G",
        TextColor3 = Color3.new(1,1,1),
        TextSize = 22,
        Font = Enum.Font.GothamBold,
        ZIndex = 500
    },screen)
    corner(bubble,17)
    stroke(bubble,Color3.new(1,1,1),0.6,1)
    bubble.Activated:Connect(function()
        window.Visible = true
        bubble:Destroy()
        local goalSize = windowMaximized and UDim2.fromScale(1,1) or (restoredSize or UDim2.fromOffset(startW,startH))
        TweenService:Create(window,TweenInfo.new(0.2,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=goalSize}):Play()
    end)
end)

restoreButton = tinyControl("□",48,Theme.card,function()
    if not windowMaximized then
        restoredSize = window.Size
        restoredPosition = window.Position
        windowMaximized = true
        window.AnchorPoint = Vector2.new(0,0)
        TweenService:Create(window,TweenInfo.new(0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
            Position=UDim2.fromScale(0,0),Size=UDim2.fromScale(1,1)
        }):Play()
        restoreButton.Text = "❐"
    else
        windowMaximized = false
        window.AnchorPoint = Vector2.new(0.5,0.5)
        TweenService:Create(window,TweenInfo.new(0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
            Position=restoredPosition or UDim2.fromScale(0.5,0.5),
            Size=restoredSize or UDim2.fromOffset(startW,startH)
        }):Play()
        restoreButton.Text = "□"
    end
end)

tinyControl("×",96,Color3.fromRGB(126,43,55),function()
    if activePlayer then pcall(function() activePlayer:Stop() end) end
    screen:Destroy()
end)

local body = make("Frame", {
    Position=UDim2.fromOffset(0,43),
    Size=UDim2.new(1,0,1,-43),
    BackgroundTransparency=1
},window)

local rail = make("Frame", {
    Size=UDim2.new(0,64,1,0),
    BackgroundColor3=Theme.rail,
    BorderSizePixel=0
},body)

local railLogo = make("Frame", {
    Position=UDim2.new(0.5,-17,0,15),
    Size=UDim2.fromOffset(34,34),
    BackgroundColor3=Theme.blue,
    BorderSizePixel=0
},rail)
corner(railLogo,11)
gradient(railLogo,Color3.fromRGB(66,133,244),Color3.fromRGB(43,190,157),40)
local railG=text(railLogo,"G",22,Color3.new(1,1,1),Enum.Font.GothamBold)
railG.Size=UDim2.fromScale(1,1)
railG.TextXAlignment=Enum.TextXAlignment.Center

local railItems = {
    {name="Para você",icon="⌂"},
    {name="Filmes",icon="▣"},
    {name="Séries",icon="▤"},
    {name="Apps",icon="▦"},
    {name="Biblioteca",icon="▥"},
}
local railButtons = {}
local renderPage

local railHolder = make("Frame", {
    Position=UDim2.fromOffset(7,66),
    Size=UDim2.new(1,-14,0,260),
    BackgroundTransparency=1
},rail)
make("UIListLayout",{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder},railHolder)

local main = make("Frame", {
    Position=UDim2.new(0,64,0,0),
    Size=UDim2.new(1,-64,1,0),
    BackgroundColor3=Theme.bg,
    BorderSizePixel=0
},body)

local navigation = make("Frame", {
    Size=UDim2.new(1,0,0,54),
    BackgroundColor3=Theme.bg,
    BorderSizePixel=0
},main)

local navLogoText=text(navigation,"Google TV",15,Theme.text,Enum.Font.GothamBold)
navLogoText.Position=UDim2.fromOffset(20,0)
navLogoText.Size=UDim2.fromOffset(94,54)

local tabHolder=make("Frame",{
    Position=UDim2.fromOffset(115,0),
    Size=UDim2.new(1,-280,1,0),
    BackgroundTransparency=1
},navigation)
make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5)},tabHolder)

local searchButton=actionButton(navigation,"⌕",34,32,Theme.card,function()
    renderPage("Pesquisar")
end)
searchButton.Position=UDim2.new(1,-104,0,11)
searchButton.TextSize=19

local settingsButton=actionButton(navigation,"⚙",34,32,Theme.card,function()
    renderPage("Configurações")
end)
settingsButton.Position=UDim2.new(1,-60,0,11)
settingsButton.TextSize=16

local avatar=make("Frame",{
    Position=UDim2.new(1,-23,0,15),
    Size=UDim2.fromOffset(8,8),
    BackgroundColor3=Theme.blue,
    BorderSizePixel=0
},navigation)
corner(avatar,8)

local pageHolder=make("Frame",{
    Position=UDim2.fromOffset(0,54),
    Size=UDim2.new(1,0,1,-54),
    BackgroundTransparency=1,
    ClipsDescendants=true
},main)

local toastLayer=make("Frame",{
    Size=UDim2.fromScale(1,1),
    BackgroundTransparency=1,
    ZIndex=400,
    Active=false
},screen)

local function notify(message)
    local toast=make("Frame",{
        AnchorPoint=Vector2.new(1,1),
        Position=UDim2.new(1,-18,1,-18),
        Size=UDim2.fromOffset(300,48),
        BackgroundColor3=Theme.card2,
        BorderSizePixel=0,
        ZIndex=401
    },toastLayer)
    corner(toast,11)
    stroke(toast,Theme.blue,0.4,1)
    local label=text(toast,message,11,Theme.text,Enum.Font.GothamMedium)
    label.Position=UDim2.fromOffset(13,4)
    label.Size=UDim2.new(1,-26,1,-8)
    label.ZIndex=402
    task.delay(2.5,function()
        if toast and toast.Parent then
            TweenService:Create(toast,TweenInfo.new(0.18),{BackgroundTransparency=1}):Play()
            task.wait(0.2)
            if toast then toast:Destroy() end
        end
    end)
end

local function addAppToRecent(app)
    table.insert(recent,1,app)
    for i=#recent,2,-1 do
        if recent[i].name==app.name then table.remove(recent,i) end
    end
    while #recent>8 do table.remove(recent) end
end

local function makeScroll()
    local scroller=make("ScrollingFrame",{
        Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,
        BorderSizePixel=0,
        ScrollBarThickness=3,
        ScrollBarImageColor3=Theme.blue,
        CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y
    },pageHolder)
    make("UIPadding",{
        PaddingTop=UDim.new(0,14),
        PaddingBottom=UDim.new(0,24),
        PaddingLeft=UDim.new(0,22),
        PaddingRight=UDim.new(0,22)
    },scroller)
    make("UIListLayout",{Padding=UDim.new(0,15),SortOrder=Enum.SortOrder.LayoutOrder},scroller)
    return scroller
end

local function sectionHeading(parent, titleValue, subtitleValue)
    local wrap=make("Frame",{
        Size=UDim2.new(1,0,0,38),
        BackgroundTransparency=1
    },parent)
    local h=text(wrap,titleValue,15,Theme.text,Enum.Font.GothamBold)
    h.Position=UDim2.fromOffset(0,0)
    h.Size=UDim2.new(1,0,0,22)
    if subtitleValue then
        local sub=text(wrap,subtitleValue,9,Theme.muted)
        sub.Position=UDim2.fromOffset(0,21)
        sub.Size=UDim2.new(1,0,0,15)
    end
    return wrap
end

local function openApp(app)
    currentApp=app
    currentTab="App:"..app.name
    addAppToRecent(app)
    renderPage(currentTab)
end

local function makePoster(parent, media, width, height, callback)
    local card=make("TextButton",{
        AutoButtonColor=false,
        Text="",
        Size=UDim2.fromOffset(width or 168,height or 130),
        BackgroundColor3=media.colors and media.colors[1] or Theme.card,
        BorderSizePixel=0,
        ClipsDescendants=true
    },parent)
    corner(card,11)
    if media.colors then gradient(card,media.colors[1],media.colors[2],25) end
    local art=make("Frame",{
        AnchorPoint=Vector2.new(1,0.5),
        Position=UDim2.new(1,12,0.48,0),
        Size=UDim2.fromOffset(112,112),
        BackgroundColor3=Color3.new(1,1,1),
        BackgroundTransparency=0.91,
        BorderSizePixel=0
    },card)
    corner(art,60)
    local art2=make("Frame",{
        AnchorPoint=Vector2.new(1,0.5),
        Position=UDim2.new(1,-15,0.48,0),
        Size=UDim2.fromOffset(72,72),
        BackgroundColor3=Color3.new(1,1,1),
        BackgroundTransparency=0.91,
        BorderSizePixel=0
    },card)
    corner(art2,50)
    local name=text(card,media.title,12,Color3.new(1,1,1),Enum.Font.GothamBold)
    name.Position=UDim2.fromOffset(11,8)
    name.Size=UDim2.new(1,-20,0,36)
    name.TextYAlignment=Enum.TextYAlignment.Top
    local sub=text(card,media.subtitle or "Destaque",9,Color3.fromRGB(224,230,241))
    sub.Position=UDim2.fromOffset(11,height and height-28 or 102)
    sub.Size=UDim2.new(1,-20,0,17)
    card.Activated:Connect(function()
        if callback then callback(media) else
            currentMedia=media
            renderPage("Detalhes")
        end
    end)
    return card
end

local function horizontalMediaRow(parent, items, callback, width)
    local row=make("ScrollingFrame",{
        Size=UDim2.new(1,0,0,132),
        BackgroundTransparency=1,
        BorderSizePixel=0,
        ScrollBarThickness=2,
        ScrollBarImageColor3=Theme.blue,
        ScrollingDirection=Enum.ScrollingDirection.X,
        CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.X
    },parent)
    local layout=make("UIListLayout",{
        FillDirection=Enum.FillDirection.Horizontal,
        Padding=UDim.new(0,10),
        SortOrder=Enum.SortOrder.LayoutOrder
    },row)
    for _,item in ipairs(items) do makePoster(row,item,width or 168,122,callback) end
    return row
end

local function makeAppCard(parent, app, width, height)
    local card=make("TextButton",{
        AutoButtonColor=false,
        Text="",
        Size=UDim2.fromOffset(width or 148,height or 128),
        BackgroundColor3=Theme.card,
        BorderSizePixel=0
    },parent)
    corner(card,13)
    stroke(card,Color3.new(1,1,1),0.94,1)
    local badge=make("Frame",{
        Position=UDim2.fromOffset(12,12),
        Size=UDim2.fromOffset(42,42),
        BackgroundColor3=app.color,
        BorderSizePixel=0
    },card)
    corner(badge,12)
    local glyph=text(badge,app.icon,19,Color3.new(1,1,1),Enum.Font.GothamBold)
    glyph.Size=UDim2.fromScale(1,1)
    glyph.TextXAlignment=Enum.TextXAlignment.Center
    local nm=text(card,app.name,12,Theme.text,Enum.Font.GothamBold)
    nm.Position=UDim2.fromOffset(12,61)
    nm.Size=UDim2.new(1,-24,0,19)
    local ds=text(card,app.description,9,Theme.muted)
    ds.Position=UDim2.fromOffset(12,81)
    ds.Size=UDim2.new(1,-24,0,29)
    ds.TextYAlignment=Enum.TextYAlignment.Top
    card.Activated:Connect(function() openApp(app) end)
    return card
end

local function appGrid(parent, list)
    local wrap=make("Frame",{
        Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundTransparency=1
    },parent)
    make("UIGridLayout",{
        CellSize=UDim2.new(0,148,0,128),
        CellPadding=UDim2.fromOffset(10,10),
        SortOrder=Enum.SortOrder.LayoutOrder
    },wrap)
    for _,app in ipairs(list) do makeAppCard(wrap,app) end
    return wrap
end

local function makeHero(parent)
    local hero=make("Frame",{
        Size=UDim2.new(1,0,0,205),
        BackgroundColor3=Color3.fromRGB(30,46,76),
        BorderSizePixel=0,
        ClipsDescendants=true
    },parent)
    corner(hero,15)
    gradient(hero,Color3.fromRGB(35,83,133),Color3.fromRGB(48,37,88),15)

    local glow1=make("Frame",{
        AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(1,-120,0.5,0),
        Size=UDim2.fromOffset(245,245),
        BackgroundColor3=Color3.fromRGB(255,255,255),
        BackgroundTransparency=0.92,
        BorderSizePixel=0
    },hero)
    corner(glow1,140)
    local glow2=make("Frame",{
        AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(1,-120,0.5,0),
        Size=UDim2.fromOffset(165,165),
        BackgroundColor3=Color3.fromRGB(255,255,255),
        BackgroundTransparency=0.91,
        BorderSizePixel=0
    },hero)
    corner(glow2,100)

    local kicker=text(hero,"GOOGLE TV",9,Color3.fromRGB(205,222,255),Enum.Font.GothamBold)
    kicker.Position=UDim2.fromOffset(23,20)
    kicker.Size=UDim2.new(0.7,0,0,17)
    local headline=text(hero,"Entretenimento em um só lugar.",23,Theme.text,Enum.Font.GothamBold)
    headline.Position=UDim2.fromOffset(22,45)
    headline.Size=UDim2.new(0.72,0,0,38)
    local desc=text(hero,"Descubra seus aplicativos e organize sua experiência.",11,Color3.fromRGB(223,231,248))
    desc.Position=UDim2.fromOffset(23,86)
    desc.Size=UDim2.new(0.7,0,0,28)
    local explore=actionButton(hero,"Explorar aplicativos",150,34,Color3.fromRGB(41,57,88),function()
        renderPage("Apps")
    end)
    explore.Position=UDim2.fromOffset(22,137)
    return hero
end

local function addVideoPlayer(parent)
    local panel=make("Frame",{
        Size=UDim2.new(1,0,0,390),
        BackgroundColor3=Theme.card,
        BorderSizePixel=0
    },parent)
    corner(panel,14)
    local heading=text(panel,"PLAYER DE VÍDEO DO ROBLOX",11,Theme.text,Enum.Font.GothamBold)
    heading.Position=UDim2.fromOffset(15,10)
    heading.Size=UDim2.new(1,-30,0,22)

    local video=make("VideoFrame",{
        Position=UDim2.fromOffset(15,40),
        Size=UDim2.new(1,-30,0,230),
        BackgroundColor3=Color3.fromRGB(0,0,0),
        BorderSizePixel=0,
        Volume=0.5,
        Looped=false
    },panel)
    corner(video,9)

    local idBox=make("TextBox",{
        Position=UDim2.fromOffset(15,283),
        Size=UDim2.new(1,-155,0,34),
        BackgroundColor3=Theme.bg,
        BorderSizePixel=0,
        Text="",
        PlaceholderText="ID de um asset de vídeo do Roblox",
        PlaceholderColor3=Theme.muted,
        TextColor3=Theme.text,
        TextSize=11,
        Font=Enum.Font.Gotham,
        ClearTextOnFocus=false
    },panel)
    corner(idBox,8)

    local play=actionButton(panel,"Carregar e reproduzir",130,34,Theme.blue,function()
        local id=idBox.Text:match("%d+")
        if not id then
            notify("Informe um ID numérico de vídeo do Roblox.")
            return
        end
        pcall(function() video:Stop() end)
        local ok=pcall(function()
            video.Video="rbxassetid://"..id
            video:Play()
        end)
        if ok then
            activePlayer=video
            notify("Solicitação de reprodução enviada ao Roblox.")
        else
            notify("Não foi possível carregar esse asset de vídeo.")
        end
    end)
    play.Position=UDim2.new(1,-145,0,283)

    local note=text(panel,"Este player aceita somente assets de vídeo compatíveis e autorizados no Roblox. Ele não reproduz URLs, vídeos do YouTube ou catálogos de streaming.",9,Theme.muted)
    note.Position=UDim2.fromOffset(15,326)
    note.Size=UDim2.new(1,-30,0,49)
    note.TextYAlignment=Enum.TextYAlignment.Top
    return panel
end

local function clearPage()
    for _,obj in ipairs(pageHolder:GetChildren()) do obj:Destroy() end
end

local function setSelectedNav(tab)
    for name,buttonObj in pairs(railButtons) do
        local selected=name==tab
        buttonObj.BackgroundColor3=selected and Theme.card2 or Theme.rail
        buttonObj.TextColor3=selected and Theme.blue or Theme.muted
    end
    for _,child in ipairs(tabHolder:GetChildren()) do
        if child:IsA("TextButton") then
            local selected=child.Name=="Tab_"..tab
            child.TextColor3=selected and Theme.text or Theme.muted
            child.BackgroundColor3=selected and Theme.card or Theme.bg
        end
    end
end

renderPage=function(page)
    clearPage()
    currentTab=page
    setSelectedNav(page)

    local scroll=makeScroll()

    if page=="Para você" then
        makeHero(scroll)
        sectionHeading(scroll,"Continuar assistindo","Retome de onde parou")
        horizontalMediaRow(scroll,{featured[1],featured[2],featured[3],featured[4]})
        sectionHeading(scroll,"Seus aplicativos","Acesse rapidamente seus serviços")
        horizontalMediaRow(scroll,apps,function(item) openApp(item) end,apps[1] and 155)
        sectionHeading(scroll,"Descobrir","Sugestões para explorar")
        horizontalMediaRow(scroll,{featured[5],featured[6],featured[2]})
    elseif page=="Filmes" then
        sectionHeading(scroll,"Filmes","Coleção visual demonstrativa")
        horizontalMediaRow(scroll,{featured[1],featured[5],featured[6],featured[2],featured[3]},nil,185)
        sectionHeading(scroll,"Mais para explorar")
        horizontalMediaRow(scroll,{featured[4],featured[2],featured[1]},nil,185)
    elseif page=="Séries" then
        sectionHeading(scroll,"Séries","Coleção visual demonstrativa")
        horizontalMediaRow(scroll,{featured[3],featured[4],featured[2],featured[6]},nil,185)
        sectionHeading(scroll,"Em destaque")
        horizontalMediaRow(scroll,{featured[1],featured[5],featured[3]},nil,185)
    elseif page=="Apps" then
        sectionHeading(scroll,"Seus aplicativos","Abra uma interface local dentro do Roblox")
        appGrid(scroll,apps)
    elseif page=="Biblioteca" then
        sectionHeading(scroll,"Sua biblioteca","Aplicativos acessados recentemente e favoritos")
        if #recent>0 then
            horizontalMediaRow(scroll,recent,function(item) openApp(item) end,155)
        else
            local empty=text(scroll,"Seus aplicativos recentes aparecerão aqui.",11,Theme.muted)
            empty.Size=UDim2.new(1,0,0,34)
        end
        sectionHeading(scroll,"Favoritos")
        local favList={}
        for _,app in ipairs(apps) do if favorites[app.name] then table.insert(favList,app) end end
        if #favList>0 then appGrid(scroll,favList) else
            local empty=text(scroll,"Use a estrela na página de um aplicativo para adicioná-lo aos favoritos.",10,Theme.muted)
            empty.Size=UDim2.new(1,0,0,30)
        end
    elseif page=="Pesquisar" then
        sectionHeading(scroll,"Pesquisar","Busca local por aplicativos e coleções")
        local searchPanel=make("Frame",{
            Size=UDim2.new(1,0,0,48),
            BackgroundColor3=Theme.card,
            BorderSizePixel=0
        },scroll)
        corner(searchPanel,10)
        local searchBox=make("TextBox",{
            Position=UDim2.fromOffset(13,5),
            Size=UDim2.new(1,-26,1,-10),
            BackgroundTransparency=1,
            BorderSizePixel=0,
            Text="",
            PlaceholderText="Pesquisar aplicativos...",
            PlaceholderColor3=Theme.muted,
            TextColor3=Theme.text,
            TextSize=12,
            Font=Enum.Font.Gotham,
            ClearTextOnFocus=false
        },searchPanel)
        local results=make("Frame",{
            Size=UDim2.new(1,0,0,0),
            AutomaticSize=Enum.AutomaticSize.Y,
            BackgroundTransparency=1
        },scroll)
        local grid=make("UIGridLayout",{
            CellSize=UDim2.new(0,148,0,128),
            CellPadding=UDim2.fromOffset(10,10)
        },results)
        local function applySearch()
            for _,child in ipairs(results:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
            end
            local q=string.lower(searchBox.Text or "")
            for _,app in ipairs(apps) do
                if q=="" or string.find(string.lower(app.name),q,1,true) or string.find(string.lower(app.description),q,1,true) then
                    makeAppCard(results,app)
                end
            end
        end
        searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)
        applySearch()
    elseif page=="Configurações" then
        sectionHeading(scroll,"Configurações","Preferências locais do Google TV OS")
        local card=make("Frame",{Size=UDim2.new(1,0,0,115),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
        corner(card,12)
        local heading=text(card,"Aparência",13,Theme.text,Enum.Font.GothamBold)
        heading.Position=UDim2.fromOffset(14,10)
        heading.Size=UDim2.new(1,-28,0,24)
        local choices={{"Azul",Theme.blue},{"Verde",Theme.green},{"Roxo",Theme.purple},{"Ciano",Theme.cyan}}
        for i,entry in ipairs(choices) do
            local b=actionButton(card,entry[1],76,31,entry[2],function()
                notify("Cor de destaque selecionada: "..entry[1])
            end)
            b.Position=UDim2.fromOffset(14+(i-1)*86,58)
        end
        local info=make("Frame",{Size=UDim2.new(1,0,0,106),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
        corner(info,12)
        local ih=text(info,"Sobre os aplicativos",12,Theme.text,Enum.Font.GothamBold)
        ih.Position=UDim2.fromOffset(14,10)
        ih.Size=UDim2.new(1,-28,0,22)
        local it=text(info,"As telas dos serviços são interfaces locais demonstrativas. O Roblox não executa apps Android nem incorpora os serviços oficiais de streaming nesta janela.",10,Theme.muted)
        it.Position=UDim2.fromOffset(14,36)
        it.Size=UDim2.new(1,-28,0,58)
        it.TextYAlignment=Enum.TextYAlignment.Top
    elseif page=="Media Player" then
        sectionHeading(scroll,"Media Player","Reprodução dentro do cliente Roblox")
        addVideoPlayer(scroll)
    elseif page=="Detalhes" and currentMedia then
        sectionHeading(scroll,currentMedia.title,currentMedia.subtitle)
        local panel=make("Frame",{Size=UDim2.new(1,0,0,165),BackgroundColor3=currentMedia.colors and currentMedia.colors[1] or Theme.card,BorderSizePixel=0},scroll)
        corner(panel,14)
        if currentMedia.colors then gradient(panel,currentMedia.colors[1],currentMedia.colors[2],20) end
        local title=text(panel,currentMedia.title,23,Color3.new(1,1,1),Enum.Font.GothamBold)
        title.Position=UDim2.fromOffset(20,30)
        title.Size=UDim2.new(1,-40,0,38)
        local sub=text(panel,currentMedia.subtitle or "Destaque",11,Color3.fromRGB(235,238,245))
        sub.Position=UDim2.fromOffset(21,72)
        sub.Size=UDim2.new(1,-42,0,22)
        local msg=text(scroll,"Este cartão é uma demonstração visual da interface. Para reproduzir um vídeo, abra Media Player e informe um asset de vídeo autorizado do Roblox.",10,Theme.muted)
        msg.Size=UDim2.new(1,0,0,44)
    elseif string.sub(page,1,3)=="App" and currentApp then
        local app=currentApp
        local head=make("Frame",{Size=UDim2.new(1,0,0,116),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
        corner(head,13)
        local icon=make("Frame",{Position=UDim2.fromOffset(16,17),Size=UDim2.fromOffset(64,64),BackgroundColor3=app.color,BorderSizePixel=0},head)
        corner(icon,16)
        local glyph=text(icon,app.icon,27,Color3.new(1,1,1),Enum.Font.GothamBold)
        glyph.Size=UDim2.fromScale(1,1)
        glyph.TextXAlignment=Enum.TextXAlignment.Center
        local name=text(head,app.name,20,Theme.text,Enum.Font.GothamBold)
        name.Position=UDim2.fromOffset(94,17)
        name.Size=UDim2.new(1,-210,0,30)
        local desc=text(head,app.description.."  •  Interface no cliente",10,Theme.muted)
        desc.Position=UDim2.fromOffset(95,48)
        desc.Size=UDim2.new(1,-210,0,22)
        local fav=actionButton(head,favorites[app.name] and "★ Favorito" or "☆ Favoritar",100,31,Theme.card2,function()
            favorites[app.name]=not favorites[app.name]
            renderPage("App:"..app.name)
        end)
        fav.Position=UDim2.new(1,-115,0,20)
        local openPlayer=actionButton(head,"Abrir player",110,31,Theme.blue,function()
            renderPage("Media Player")
        end)
        openPlayer.Position=UDim2.new(1,-125,0,65)

        sectionHeading(scroll,"Explorar "..app.name,"Navegação interna demonstrativa")
        local innerTabs=make("Frame",{Size=UDim2.new(1,0,0,38),BackgroundTransparency=1},scroll)
        local tabNames=app.name=="YouTube" and {"Início","Shorts","Inscrições","Biblioteca"}
            or app.name=="Spotify" and {"Início","Buscar","Sua biblioteca"}
            or {"Destaques","Categorias","Minha lista"}
        for i,tabName in ipairs(tabNames) do
            local b=actionButton(innerTabs,tabName,math.max(78,#tabName*7),31,Theme.card2,function()
                notify(tabName.." • "..app.name)
            end)
            b.Position=UDim2.fromOffset((i-1)*math.max(88,#tabName*7+10),2)
        end
        sectionHeading(scroll,"Destaques","Exemplos locais; não são o catálogo oficial do serviço")
        horizontalMediaRow(scroll,featured,function(item)
            currentMedia=item
            renderPage("Detalhes")
        end,174)
        local disclaimer=make("Frame",{Size=UDim2.new(1,0,0,67),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
        corner(disclaimer,10)
        local dt=text(disclaimer,"Esta tela permanece dentro do Roblox. O serviço oficial, login, catálogo e streaming externo não são carregados por esta interface.",9,Theme.muted)
        dt.Position=UDim2.fromOffset(13,8)
        dt.Size=UDim2.new(1,-26,1,-16)
        dt.TextYAlignment=Enum.TextYAlignment.Center
    end
end

for _,item in ipairs(railItems) do
    local b=make("TextButton",{
        Size=UDim2.new(1,0,0,42),
        BackgroundColor3=item.name=="Para você" and Theme.card2 or Theme.rail,
        BorderSizePixel=0,
        Text=item.icon,
        TextColor3=item.name=="Para você" and Theme.blue or Theme.muted,
        TextSize=18,
        Font=Enum.Font.GothamBold,
        AutoButtonColor=false
    },railHolder)
    corner(b,11)
    b.Name="Rail_"..item.name
    railButtons[item.name]=b
    b.Activated:Connect(function() renderPage(item.name) end)
end

local topTabs={"Para você","Filmes","Séries","Apps","Biblioteca"}
for _,tab in ipairs(topTabs) do
    local b=make("TextButton",{
        Name="Tab_"..tab,
        Size=UDim2.fromOffset(tab=="Para você" and 85 or 67,34),
        BackgroundColor3=tab=="Para você" and Theme.card or Theme.bg,
        BorderSizePixel=0,
        Text=tab,
        TextColor3=tab=="Para você" and Theme.text or Theme.muted,
        TextSize=11,
        Font=Enum.Font.GothamSemibold,
        AutoButtonColor=false
    },tabHolder)
    corner(b,9)
    b.Activated:Connect(function() renderPage(tab) end)
end

-- Drag the window by its title area. Maximized windows stay fixed.
local dragging=false
local dragStart=nil
local dragOrigin=nil
titleBar.InputBegan:Connect(function(input)
    if windowMaximized then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true
        dragStart=input.Position
        dragOrigin=window.Position
        input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then dragging=false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local delta=input.Position-dragStart
        window.Position=UDim2.new(dragOrigin.X.Scale,dragOrigin.X.Offset+delta.X,dragOrigin.Y.Scale,dragOrigin.Y.Offset+delta.Y)
    end
end)

renderPage("Para você")
notify("Google TV OS v"..VERSION.." iniciado.")
print("[Google TV OS] "..TITLE.." v"..VERSION.." loaded.")
