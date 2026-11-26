-- KALIBRACJA — okno debug w nakładce CET
-- Otwórz nakładkę CET (klawisz przypisany do CET) -> okno "Kalibracja — debug".
-- Suwak nadpisuje kalibrację WSZYSTKICH klas broni na żywo. Prawdziwa kalibracja (save) się nie zmienia.

local overlayOpen = false
local override = false
local value = 0.15
local lastSent = -1
local dumpResult = nil
local armorResult = nil
local sysName = "Kalibracja.Core.KalibracjaSystem"

local function getSystem()
    local container = Game.GetScriptableSystemsContainer()
    if container == nil then return nil end
    return container:Get(CName.new(sysName))
end

local spawnName = "Kalibracja.Debug.KalSpawnSystem"
local spawnCats = { "Bossowie", "Mechy", "Drony", "Androidy" }
local spawnCat = 0
local spawnNames = {}
local spawnFilter = ""
local spawnDist = 10.0
local weaponCats = { "Cala palna", "Pistolety", "PM", "Karabiny", "Precyzyjne", "Strzelby", "Ciezka" }
local weaponCat = 0
local weaponNames = {}
local weaponFilter = ""
local weaponMsg = nil

local function getSpawnSystem()
    local container = Game.GetScriptableSystemsContainer()
    if container == nil then return nil end
    return container:Get(CName.new(spawnName))
end

local function push(sys)
    sys:DebugSetOverride(override, value)
    lastSent = value
end

registerForEvent("onInit", function()
    print("[KalibracjaDebug] zaladowany")
end)

registerForEvent("onOverlayOpen", function() overlayOpen = true end)
registerForEvent("onOverlayClose", function() overlayOpen = false end)

