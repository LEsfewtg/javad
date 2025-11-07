
repeat wait() until game:IsLoaded()
repeat wait() until game.Players.LocalPlayer and game.Players.LocalPlayer.Character
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local LocalPlayer = Players.LocalPlayer
local UnitDataModule = ReplicatedStorage.Modules.Data.Entities:FindFirstChild("Units")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GuiService = game:GetService('GuiService')
local VirtualInputManager = game:GetService('VirtualInputManager')

function ClickButtonsNew(buttonName, clickPosition)
    local screenSize = workspace.CurrentCamera.ViewportSize

    if clickPosition == "bottom-left" then
        local clickX, clickY = 50, screenSize.Y - 50
        VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, false, game, 0)
        return
    end

    if type(buttonName) ~= "string" or buttonName == "" then
        warn("ClickButtonsNew: buttonName is nil/empty")
        return
    end

    local cancelButtons = playerGui:FindFirstChild("PopupScreen")
        and playerGui.PopupScreen:FindFirstChild("BaseCancelFrame")
        and playerGui.PopupScreen.BaseCancelFrame:FindFirstChild("Main")
        and playerGui.PopupScreen.BaseCancelFrame.Main:FindFirstChild("Buttons")
        and playerGui.PopupScreen.BaseCancelFrame.Main.Buttons:FindFirstChild("Cancel")

    local button = cancelButtons and cancelButtons:FindFirstChild(buttonName, true)

    if button then
        GuiService.SelectedObject = button
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
        task.wait(0.1)
        GuiService.SelectedObject = nil
    else
        warn("Button not found: " .. tostring(buttonName))
    end
end

local function AutoRewards()
    task.spawn(function()
        while true do
            local rewardsGui = playerGui:FindFirstChild("RewardsDisplay")
            if rewardsGui then
                while rewardsGui.Parent do
                    ClickButtonsNew(nil, "bottom-left")
                    task.wait(0.2)
                end
            end
            task.wait(1)
        end
    end)
end
local _acp_running = false

local function AutoClickPoup()
    if _acp_running then return end
    _acp_running = true

    task.spawn(function()
        while true do
            local popup = playerGui:FindFirstChild("PopupScreen")
            if popup then
                while popup.Parent do
                    pcall(function()
                        ClickButtonsNew("Button")
                    end)
                    task.wait(0.1)
                    if not playerGui:FindFirstChild("PopupScreen") then
                        break
                    end
                end
            end
            task.wait(0.2)
        end
    end)
end

local function settings()
    local folder = "Shouko-AV"
    local filePath = player.Name .. "_av_settings.json"

    if not isfolder(folder) then
        makefolder(folder)
    end

    if isfile(filePath) then
        return
    end

    local list = {
        "AutoSkipWaves",
        "LowDetailMode",
        "DisableVisualEffects",
        "DisableDamageIndicators",
        "DisableEnemyTags",
        "SkipSummonAnimation",
        "Rare",
        "Epic",
        "Legendary"
    }

    local ev = ReplicatedStorage.Networking.Settings.SettingsEvent
    for _, s in ipairs(list) do
        ev:FireServer("Toggle", s)
    end

    writefile(filePath, "Nhin cai con cac ba may")
end

local function TeleportPlayer(loc)
    local locations = {
        Lobby = Vector3.new(100,100,100),
        Room = Vector3.new(269.788,17.268,-162.936)
    }
    local pos = locations[loc]
    if not pos then return end
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(pos)
    end
end

function LockFPS()
    local success, fpsCap = pcall(function()
        return getgenv().Config["Misc"]["Lock FPS"]
    end)

    if success and typeof(fpsCap) == "number" and fpsCap > 0 then
        if setfpscap then
            setfpscap(fpsCap)
        end
    end
end


local function normalizeNumber(str)
    if type(str) ~= "string" then return tonumber(str) or 0 end
    local clean = str:gsub("[,%s]", "")
    return tonumber(clean) or 0
end
local function GetCurrenciesDirectLobby()
    local ok, mod = pcall(function()
        return require(game.StarterPlayer.Modules.Player.CurrencyHandler)
    end)
    if ok and type(mod) == "table" then
        local getter = rawget(mod, "GetCurrencies") or mod.GetCurrencies
        if type(getter) == "function" then
            local ok2, res = pcall(function() return getter() end)
            if ok2 and type(res) == "table" then
                return res
            end
        end
    end
    return {}
