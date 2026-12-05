--[[
    Google TV OS By @tiktoklucas._.01
    Version 3.0.0
    Xeno HTTP integrations for YouTube Data API and Spotify Web API.

    IMPORTANT:
    YouTube/Spotify metadata is real. Spotify playback controls an existing Spotify
    Connect device, not Roblox audio. Roblox ScreenGuis cannot run native Android
    apps, embed arbitrary websites, or decode the services streaming players.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
if not player then
    warn("[Google TV OS] LocalPlayer unavailable.")
    return
end

local GUI_NAME = "GoogleTVOS_By_tiktoklucas"
local TITLE = "Google TV OS By @tiktoklucas._.01"
local VERSION = "3.0.0"

local env = _G
pcall(function()
    if type(getgenv) == "function" then env = getgenv() end
end)


-- Xeno HTTP bridge (documented request() API; synchronous WinHTTP).
local serviceConfig = type(env.GoogleTVOSConfig) == "table" and env.GoogleTVOSConfig or {}
env.GoogleTVOSConfig = serviceConfig

local function percentEncode(value)
    return (tostring(value):gsub("([^%w%-_%.~])", function(char)
        return string.format("%%%02X", string.byte(char))
    end))
end

local function xenoHttp(options)
    local requestFunction
    pcall(function() requestFunction = request end)
    if type(requestFunction) ~= "function" and type(env.request) == "function" then requestFunction = env.request end
    if type(requestFunction) ~= "function" and type(env.syn) == "table" then
        requestFunction = env.syn.request or env.syn.http_request
    end
    if type(requestFunction) ~= "function" then return nil, "A função HTTP request() do Xeno não está disponível." end
    local ok, response = pcall(requestFunction, options)
    if not ok then return nil, "Falha HTTP: " .. tostring(response) end
    if type(response) ~= "table" then return nil, "Resposta HTTP inválida do Xeno." end
    local code = tonumber(response.StatusCode) or 0
    if response.Ok ~= true and (code < 200 or code >= 300) then
        return nil, "HTTP " .. tostring(code) .. ": " .. tostring(response.StatusMessage or response.Body or "Erro")
    end
    return response.Body or "", nil, code
end

local function decodeJson(body)
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok then return nil, "A resposta do serviço não veio em JSON válido." end
    return data
end

local function searchYouTube(query, apiKey)
    local url = "https://youtube.googleapis.com/youtube/v3/search?part=snippet&type=video&maxResults=8&q="
        .. percentEncode(query) .. "&key=" .. percentEncode(apiKey)
    local body, err = xenoHttp({Url=url, Method="GET", Headers={["Accept"]="application/json"}})
    if not body then return nil, err end
    local data, jsonErr = decodeJson(body)
    if not data then return nil, jsonErr end
    if data.error then return nil, tostring(data.error.message or "Erro na YouTube Data API.") end
    return data.items or {}
end

local function searchSpotify(query, token)
    local url = "https://api.spotify.com/v1/search?q=" .. percentEncode(query) .. "&type=track&limit=8"
    local body, err = xenoHttp({
        Url=url, Method="GET",
        Headers={["Accept"]="application/json",["Authorization"]="Bearer "..token}
    })
    if not body then return nil, err end
    local data, jsonErr = decodeJson(body)
    if not data then return nil, jsonErr end
    if data.error then
        local detail = type(data.error)=="table" and data.error.message or tostring(data.error)
        return nil, detail
    end
    return (data.tracks and data.tracks.items) or {}
end

local function playOnSpotifyConnect(uri, token)
    local body = HttpService:JSONEncode({uris={uri}})
    local _, err = xenoHttp({
        Url="https://api.spotify.com/v1/me/player/play",
        Method="PUT",
        Headers={
            ["Accept"]="application/json",
            ["Content-Type"]="application/json",
            ["Authorization"]="Bearer "..token
        },
        Body=body
    })
    return err == nil, err
end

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
        local msg=text(scroll,"Este cartão é uma demonstração visual de conteúdo dentro do sistema.",10,Theme.muted)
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
        if app.name=="YouTube" then
            sectionHeading(scroll,"Pesquisa real do YouTube","Resultados oficiais da YouTube Data API")
            local credential=make("Frame",{Size=UDim2.new(1,0,0,78),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(credential,11)
            local keyBox=make("TextBox",{
                Position=UDim2.fromOffset(12,10),Size=UDim2.new(1,-112,0,31),
                BackgroundColor3=Theme.bg,BorderSizePixel=0,Text=serviceConfig.youtubeApiKey or "",
                PlaceholderText="YouTube Data API key",PlaceholderColor3=Theme.muted,
                TextColor3=Theme.text,TextSize=10,Font=Enum.Font.Gotham,ClearTextOnFocus=false
            },credential)
            corner(keyBox,8)
            local saveKey=actionButton(credential,"Salvar chave",88,31,Theme.card2,function()
                local value=keyBox.Text:gsub("%s","")
                serviceConfig.youtubeApiKey=value~="" and value or nil
                notify(value~="" and "Chave guardada na memória do Xeno." or "Chave removida.")
            end)
            saveKey.Position=UDim2.new(1,-100,0,10)
            local keyNote=text(credential,"A chave fica apenas em getgenv() nesta sessão. Restrinja-a à YouTube Data API.",9,Theme.muted)
            keyNote.Position=UDim2.fromOffset(12,47)
            keyNote.Size=UDim2.new(1,-24,0,20)

            local searchCard=make("Frame",{Size=UDim2.new(1,0,0,52),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(searchCard,10)
            local queryBox=make("TextBox",{
                Position=UDim2.fromOffset(10,9),Size=UDim2.new(1,-115,0,34),
                BackgroundColor3=Theme.bg,BorderSizePixel=0,Text="",
                PlaceholderText="Pesquisar vídeos...",PlaceholderColor3=Theme.muted,
                TextColor3=Theme.text,TextSize=11,Font=Enum.Font.Gotham,ClearTextOnFocus=false
            },searchCard)
            corner(queryBox,8)
            local searchButton=actionButton(searchCard,"Pesquisar",92,34,Theme.blue,nil)
            searchButton.Position=UDim2.new(1,-102,0,9)
            local status=text(scroll,"Configure sua chave e pesquise para consultar resultados reais.",10,Theme.muted)
            status.Size=UDim2.new(1,0,0,24)
            local results=make("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},scroll)
            make("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},results)

            local function runSearch()
                local key=keyBox.Text:gsub("%s","")
                local query=queryBox.Text
                if key=="" then status.Text="Informe sua chave da YouTube Data API."; return end
                if query:gsub("%s","")=="" then status.Text="Digite o que deseja pesquisar."; return end
                serviceConfig.youtubeApiKey=key
                status.Text="Consultando YouTube..."
                for _,child in ipairs(results:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
                local items,err=searchYouTube(query,key)
                if not items then status.Text="Falha na pesquisa: "..tostring(err); return end
                status.Text=tostring(#items).." resultado(s) recebido(s) do YouTube."
                for _,item in ipairs(items) do
                    local snippet=item.snippet or {}
                    local videoId=item.id and item.id.videoId or ""
                    local card=make("Frame",{Size=UDim2.new(1,0,0,72),BackgroundColor3=Theme.card,BorderSizePixel=0},results)
                    corner(card,9)
                    local title=text(card,snippet.title or "Vídeo sem título",11,Theme.text,Enum.Font.GothamSemibold)
                    title.Position=UDim2.fromOffset(12,8)
                    title.Size=UDim2.new(1,-24,0,25)
                    title.TextTruncate=Enum.TextTruncate.AtEnd
                    local channel=text(card,tostring(snippet.channelTitle or "Canal desconhecido").."  •  ID "..tostring(videoId),9,Theme.muted)
                    channel.Position=UDim2.fromOffset(12,37)
                    channel.Size=UDim2.new(1,-24,0,18)
                    channel.TextTruncate=Enum.TextTruncate.AtEnd
                    local desc=text(card,snippet.description or "",8,Theme.muted)
                    desc.Position=UDim2.fromOffset(12,54)
                    desc.Size=UDim2.new(1,-24,0,14)
                    desc.TextTruncate=Enum.TextTruncate.AtEnd
                end
                if #items==0 then status.Text="O YouTube não retornou resultados." end
            end
            searchButton.Activated:Connect(runSearch)
            queryBox.FocusLost:Connect(function(enterPressed) if enterPressed then runSearch() end end)
            local notice=make("Frame",{Size=UDim2.new(1,0,0,58),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(notice,9)
            local noticeText=text(notice,"A busca e os metadados são reais. A API do YouTube não fornece um player incorporável ao Roblox; esta tela não finge reproduzir vídeos.",9,Theme.muted)
            noticeText.Position=UDim2.fromOffset(12,7)
            noticeText.Size=UDim2.new(1,-24,1,-14)
            noticeText.TextYAlignment=Enum.TextYAlignment.Center

        elseif app.name=="Spotify" then
            sectionHeading(scroll,"Spotify Connect","Busca real e controle de um dispositivo Spotify autorizado")
            local credential=make("Frame",{Size=UDim2.new(1,0,0,80),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(credential,11)
            local tokenBox=make("TextBox",{
                Position=UDim2.fromOffset(12,10),Size=UDim2.new(1,-112,0,31),
                BackgroundColor3=Theme.bg,BorderSizePixel=0,Text=serviceConfig.spotifyAccessToken or "",
                PlaceholderText="Spotify OAuth access token",PlaceholderColor3=Theme.muted,
                TextColor3=Theme.text,TextSize=10,Font=Enum.Font.Gotham,ClearTextOnFocus=false
            },credential)
            corner(tokenBox,8)
            local saveToken=actionButton(credential,"Salvar token",88,31,Theme.card2,function()
                local value=tokenBox.Text:gsub("%s","")
                serviceConfig.spotifyAccessToken=value~="" and value or nil
                notify(value~="" and "Token guardado apenas na memória do Xeno." or "Token removido.")
            end)
            saveToken.Position=UDim2.new(1,-100,0,10)
            local tokenNote=text(credential,"Use access token OAuth com user-modify-playback-state. Nunca cole seu client secret.",9,Theme.muted)
            tokenNote.Position=UDim2.fromOffset(12,47)
            tokenNote.Size=UDim2.new(1,-24,0,25)

            local searchCard=make("Frame",{Size=UDim2.new(1,0,0,52),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(searchCard,10)
            local queryBox=make("TextBox",{
                Position=UDim2.fromOffset(10,9),Size=UDim2.new(1,-115,0,34),
                BackgroundColor3=Theme.bg,BorderSizePixel=0,Text="",
                PlaceholderText="Pesquisar músicas e artistas...",PlaceholderColor3=Theme.muted,
                TextColor3=Theme.text,TextSize=11,Font=Enum.Font.Gotham,ClearTextOnFocus=false
            },searchCard)
            corner(queryBox,8)
            local searchButton=actionButton(searchCard,"Pesquisar",92,34,Theme.blue,nil)
            searchButton.Position=UDim2.new(1,-102,0,9)
            local status=text(scroll,"Cole seu access token OAuth e pesquise no catálogo Spotify.",10,Theme.muted)
            status.Size=UDim2.new(1,0,0,24)
            local results=make("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},scroll)
            make("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},results)

            local function runSearch()
                local token=tokenBox.Text:gsub("%s","")
                local query=queryBox.Text
                if token=="" then status.Text="Informe seu access token OAuth do Spotify."; return end
                if query:gsub("%s","")=="" then status.Text="Digite o nome de uma música ou artista."; return end
                serviceConfig.spotifyAccessToken=token
                status.Text="Consultando catálogo do Spotify..."
                for _,child in ipairs(results:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
                local tracks,err=searchSpotify(query,token)
                if not tracks then status.Text="Falha na pesquisa: "..tostring(err); return end
                status.Text=tostring(#tracks).." faixa(s) encontrada(s) no Spotify."
                for _,track in ipairs(tracks) do
                    local artists={}
                    for _,artist in ipairs(track.artists or {}) do table.insert(artists,artist.name or "") end
                    local card=make("Frame",{Size=UDim2.new(1,0,0,66),BackgroundColor3=Theme.card,BorderSizePixel=0},results)
                    corner(card,9)
                    local title=text(card,track.name or "Faixa sem título",11,Theme.text,Enum.Font.GothamSemibold)
                    title.Position=UDim2.fromOffset(12,7)
                    title.Size=UDim2.new(1,-164,0,23)
                    title.TextTruncate=Enum.TextTruncate.AtEnd
                    local meta=text(card,table.concat(artists,", ").."  •  "..tostring(track.album and track.album.name or ""),9,Theme.muted)
                    meta.Position=UDim2.fromOffset(12,33)
                    meta.Size=UDim2.new(1,-164,0,20)
                    meta.TextTruncate=Enum.TextTruncate.AtEnd
                    local play=actionButton(card,"Tocar no Spotify",126,30,Theme.green,function()
                        local ok,playError=playOnSpotifyConnect(track.uri,token)
                        if ok then
                            status.Text="Comando enviado ao Spotify Connect. O áudio toca no dispositivo Spotify ativo, não dentro do Roblox."
                        else
                            status.Text="Falha ao iniciar: "..tostring(playError)..". Verifique Premium, escopo e dispositivo ativo."
                        end
                    end)
                    play.Position=UDim2.new(1,-138,0,18)
                end
                if #tracks==0 then status.Text="O Spotify não retornou faixas." end
            end
            searchButton.Activated:Connect(runSearch)
            queryBox.FocusLost:Connect(function(enterPressed) if enterPressed then runSearch() end end)
            local notice=make("Frame",{Size=UDim2.new(1,0,0,62),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(notice,9)
            local noticeText=text(notice,"A pesquisa usa a Web API oficial. A reprodução controla um dispositivo Spotify Connect; o Roblox não recebe nem renderiza o áudio.",9,Theme.muted)
            noticeText.Position=UDim2.fromOffset(12,7)
            noticeText.Size=UDim2.new(1,-24,1,-14)
            noticeText.TextYAlignment=Enum.TextYAlignment.Center

        elseif app.name=="Netflix" then
            sectionHeading(scroll,"Netflix","Reprodução oficial não disponibilizada para incorporação")
            local limitation=make("Frame",{Size=UDim2.new(1,0,0,100),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(limitation,10)
            local limitationText=text(limitation,"A Netflix não oferece uma API pública de reprodução para incorporar o catálogo e o player ao Roblox. Não vou mostrar catálogo inventado nem fingir que o streaming funciona.",10,Theme.muted)
            limitationText.Position=UDim2.fromOffset(14,10)
            limitationText.Size=UDim2.new(1,-28,1,-20)
            limitationText.TextYAlignment=Enum.TextYAlignment.Center
        else
            sectionHeading(scroll,"Integração","Este aplicativo ainda não possui uma API oficial integrada.")
            local info=make("Frame",{Size=UDim2.new(1,0,0,82),BackgroundColor3=Theme.card,BorderSizePixel=0},scroll)
            corner(info,10)
            local infoText=text(info,"Nenhum login, catálogo ou reprodução será simulado como se fosse um serviço real.",10,Theme.muted)
            infoText.Position=UDim2.fromOffset(14,10)
            infoText.Size=UDim2.new(1,-28,1,-20)
            infoText.TextYAlignment=Enum.TextYAlignment.Center
        end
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