registerForEvent("onDraw", function()
    if not overlayOpen then return end

    ImGui.SetNextWindowSize(520, 0, ImGuiCond.FirstUseEver)
    if ImGui.Begin("Kalibracja — debug") then
        local sys = getSystem()
        if sys == nil then
            ImGui.Text("System Kalibracji niedostepny (wczytaj gre).")
        else
            local changed
            override, changed = ImGui.Checkbox("Nadpisz kalibracje (test)", override)
            if changed then push(sys) end

            value, changed = ImGui.SliderFloat("c_eff", value, 0.0, 2.0, "%.2f")
            if changed and override and math.abs(value - lastSent) >= 0.005 then push(sys) end

            if ImGui.Button("0.00") then value = 0.0; if override then push(sys) end end
            ImGui.SameLine()
            if ImGui.Button("0.15 start") then value = 0.15; if override then push(sys) end end
            ImGui.SameLine()
            if ImGui.Button("0.30 ~vanilla") then value = 0.30; if override then push(sys) end end
            ImGui.SameLine()
            if ImGui.Button("0.60") then value = 0.60; if override then push(sys) end end
            ImGui.SameLine()
            if ImGui.Button("1.00") then value = 1.0; if override then push(sys) end end
            ImGui.SameLine()
            if ImGui.Button("1.50") then value = 1.5; if override then push(sys) end end
            ImGui.SameLine()
            if ImGui.Button("2.00") then value = 2.0; if override then push(sys) end end
            if value > 1.0 then
                ImGui.TextWrapped("Powyzej 1.0 = przekalibrowanie (tylko test, prawdziwa kalibracja konczy sie na 1.0)")
            end

            ImGui.Separator()
            ImGui.TextWrapped(sys:DebugInfo())

            ImGui.Separator()
            ImGui.Text("Dzwiek headshota (smiertelne trafienie w glowe)")
            local current = sys:PingIndex()
            for i = 0, 7 do
                if ImGui.Button("Odsluchaj##p" .. i) then sys:DebugPlayPing(i) end
                ImGui.SameLine()
                if ImGui.Button((i == current and "[WYBRANY]" or "Wybierz") .. "##w" .. i) then sys:DebugSetPing(i) end
                ImGui.SameLine()
                ImGui.Text(tostring(i + 1) .. ". " .. sys:DebugPingName(i))
            end

            ImGui.Separator()
            if ImGui.CollapsingHeader("Przywolaj bossa / maszyne (test fazy 6)") then
                local sp = getSpawnSystem()
                if sp == nil then
                    ImGui.Text("System przywolywania niedostepny.")
                else
                    for c = 0, 3 do
                        if c > 0 then ImGui.SameLine() end
                        if ImGui.RadioButton(spawnCats[c + 1] .. "##cat", spawnCat == c) then spawnCat = c end
                    end
                    if ImGui.Button("Wczytaj liste") then
                        spawnNames = {}
                        local n = sp:DebugBuildList(spawnCat)
                        for i = 0, n - 1 do spawnNames[i + 1] = sp:DebugName(i) end
                    end
                    ImGui.SameLine()
                    if ImGui.Button("Usun przywolanych") then sp:DebugClear() end
                    ImGui.SameLine()
                    ImGui.Text(tostring(#spawnNames) .. " pozycji")
                    spawnDist = ImGui.SliderFloat("Odleglosc (m)", spawnDist, 4.0, 30.0)
                    spawnFilter = ImGui.InputText("Szukaj", spawnFilter, 64)
                    local f = string.lower(spawnFilter or "")
                    if ImGui.BeginChild("kal_spawn_list", 0, 260, true) then
                        for i, name in ipairs(spawnNames) do
                            if f == "" or string.find(string.lower(name), f, 1, true) then
                                if ImGui.SmallButton("Przywolaj##s" .. i) then sp:DebugSpawn(i - 1, spawnDist) end
                                ImGui.SameLine()
                                ImGui.Text(name)
                            end
                        end
                    end
                    ImGui.EndChild()
                    ImGui.TextWrapped("Przywolany pojawia sie przed V i jest wrogi. Slabe punkty i fazy niektorych bossow fabularnych dzialaja tylko w ich misjach.")
                end
            end

            ImGui.Separator()
            if ImGui.CollapsingHeader("Bron (test)") then
                local sp = getSpawnSystem()
                if sp == nil then
                    ImGui.Text("System przywolywania niedostepny.")
                else
                    for c = 0, 6 do
                        if c > 0 and c ~= 4 then ImGui.SameLine() end
                        if ImGui.RadioButton(weaponCats[c + 1] .. "##wcat", weaponCat == c) then weaponCat = c end
                    end
                    if ImGui.Button("Wczytaj liste##w") then
                        weaponNames = {}
                        local n = sp:DebugBuildWeaponList(weaponCat)
                        for i = 0, n - 1 do weaponNames[i + 1] = sp:DebugWeaponName(i) end
                    end
                    ImGui.SameLine()
                    if ImGui.Button("Daj amunicje") then sp:DebugGiveAmmo(); weaponMsg = "Amunicja dodana" end
                    ImGui.SameLine()
                    ImGui.Text(tostring(#weaponNames) .. " pozycji")
                    weaponFilter = ImGui.InputText("Szukaj##w", weaponFilter, 64)
                    local f = string.lower(weaponFilter or "")
                    if ImGui.BeginChild("kal_weapon_list", 0, 260, true) then
                        for i, name in ipairs(weaponNames) do
                            if f == "" or string.find(string.lower(name), f, 1, true) then
                                if ImGui.SmallButton("Daj##b" .. i) then
                                    weaponMsg = (sp:DebugGiveWeapon(i - 1) and "Wydano: " or "Nie udalo sie: ") .. name
                                end
                                ImGui.SameLine()
                                ImGui.Text(name)
                            end
                        end
                    end
                    ImGui.EndChild()
                    if weaponMsg then ImGui.TextWrapped(weaponMsg) end
                    ImGui.TextWrapped("Bron trafia do ekwipunku razem z amunicja. Poziom i jakosc ustala gra (wg poziomu V lub rekordu).")
                end
            end

            ImGui.Separator()
            if ImGui.Button("Zrzut perkow do logu") then
                dumpResult = "Zapisano perkow: " .. tostring(sys:DebugDumpPerks())
            end
            if dumpResult then ImGui.SameLine(); ImGui.Text(dumpResult) end
            if ImGui.Button("Zrzut pancerza V do logu") then
                local sp = getSpawnSystem()
                if sp ~= nil then
                    armorResult = "Zapisano wszczepow: " .. tostring(sp:DebugDumpPlayerArmor())
                end
            end
            if armorResult then ImGui.SameLine(); ImGui.Text(armorResult) end
        end
    end
    ImGui.End()
end)