end

local function GetCurrencyLobby(name)
    local t = GetCurrenciesDirectLobby()
    local v = t and t[name]
    if typeof and typeof(v) == "number" then return v end
    if type(v) == "number" then return v end
    if type(v) == "string" then return normalizeNumber(v) end
    return 0
end
local function GetCurrenciesDirect()
    local ok, mod = pcall(function()
        return require(game.StarterPlayer.Modules.Gameplay.Player.CurrencyHandler)
    end)
    if ok and type(mod) == "table" then
        local getter = rawget(mod, "GetCurrencies") or mod.GetCurrencies
        if type(getter) == "function" then
            local ok2, res = pcall(function() return getter() end)
            if ok2 and type(res) == "table" then
                return res
            end
        end
    end
    return {}
end

local function GetCurrency(name)
    local t = GetCurrenciesDirect()
    local v = t and t[name]
    if typeof and typeof(v) == "number" then return v end
    if type(v) == "number" then return v end
    if type(v) == "string" then return normalizeNumber(v) end
    return 0
end

local function formatNumber(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local left, num, right = string.match(s, '^([^%d]*%d)(%d*)(.-)$')
    return left .. (num:reverse():gsub('(%d%d%d)', '%1,'):reverse()) .. right
end

local function sendWebhook(name, lv, icedTeaDelta)
    local currentIcedTea = GetCurrency("IcedTea")
    local http = game:GetService("HttpService")

    local Message = {
        ['username'] = "Shouko Notification",
        ["embeds"] = {{
            ["title"] = "Anime Vanguards - Check",
            ["color"] = 0x09FFF8,
            ["description"] = string.format(
                "Players: || %s ||\nLevel: %s\nRewards:\n+ %s Ice Tea [%s]\n",
                tostring(name),
                tostring(lv),
                formatNumber(icedTeaDelta or 0),
                formatNumber(currentIcedTea or 0)
            ),
            ["image"] = {
                ["url"] = "https://cdn.discordapp.com/attachments/1405558527065329819/1407991602089168949/Black_and_White_Simple_Minimalist_Pitch_Deck_Marketing_Presentation_-_Cover.png"
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }

    request({
        Url = getgenv().Config["Webhook"]["Url"],
        Method = "POST",
        Headers = {["Content-Type"] = "application/json"},
        Body = http:JSONEncode(Message)
    })
end

local function getIcedTeaFromGui()
    local icedTea = 0
    local currencies = playerGui:FindFirstChild("HUD")
        and playerGui.HUD:FindFirstChild("Main")
        and playerGui.HUD.Main:FindFirstChild("Currencies")

    if currencies then
        for _, frame in ipairs(currencies:GetChildren()) do
            local icon, amount = frame:FindFirstChild("Icon"), frame:FindFirstChild("Amount")
            if icon and amount and icon:IsA("ImageLabel") and icon.Image == "rbxassetid://82367645016830" then
                icedTea = normalizeNumber(amount.Text)
                break
            end
        end
    end
    return icedTea
end
local function getNeeds()
    local icedTeaNeed = normalizeNumber(tostring((getgenv().Config and getgenv().Config["Ice Tea"]) or 0))
    local levelNeed   = tonumber((getgenv().Config and getgenv().Config["Level"]) or 0) or 0
    return icedTeaNeed, levelNeed
end

local function getIcedTeaAnywhere()
    local v = tonumber(GetCurrencyLobby("IcedTea")) or 0
    if v <= 0 then v = tonumber(GetCurrency("IcedTea")) or 0 end
    if v <= 0 then v = tonumber(getIcedTeaFromGui()) or 0 end
    return v
end

local function getLevelFromGui()
    local label
    if playerGui:FindFirstChild("Hotbar") 
        and playerGui.Hotbar:FindFirstChild("Main") 
        and playerGui.Hotbar.Main:FindFirstChild("Level") 
        and playerGui.Hotbar.Main.Level:FindFirstChild("Level") then

        label = playerGui.Hotbar.Main.Level.Level
    end
    if not label then
        if playerGui:FindFirstChild("HUD") 
            and playerGui.HUD:FindFirstChild("Main") 
            and playerGui.HUD.Main:FindFirstChild("Level") 
            and playerGui.HUD.Main.Level:FindFirstChild("Level") then

            label = playerGui.HUD.Main.Level.Level
        end
    end
    if label and label:IsA("TextLabel") then
        local text = label.Text or ""
        local num = text:match("Level%s+(%d+)")
        return tonumber(num) or 0
    end

    return 0
end

local function getLevelAndExp()
    local label
    if playerGui:FindFirstChild("Hotbar") 
        and playerGui.Hotbar:FindFirstChild("Main") 
        and playerGui.Hotbar.Main:FindFirstChild("Level") 
        and playerGui.Hotbar.Main.Level:FindFirstChild("Level") then
        label = playerGui.Hotbar.Main.Level.Level
    end
    if not label and playerGui:FindFirstChild("HUD") 
        and playerGui.HUD:FindFirstChild("Main") 
        and playerGui.HUD.Main:FindFirstChild("Level") 
        and playerGui.HUD.Main.Level:FindFirstChild("Level") then
        label = playerGui.HUD.Main.Level.Level
    end
    if label and label:IsA("TextLabel") then
        local t = label.Text or ""
        local lv = tonumber(t:match("Level%s+(%d+)")) or 0
        local cur, max = t:match("%[(%d+)%/(%d+)%]")
        return lv, tonumber(cur) or 0, tonumber(max) or 0
    end
    return 0,0,0
end


local function SummonFirst()
    local gem = GetCurrency('Gems'); if gem == 0 then gem = normalizeNumber(playerGui.HUD.Main.Currencies.Gems.Amount.Text) or 0 end
    if gem>=50 then
        local count = math.floor(gem/50)
        ReplicatedStorage.Networking.Units.SummonEvent:FireServer("SummonMany","Special",count)
    end
end

local function equipBest()
    ReplicatedStorage.Networking.Units.EquipEvent:FireServer("UnequipAll")
    local unitsFolder = playerGui:FindFirstChild("Windows") and playerGui.Windows:FindFirstChild("Units")
    if not unitsFolder then return end
    local unitsFolderNode = unitsFolder.Holder.Main.Units
    local UnitData = {}
    if UnitDataModule and UnitDataModule:IsA("ModuleScript") then
        local ok,res = pcall(require,UnitDataModule) if ok then UnitData=res end
    end
    local unitDamage = {}
    if UnitData.GetUnits then
        local ok,all = pcall(UnitData.GetUnits)
        if ok then
            for n,st in pairs(all) do
                if st.Upgrades and st.Upgrades[1] then unitDamage[n]=st.Upgrades[1].Damage or 0 end
            end
        end
    end
    local sorted = {}
    for n,d in pairs(unitDamage) do table.insert(sorted,{name=n,damage=d}) end
    table.sort(sorted,function(a,b) return a.damage>b.damage end)
    local equipped, count = {},0
    for _,ud in ipairs(sorted) do
        if count>=6 then break end
        for _,file in ipairs(unitsFolderNode:GetChildren()) do
            local holder=file:FindFirstChild("Holder")
            local main=holder and holder:FindFirstChild("Main")
            local unitNameObj=main and main:FindFirstChild("UnitName")
            if unitNameObj and unitNameObj.Text==ud.name and not equipped[ud.name] then
                equipped[ud.name]=true count+=1
                ReplicatedStorage.Networking.Units.EquipEvent:FireServer("Equip",file.Name)
                task.wait(1) break
            end
        end
    end
end

local function enableAntiIdle()
    local GC=getconnections or get_signal_cons
    if GC then for _,c in pairs(GC(player.Idled)) do if c.Disable then c.Disable(c) elseif c.Disconnect then c.Disconnect(c) end end
    else local vu=game:GetService("VirtualUser") player.Idled:Connect(function() vu:CaptureController() vu:ClickButton2(Vector2.new()) end) end
end

local function ClaimAllBTP()
    ReplicatedStorage.Networking.BattlepassEvent:FireServer("ClaimAll")
end

local function JoinEvent()
    ReplicatedStorage.Networking.Summer.SummerLTMEvent:FireServer("Create")
    task.wait(1)
    ReplicatedStorage.Networking.LobbyEvent:FireServer("StartMatch")
end

local AutoPlayRunning = false
local SavedUIDs = {}
local function AutoClaim()
    task.spawn(function()
        for i = 1, 7 do
            local args = { "Claim", i }
            ReplicatedStorage.Networking.NewPlayerRewardsEvent:FireServer(unpack(args))
            task.wait(0.2)
        end

        for i = 1, 7 do
            local args = { "Claim", { "Anniversary", i } }
            ReplicatedStorage.Networking.DailyRewardEvent:FireServer(unpack(args))
            task.wait(0.2)
        end

        for i = 1, 7 do
            local args = { "Claim", { "Special", i } }
            ReplicatedStorage.Networking.DailyRewardEvent:FireServer(unpack(args))
            task.wait(0.2)
        end

        ReplicatedStorage.Networking.Quests.ClaimQuest:FireServer("ClaimAll")
        ReplicatedStorage.Networking.BattlepassEvent:FireServer("ClaimAll")
    end)
end

local function AutoPlay()
    print("chayjjj")
    if AutoPlayRunning then return end
    AutoPlayRunning = true
    task.spawn(function()
        print("spawnnn")
        local function parseYen(t) return tonumber((t:gsub("[^%d]", ""))) or 0 end
        local function getUnitData(n)
            local function search(f)
                for _, c in ipairs(f:GetChildren()) do
                    if c:IsA("ModuleScript") and c.Name == n then
                        return require(c)
                    elseif c:IsA("Folder") then
                        local f2 = search(c)
                        if f2 then return f2 end
                    end
                end
            end
            return search(ReplicatedStorage.Modules.Data.Entities.UnitsData.Default)
        end
        local function getUnitIndex(n)
            local h = require(ReplicatedStorage.Modules.Data.Entities.EntityIDHandler.Units)
            for i, v in ipairs(h) do if v == n then return i end end
        end

        local hotbar = playerGui:WaitForChild("Hotbar")
local mainHB = hotbar:WaitForChild("Main")
local unitsHB = mainHB:WaitForChild("Units")
local slot1   = unitsHB:WaitForChild("1")
local ut      = slot1:WaitForChild("UnitTemplate")
local holder  = ut:WaitForChild("Holder")
local main    = holder:WaitForChild("Main")
local unitName = main:WaitForChild("UnitName").Text

local yenLabel = mainHB:WaitForChild("Yen")

        local data = getUnitData(unitName) if not data then AutoPlayRunning=false return end
        local idx = getUnitIndex(unitName) if not idx then AutoPlayRunning=false return end

        
        local function getYen() return parseYen(yenLabel.Text) end

        while getYen() < (data.Price or 0) do task.wait(1) end
        ReplicatedStorage.Networking.UnitEvent:FireServer("Render", {unitName, idx, Vector3.new(-368, 14, -206), 0})
        task.wait(3)
        for _, m in ipairs(workspace.Units:GetChildren()) do
            if m.Name ~= "" and not table.find(SavedUIDs, m.Name) then
                table.insert(SavedUIDs, m.Name) 
            end
        end

        for _, uid in ipairs(SavedUIDs) do
            for _, up in ipairs(data.Upgrades or {}) do
                while getYen() < (up.Price or 0) do task.wait(1) end
                ReplicatedStorage.Networking.UnitEvent:FireServer("Upgrade", uid)
            end
        end

        AutoPlayRunning=false
    end)
end

local function getWave()
    local hud = playerGui:FindFirstChild("HUD"); if not hud then return nil end
    local map = hud:FindFirstChild("Map"); if not map then return nil end
    local wavesAmount = map:FindFirstChild("WavesAmount")
    if not wavesAmount or type(wavesAmount.Text) ~= "string" then return nil end
 
    local num = wavesAmount.Text:match("(%d+)")
    return tonumber(num)
end


local function ResetUIDsOnWave()
    task.spawn(function()
        while task.wait(1) do
            local wave = getWave()
            if wave and wave >= 10 then
                table.clear(SavedUIDs)
                break
            end
        end
    end)
end

local function RealIcedTea()
    task.wait(2)
    local hud = playerGui:FindFirstChild("HUD")
    if not hud then return nil end

    local map = hud:FindFirstChild("Map")
    if not map then return nil end

    local rewards = map:FindFirstChild("StageRewards")
    if not rewards then return nil end

    local icedTea = rewards:FindFirstChild("IcedTea")
    if not icedTea then return nil end

    local amountLabel = icedTea:FindFirstChild("Amount")
    if not amountLabel or not amountLabel:IsA("TextLabel") then return nil end
    local rawText = amountLabel.Text or ""
    local value = normalizeNumber(rawText)

    return value
end


local _apm_running = false
local _apm_last_sig = nil

local function AutoPickModifiers()
    if _apm_running then return end
    _apm_running = true

    task.spawn(function()
        local PRIORITY = { "Wild Card", "Unit Draw", "Nightmare" }

        while true do
            local modsRoot = playerGui:FindFirstChild("Modifiers")
            local modifiers = modsRoot and modsRoot:FindFirstChild("Modifiers") or nil
            local main = modifiers and modifiers:FindFirstChild("Main") or nil

            if main then
      
                local names = {}
                for _, child in ipairs(main:GetChildren()) do
                    if child:IsA("Frame") and type(child.Name) == "string" and child.Name ~= "" then
                        table.insert(names, child.Name)
                    end
                end

                if #names > 0 then
                    table.sort(names)
                    local sig = table.concat(names, "|")
                    if sig ~= _apm_last_sig then
                        _apm_last_sig = sig

                        
                        local pick = names[1]
                        for _, pref in ipairs(PRIORITY) do
                            for _, n in ipairs(names) do
                                if n == pref then
                                    pick = pref
                                    break
                                end
                            end
                            if pick == pref then break end
                        end

                        pcall(function()
                            ReplicatedStorage.Networking.ModifierEvent:FireServer("Choose", pick)
                        end)
                    end
                end
            end

            task.wait(0.15)
        end
    end)
end

function StartGame()
    task.spawn(AutoClickPoup)
    task.spawn(AutoPickModifiers)

    local _voted_retry = false
    local _voted_restart = false
    local autoplayActive = false
    local lastWave = 0
    local lastEndscreen = false
    local RESTART_REVOTE_COOLDOWN = 8
    local lastRestartVoteAt = 0
    local restartPhase = false

    task.spawn(function()
        while task.wait(1) do
            local wave = getWave()
            local hasEnd = playerGui:FindFirstChild("EndScreen") ~= nil

            if hasEnd then
                _voted_retry = false
                _voted_restart = false
                autoplayActive = false
                restartPhase = false
                ReplicatedStorage.Networking.EndScreen.VoteEvent:FireServer("Retry")
                task.spawn(function()
                    repeat task.wait(1) until getWave() and getWave() <= 8
                    ReplicatedStorage.Networking.SkipWaveEvent:FireServer("Skip")
                    AutoPlay()
                    autoplayActive = true
                end)
                lastEndscreen = true
            elseif lastEndscreen and not hasEnd then
                _voted_retry = false
                _voted_restart = false
                autoplayActive = false
                restartPhase = false
                lastEndscreen = false
            end

            if wave and lastWave and wave < lastWave and wave <= 3 then
                _voted_retry = false
                _voted_restart = false
                autoplayActive = false
                restartPhase = false
                lastRestartVoteAt = 0
            end

            lastWave = wave or lastWave

            if wave and wave <= 8 and not autoplayActive then
                ReplicatedStorage.Networking.SkipWaveEvent:FireServer("Skip")
                task.wait(1)
                AutoPlay()
                LockFPS()
                autoplayActive = true
            end

            if wave and wave >= 10 then
                if not restartPhase then
                    local icedTeaGained = RealIcedTea() or 0
                    sendWebhook(player.Name, getLevelFromGui(), icedTeaGained)
                    ResetUIDsOnWave()
                    restartPhase = true
                end
                local now = os.clock()
                if not _voted_restart or (now - lastRestartVoteAt) >= RESTART_REVOTE_COOLDOWN then
                    ReplicatedStorage.Networking.MatchRestartSettingEvent:FireServer("Vote")
                    _voted_restart = true
                    lastRestartVoteAt = now
                end
            else
                restartPhase = false
            end

            local icedTeaNeed = getgenv().Config and getgenv().Config["Ice Tea"]
            if icedTeaNeed and GetCurrency("IcedTea") >= icedTeaNeed then
                ReplicatedStorage.Networking.TeleportEvent:FireServer("Lobby")
                break
            end
        end
    end)
end



local AutoPlayV2Running = false
local SPAWN_TIMEOUT = 1 

local function calculateSpiralPosition(startPosition, index, spacing)
    spacing = spacing or 1 
    local layer = math.ceil((math.sqrt(index) - 1) / 2)
    local layerStartIndex = (2 * layer - 1) ^ 2 + 1
    local offset = index - layerStartIndex
    local layerSize = layer * 2

    local x, z
    if offset < layerSize then
        x = layer
        z = -layer + offset
    elseif offset < layerSize * 2 then
        x = layer - (offset - layerSize)
        z = layer
    elseif offset < layerSize * 3 then
        x = -layer
        z = layer - (offset - layerSize * 2)
    else
        x = -layer + (offset - layerSize * 3)
        z = -layer
    end

    return startPosition + Vector3.new(x * spacing, 0, z * spacing)
end

local unitCache = {}

local function AutoPlayV2(startPos, spacing)
    if AutoPlayV2Running then return end
    AutoPlayV2Running = true
    unitCache = {}

    task.spawn(function()
        local function parseYen(t) return tonumber((t:gsub("[^%d]", ""))) or 0 end
        local function getUnitData(n)
            local function search(f)
                for _, c in ipairs(f:GetChildren()) do
                    if c:IsA("ModuleScript") and c.Name == n then
                        return require(c)
                    elseif c:IsA("Folder") then
                        local f2 = search(c)
                        if f2 then return f2 end
                    end
                end
            end
            return search(ReplicatedStorage.Modules.Data.Entities.UnitsData.Default)
        end
        local function getUnitIndex(n)
            local h = require(ReplicatedStorage.Modules.Data.Entities.EntityIDHandler.Units)
            for i, v in ipairs(h) do if v == n then return i end end
        end

        local units = {}
        for i = 1, 3 do
            local slot = playerGui.Hotbar.Main.Units:FindFirstChild(tostring(i))
            if slot then
                local unitTemplate = slot:FindFirstChild("UnitTemplate")
                if unitTemplate then
                    local holder = unitTemplate:FindFirstChild("Holder")
                    if holder and holder:FindFirstChild("Main") and holder.Main:FindFirstChild("UnitName") then
                        local uName = holder.Main.UnitName.Text
                        if uName ~= "" then
                            local data = getUnitData(uName)
                            local idx = getUnitIndex(uName)
                            if data and idx then
                                table.insert(units, {
                                    Name = uName,
                                    Data = data,
                                    Index = idx
                                })
                            end
                        end
                    end
                end
            end
        end

        local yenLabel = playerGui.Hotbar.Main.Yen
        local function getYen() return parseYen(yenLabel.Text) end

        local posIndex = 1
        for _, unit in ipairs(units) do
            local maxP = unit.Data.MaxPlacements or 1
            local placed = 0
            while placed < maxP do
                while getYen() < (unit.Data.Price or 0) do task.wait(1) end
                local placePos = calculateSpiralPosition(startPos, posIndex, spacing)
                local oldUIDs = {}
                for _, m in ipairs(workspace.Units:GetChildren()) do
                    oldUIDs[m.Name] = true
                end
                ReplicatedStorage.Networking.UnitEvent:FireServer("Render", {unit.Name, unit.Index, placePos, 0})
                local newUID
                local timeout = os.clock() + SPAWN_TIMEOUT
                repeat
                    task.wait(0.2)
                    for _, m in ipairs(workspace.Units:GetChildren()) do
                        if not oldUIDs[m.Name] then
                            newUID = m.Name
                            break
                        end
                    end
                until newUID ~= nil or os.clock() > timeout
                if newUID then
                    local data = getUnitData(unit.Name)
                    local maxUpgrade = #(data.Upgrades or {})
                    unitCache[#unitCache + 1] = {
                        UID = newUID,
                        Name = unit.Name,
                        CurrentUpgrade = 0,
                        MaxUpgrade = maxUpgrade
                    }
                    placed += 1
                end
                posIndex += 1
            end
        end

        task.spawn(function()
            for _, entry in ipairs(unitCache) do
                while entry.CurrentUpgrade < entry.MaxUpgrade do
                    local data = nil
                    for _, item in ipairs(units) do
                        if item.Name == entry.Name then data = item.Data break end
                    end
                    if not data or not data.Upgrades then break end
                    local nextUpgrade = data.Upgrades[entry.CurrentUpgrade + 1]
                    if nextUpgrade and getYen() >= (nextUpgrade.Price or 0) then
                        ReplicatedStorage.Networking.UnitEvent:FireServer("Upgrade", entry.UID)
                        entry.CurrentUpgrade += 1
                        task.wait(1)
                    else
                        task.wait(1)
                    end
                end
            end
        end)

        AutoPlayV2Running = false
    end)
end

local function StartGameV2(startPos)
    task.spawn(function()
        local autoplayActive = false
        while task.wait(1) do
            local wave = getWave()
            if wave and (wave == 0 or wave == 1 or wave == 2 or wave == 3 or wave == 4) and not autoplayActive then
                ReplicatedStorage.Networking.SkipWaveEvent:FireServer("Skip")
                task.wait(1)
                AutoPlayV2(startPos)
                LockFPS()
                autoplayActive = true
            end

            if playerGui:FindFirstChild("EndScreen") then
                task.wait(1)
                AutoPlayV2Running = false
                ReplicatedStorage.Networking.EndScreen.VoteEvent:FireServer("Retry")
                autoplayActive = false
            end
        end
    end)
end


local function MonitorInGameProgress(mode)
    task.spawn(function()
        local icedTeaNeed = (getgenv().Config and getgenv().Config["Ice Tea"]) or math.huge
        local levelNeed   = (getgenv().Config and getgenv().Config["Level"])   or math.huge

        while task.wait(2) do
            if mode == "IceTea" then
                local curTea = GetCurrency("IcedTea")
                if curTea >= icedTeaNeed then
                    ReplicatedStorage.Networking.TeleportEvent:FireServer("Lobby")
                    break
                end
            elseif mode == "Level" then
                local curLv = getLevelFromGui()
                if curLv >= levelNeed then
                    ReplicatedStorage.Networking.TeleportEvent:FireServer("Lobby")
                    break
                end
            else
                warn("[Monitor] mode không hợp lệ:", tostring(mode))
                break
            end
        end
    end)
end


function StartInLobby()
    local codes = {"THEONE", "SUMMER", "IAMTHEONEWHODECIDES", "Sasageyo", "TheWorld", "Freedom", "kat", "PysephBirthday", "Spring", "Sorry4Bugs"}
    local fileName = "Shouko-AV/" .. player.Name .. "_settingss.json"
    local networking = game:GetService("ReplicatedStorage").Networking
    
    if isfile(fileName) then
        return
    end
    writefile(fileName, "Nhin cai con cac ba may")
    local steps = {
        {
            action = function()
                networking.State.DialogueEvent:FireServer("Interact", {
                    "StarterUnitDialogue", 1, "Okay!"
                })
            end,
            waitTime = 1
        },
        {
            action = function()
                networking.State.DialogueEvent:FireServer("Interact", {
                    "StarterUnitDialogue", 2, "Okay!"
                })
            end,
            waitTime = 1
        },
        {
            action = function()
                networking.State.DialogueEvent:FireServer("Interact", {
                    "StarterUnitDialogue", 2, "Yeah!"
                })
            end,
            waitTime = 1
        },
        {
            action = function()
                networking.Units.UnitSelectionEvent:FireServer("Select", "Luffo")
            end,
            waitTime = 1
        },
        {
            action = function()
                networking.DailyRewardEvent:FireServer("Claim", 1)
            end,
            waitTime = 1
        }
    }
    for _, step in ipairs(steps) do
        step.action()
        if step.waitTime then
            wait(step.waitTime)
        end
    end
end

function JoinFarmLV()
    local join = {
        [1] = "AddMatch",
        [2] = {
            ["Difficulty"] = "Normal",
            ["Act"] = "Act1",
            ["StageType"] = "Story",
            ["Stage"] = "Stage1",
            ["FriendsOnly"] = false
        }
    }
    ReplicatedStorage.Networking.LobbyEvent:FireServer(unpack(join))
    task.wait(1)
    local start = { [1] = "StartMatch" }
    ReplicatedStorage.Networking.LobbyEvent:FireServer(unpack(start))
end

local function hasEscanor()
    local unitsFolder = playerGui:FindFirstChild("Windows") and playerGui.Windows:FindFirstChild("Units")
    if not unitsFolder then return false end
    unitsFolder = unitsFolder.Holder.Main.Units

    for _, file in ipairs(unitsFolder:GetChildren()) do
        local holder = file:FindFirstChild("Holder")
        local main = holder and holder:FindFirstChild("Main")
        local unitNameObj = main and main:FindFirstChild("UnitName")

        if unitNameObj and unitNameObj:IsA("TextLabel") then
            if unitNameObj.Text == "Iscanur (Pride)" then
                return true
            end
        end
    end
    return false
end
local function AutoEscanor()
    local icedTeaNeed, levelNeed = getNeeds()
    if getIcedTeaAnywhere() < icedTeaNeed or (tonumber(getLevelFromGui()) or 0) < levelNeed then
        return
    end
    while getIcedTeaAnywhere() >= 1500 do
        if hasEscanor() then break end
        local args = { [1] = "SummonTen", [2] = "Summer" }
        ReplicatedStorage.Networking.Units.SummonEvent:FireServer(unpack(args))
        task.wait(1)
    end
end
function Lobby()
    settings()
    StartInLobby()
    AutoClaim()
    equipBest()
    AutoEscanor()
    local icedTeaNeed, levelNeed = getNeeds()
    local curTea = getIcedTeaAnywhere()
    local curLv  = tonumber(getLevelFromGui()) or 0
    if curTea < icedTeaNeed then
        JoinEvent()
    elseif curLv < levelNeed then
        JoinFarmLV()
    else
        print("[Lobby] Targets met. Standing by.")
    end
end


local function InGame()
    task.wait(5)
    task.spawn(AutoRewards)
    local icedTeaNeed = getgenv().Config and getgenv().Config["Ice Tea"] or 0
    local levelNeed   = getgenv().Config and getgenv().Config["Level"] or 0
    local curenTea = GetCurrency("IcedTea")
    local curLv  = getLevelFromGui()

    if curenTea < icedTeaNeed then
  
        StartGame()
        print("chay")
        task.spawn(function() MonitorInGameProgress("IceTea") end)

    elseif curLv < levelNeed then
    
        StartGameV2(Vector3.new(444.7916259765625, 3.743302822113037, -332.8198547363281))
        task.spawn(function() MonitorInGameProgress("Level") end)

    else
        ReplicatedStorage.Networking.TeleportEvent:FireServer("Lobby")
    end
end

local function main()
    if game.PlaceId == 16146832113 then
        task.wait(5)
        Lobby()
    elseif game.PlaceId == 16277809958 then
        InGame()
    else
        print("[Shouko - Kaitun] Support game Anime Vanguards")
    end
end
local function changeacc()
    local c = getgenv().Config and getgenv().Config["Change Acc"]
    if not c then return end
    task.spawn(function()
        local f = player.Name..".txt"
        if isfile(f) then return end
        while task.wait(3) do
            local g = GetCurrency("Gems")
            local t = GetCurrency("IcedTea")
            local l = getLevelFromGui()
            local e = hasEscanor()
            if (c["Has escanor"].Enable and e)
            or (c["Enough gem"].Enable and g >= (c["Enough gem"].Amount or 0))
            or (c["Enough icetead"].Enable and t >= (c["Enough icetead"].Amount or 0))
            or (c["Enough level"].Enable and l >= (c["Enough level"].Amount or 0)) then
                writefile(f, "Completed-FG")
                break
            end
        end
    end)
end

loadstring(game:HttpGet("https://raw.githubusercontent.com/junggamyeon/MyScript/refs/heads/main/betterfps.lua"))()

task.spawn(changeacc)
enableAntiIdle()
main()
