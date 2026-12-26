local RES_NAME = GetCurrentResourceName()

Config = Config or {}

local Apts = {}
local WarnedFloors = {}
local LoggedFloors = {}
local LoadedFloors = {}

local FloorInfo = {}
local FloorAptKeys = {}
local OrderedFloors = {}

local LOAD_RADIUS = 37.0
local HEIGHT_WINDOW = 3.5
local CHECK_INTERVAL = 500
local CAFE_OPEN_SET = "cafeopen"
local CAFE_CLOSED_SET = "cafeclosed"
local CAFE_INTERIOR = {
    ipl = "zydrec_kt_apt_int_lobby_milo",
    coords = vector3(-824.128845, -792.353, 22.9797134),
}
local CAFE_INTERIOR_ID = 0
local CAFE_LAST_OPEN = nil

local VALID_MODES = {
    empty = true,
    basic = true,
    full  = true,
}

local function isFloorModeValid(floor)
    return floor
        and Config.FloorModes
        and VALID_MODES[Config.FloorModes[floor]]
        or false
end

local function dbg(...)
    if Config.Debug then
        print(("^3[%s]^0 "):format(RES_NAME), ...)
    end
end

local APT_DEFS = {
    ["1f1"] =  { ipl = "zydrec_kt_apt_int_room_1f1_milo",  coords = vector3(-835.6151, -798.275269, 34.27061) },
    ["1f2"] =  { ipl = "zydrec_kt_apt_int_room_1f2_milo",  coords = vector3(-835.6151, -798.275269, 37.97475) },
    ["1f3"] =  { ipl = "zydrec_kt_apt_int_room_1f3_milo",  coords = vector3(-835.6151, -798.275269, 41.678936) },
    ["1f4"] =  { ipl = "zydrec_kt_apt_int_room_1f4_milo",  coords = vector3(-835.6151, -798.275269, 45.3831177) },
    ["1f5"] =  { ipl = "zydrec_kt_apt_int_room_1f5_milo",  coords = vector3(-835.6151, -798.275269, 49.0873) },
    ["1f6"] =  { ipl = "zydrec_kt_apt_int_room_1f6_milo",  coords = vector3(-835.6151, -798.275269, 52.7914848) },
    ["1f7"] =  { ipl = "zydrec_kt_apt_int_room_1f7_milo",  coords = vector3(-835.6151, -798.275269, 56.4956627) },
    ["1f8"] =  { ipl = "zydrec_kt_apt_int_room_1f8_milo",  coords = vector3(-835.6151, -798.275269, 60.19985) },
    ["1f9"] =  { ipl = "zydrec_kt_apt_int_room_1f9_milo",  coords = vector3(-835.6151, -798.275269, 63.904026) },
    ["2f10"] = { ipl = "zydrec_kt_apt_int_room_2f10_milo", coords = vector3(-827.3215, -798.275269, 67.60741) },
    ["2f1"] =  { ipl = "zydrec_kt_apt_int_room_2f1_milo",  coords = vector3(-827.3215, -798.275269, 34.2698135) },
    ["2f2"] =  { ipl = "zydrec_kt_apt_int_room_2f2_milo",  coords = vector3(-827.3215, -798.275269, 37.9739532) },
    ["2f3"] =  { ipl = "zydrec_kt_apt_int_room_2f3_milo",  coords = vector3(-827.3215, -798.275269, 41.67814) },
    ["2f4"] =  { ipl = "zydrec_kt_apt_int_room_2f4_milo",  coords = vector3(-827.3215, -798.275269, 45.38232) },
    ["2f5"] =  { ipl = "zydrec_kt_apt_int_room_2f5_milo",  coords = vector3(-827.3215, -798.275269, 49.0865021) },
    ["2f6"] =  { ipl = "zydrec_kt_apt_int_room_2f6_milo",  coords = vector3(-827.3215, -798.275269, 52.7906876) },
    ["2f7"] =  { ipl = "zydrec_kt_apt_int_room_2f7_milo",  coords = vector3(-827.3215, -798.275269, 56.4948654) },
    ["2f8"] =  { ipl = "zydrec_kt_apt_int_room_2f8_milo",  coords = vector3(-827.3215, -798.275269, 60.19905) },
    ["2f9"] =  { ipl = "zydrec_kt_apt_int_room_2f9_milo",  coords = vector3(-827.3215, -798.275269, 63.9032326) },
    ["3f10"] = { ipl = "zydrec_kt_apt_int_room_3f10_milo", coords = vector3(-819.098755, -798.275269, 67.6066055) },
    ["3f1"] =  { ipl = "zydrec_kt_apt_int_room_3f1_milo",  coords = vector3(-819.098755, -798.275269, 34.2690163) },
    ["3f2"] =  { ipl = "zydrec_kt_apt_int_room_3f2_milo",  coords = vector3(-819.098755, -798.275269, 37.973156) },
    ["3f3"] =  { ipl = "zydrec_kt_apt_int_room_3f3_milo",  coords = vector3(-819.098755, -798.275269, 41.67734) },
    ["3f4"] =  { ipl = "zydrec_kt_apt_int_room_3f4_milo",  coords = vector3(-819.098755, -798.275269, 45.3815231) },
    ["3f5"] =  { ipl = "zydrec_kt_apt_int_room_3f5_milo",  coords = vector3(-819.098755, -798.275269, 49.0857048) },
    ["3f6"] =  { ipl = "zydrec_kt_apt_int_room_3f6_milo",  coords = vector3(-819.098755, -798.275269, 52.78989) },
    ["3f7"] =  { ipl = "zydrec_kt_apt_int_room_3f7_milo",  coords = vector3(-819.098755, -798.275269, 56.49407) },
    ["3f8"] =  { ipl = "zydrec_kt_apt_int_room_3f8_milo",  coords = vector3(-819.098755, -798.275269, 60.1982536) },
    ["3f9"] =  { ipl = "zydrec_kt_apt_int_room_3f9_milo",  coords = vector3(-819.098755, -798.275269, 63.90243) },
    ["4f10"] = { ipl = "zydrec_kt_apt_int_room_4f10_milo", coords = vector3(-810.8405, -798.275269, 67.6066055) },
    ["4f1"] =  { ipl = "zydrec_kt_apt_int_room_4f1_milo",  coords = vector3(-810.8405, -798.275269, 34.2690125) },
    ["4f2"] =  { ipl = "zydrec_kt_apt_int_room_4f2_milo",  coords = vector3(-810.8405, -798.275269, 37.9731522) },
    ["4f3"] =  { ipl = "zydrec_kt_apt_int_room_4f3_milo",  coords = vector3(-810.8405, -798.275269, 41.6773376) },
    ["4f4"] =  { ipl = "zydrec_kt_apt_int_room_4f4_milo",  coords = vector3(-810.8405, -798.275269, 45.38152) },
    ["4f5"] =  { ipl = "zydrec_kt_apt_int_room_4f5_milo",  coords = vector3(-810.8405, -798.275269, 49.0857) },
    ["4f6"] =  { ipl = "zydrec_kt_apt_int_room_4f6_milo",  coords = vector3(-810.8405, -798.275269, 52.7898865) },
    ["4f7"] =  { ipl = "zydrec_kt_apt_int_room_4f7_milo",  coords = vector3(-810.8405, -798.275269, 56.4940643) },
    ["4f8"] =  { ipl = "zydrec_kt_apt_int_room_4f8_milo",  coords = vector3(-810.8405, -798.275269, 60.19825) },
    ["4f9"] =  { ipl = "zydrec_kt_apt_int_room_4f9_milo",  coords = vector3(-810.8405, -798.275269, 63.90243) },
    ["5f10"] = { ipl = "zydrec_kt_apt_int_room_5f10_milo", coords = vector3(-812.257568, -786.7247, 67.6066055) },
    ["5f1"] =  { ipl = "zydrec_kt_apt_int_room_5f1_milo",  coords = vector3(-812.257568, -786.7247, 34.2690163) },
    ["5f2"] =  { ipl = "zydrec_kt_apt_int_room_5f2_milo",  coords = vector3(-812.257568, -786.7247, 37.973156) },
    ["5f3"] =  { ipl = "zydrec_kt_apt_int_room_5f3_milo",  coords = vector3(-812.257568, -786.7247, 41.67734) },
    ["5f4"] =  { ipl = "zydrec_kt_apt_int_room_5f4_milo",  coords = vector3(-812.257568, -786.7247, 45.3815231) },
    ["5f5"] =  { ipl = "zydrec_kt_apt_int_room_5f5_milo",  coords = vector3(-812.257568, -786.7247, 49.0857048) },
    ["5f6"] =  { ipl = "zydrec_kt_apt_int_room_5f6_milo",  coords = vector3(-812.257568, -786.7247, 52.78989) },
    ["5f7"] =  { ipl = "zydrec_kt_apt_int_room_5f7_milo",  coords = vector3(-812.257568, -786.7247, 56.49407) },
    ["5f8"] =  { ipl = "zydrec_kt_apt_int_room_5f8_milo",  coords = vector3(-812.257568, -786.7247, 60.1982536) },
    ["5f9"] =  { ipl = "zydrec_kt_apt_int_room_5f9_milo",  coords = vector3(-812.257568, -786.7247, 63.90243) },
    ["6f10"] = { ipl = "zydrec_kt_apt_int_room_6f10_milo", coords = vector3(-820.515747, -786.7247, 67.6066055) },
    ["6f1"] =  { ipl = "zydrec_kt_apt_int_room_6f1_milo",  coords = vector3(-820.515747, -786.7247, 34.2690163) },
    ["6f2"] =  { ipl = "zydrec_kt_apt_int_room_6f2_milo",  coords = vector3(-820.515747, -786.7247, 37.973156) },
    ["6f3"] =  { ipl = "zydrec_kt_apt_int_room_6f3_milo",  coords = vector3(-820.515747, -786.7247, 41.67734) },
    ["6f4"] =  { ipl = "zydrec_kt_apt_int_room_6f4_milo",  coords = vector3(-820.515747, -786.7247, 45.3815231) },
    ["6f5"] =  { ipl = "zydrec_kt_apt_int_room_6f5_milo",  coords = vector3(-820.515747, -786.7247, 49.0857048) },
    ["6f6"] =  { ipl = "zydrec_kt_apt_int_room_6f6_milo",  coords = vector3(-820.515747, -786.7247, 52.78989) },
    ["6f7"] =  { ipl = "zydrec_kt_apt_int_room_6f7_milo",  coords = vector3(-820.515747, -786.7247, 56.49407) },
    ["6f8"] =  { ipl = "zydrec_kt_apt_int_room_6f8_milo",  coords = vector3(-820.515747, -786.7247, 60.1982536) },
    ["6f9"] =  { ipl = "zydrec_kt_apt_int_room_6f9_milo",  coords = vector3(-820.515747, -786.7247, 63.90243) },
    ["7f10"] = { ipl = "zydrec_kt_apt_int_room_7f10_milo", coords = vector3(-837.0321, -786.7247, 67.609) },
    ["7f1"] =  { ipl = "zydrec_kt_apt_int_room_7f1_milo",  coords = vector3(-837.0321, -786.7247, 34.2714081) },
    ["7f2"] =  { ipl = "zydrec_kt_apt_int_room_7f2_milo",  coords = vector3(-837.0321, -786.7247, 37.9755478) },
    ["7f3"] =  { ipl = "zydrec_kt_apt_int_room_7f3_milo",  coords = vector3(-837.0321, -786.7247, 41.6797333) },
    ["7f4"] =  { ipl = "zydrec_kt_apt_int_room_7f4_milo",  coords = vector3(-837.0321, -786.7247, 45.3839149) },
    ["7f5"] =  { ipl = "zydrec_kt_apt_int_room_7f5_milo",  coords = vector3(-837.0321, -786.7247, 49.0880966) },
    ["7f6"] =  { ipl = "zydrec_kt_apt_int_room_7f6_milo",  coords = vector3(-837.0321, -786.7247, 52.7922821) },
    ["7f7"] =  { ipl = "zydrec_kt_apt_int_room_7f7_milo",  coords = vector3(-837.0321, -786.7247, 56.49646) },
    ["7f8"] =  { ipl = "zydrec_kt_apt_int_room_7f8_milo",  coords = vector3(-837.0321, -786.7247, 60.2006454) },
    ["7f9"] =  { ipl = "zydrec_kt_apt_int_room_7f9_milo",  coords = vector3(-837.0321, -786.7247, 63.9048271) },
    ["1f10"] = { ipl = "zydrec_kt_apt_int_room_1f10_milo", coords = vector3(-835.6151, -798.275269, 67.6082) },
}

local function getFloorFromKey(key)
    local f = key:match("f(%d+)$")
    return f and tonumber(f) or nil
end

local function ensureIpl(ipl)
    if not ipl or ipl == "" or IsIplActive(ipl) then return end

    RequestIpl(ipl)
    local timeout = GetGameTimer() + 8000
    while not IsIplActive(ipl) and GetGameTimer() < timeout do
        Wait(50)
    end

    if not IsIplActive(ipl) then
        dbg("IPL load timeout:", ipl)
    end
end

local function getInterior(coords)
    local timeout = GetGameTimer() + 10000
    local interior = 0

    repeat
        interior = GetInteriorAtCoords(coords.x, coords.y, coords.z)
        if interior ~= 0 and IsValidInterior(interior) then
            return interior
        end
        Wait(100)
    until GetGameTimer() > timeout

    return 0
end

local function applyModeSets(aptKey, apt)
    if not apt or not apt.interior or apt.interior == 0 then return end

    local floor = getFloorFromKey(aptKey)
    local mode

    if floor and Config.FloorModes and VALID_MODES[Config.FloorModes[floor]] then
        mode = Config.FloorModes[floor]
    else
        if floor and not WarnedFloors[floor] then
            WarnedFloors[floor] = true
            dbg(
                ("Floor %s has no valid mode set (missing or invalid)"):format(floor)
            )
        end

        if VALID_MODES[apt.mode] then
            mode = apt.mode
        else
            mode = "empty"
        end
    end

    for _, set in ipairs({ "empty", "basic", "full" }) do
        if set ~= mode and IsInteriorEntitySetActive(apt.interior, set) then
            DeactivateInteriorEntitySet(apt.interior, set)
        end
    end

    if not IsInteriorEntitySetActive(apt.interior, mode) then
        ActivateInteriorEntitySet(apt.interior, mode)
    end

    RefreshInterior(apt.interior)
end

local function applyCafeState()
    if not CAFE_INTERIOR.coords then return end

    if CAFE_INTERIOR.ipl and CAFE_INTERIOR.ipl ~= "" then
        ensureIpl(CAFE_INTERIOR.ipl)
    end

    if CAFE_INTERIOR_ID == 0 then
        CAFE_INTERIOR_ID = getInterior(CAFE_INTERIOR.coords)
    end

    local interior = CAFE_INTERIOR_ID
    if interior == 0 then
        dbg("Cafe interior not found")
        return
    end

    LoadInterior(interior)
    PinInteriorInMemory(interior)

    local timeout = GetGameTimer() + 8000
    while not IsInteriorReady(interior) and GetGameTimer() < timeout do
        Wait(50)
    end

    local open = Config.CafeOpen == true
    local activateSet = open and CAFE_OPEN_SET or CAFE_CLOSED_SET
    local deactivateSet = open and CAFE_CLOSED_SET or CAFE_OPEN_SET

    if CAFE_LAST_OPEN == open
        and IsInteriorEntitySetActive(interior, activateSet)
        and not IsInteriorEntitySetActive(interior, deactivateSet) then
        return
    end

    if IsInteriorEntitySetActive(interior, deactivateSet) then
        DeactivateInteriorEntitySet(interior, deactivateSet)
    end
    if not IsInteriorEntitySetActive(interior, activateSet) then
        ActivateInteriorEntitySet(interior, activateSet)
    end

    RefreshInterior(interior)
    CAFE_LAST_OPEN = open
end

local function initializeApartment(key, def)
    ensureIpl(def.ipl)
    Wait(250)

    local interior = getInterior(def.coords)
    if interior == 0 then
        dbg(key, "failed to resolve interior")
        return
    end

    Apts[key] = Apts[key] or {
        mode = "empty"
    }

    local apt = Apts[key]
    apt.ipl = def.ipl
    apt.interior = interior

    LoadInterior(interior)
    PinInteriorInMemory(interior)

    local timeout = GetGameTimer() + 10000
    while not IsInteriorReady(interior) and GetGameTimer() < timeout do
        Wait(50)
    end

    applyModeSets(key, apt)
    local floor = getFloorFromKey(key)
    if floor then
        if not LoggedFloors[floor] and isFloorModeValid(floor) then
            LoggedFloors[floor] = true
            dbg(("Floor %s initialized"):format(floor))
        end
    else
        dbg(key, "initialized, interior:", interior)
    end
end

local function buildFloorMaps()
    FloorInfo = {}
    FloorAptKeys = {}
    OrderedFloors = {}

    for key, def in pairs(APT_DEFS) do
        local floor = getFloorFromKey(key)
        if floor then
            FloorAptKeys[floor] = FloorAptKeys[floor] or {}
            FloorAptKeys[floor][#FloorAptKeys[floor] + 1] = key

            if not FloorInfo[floor] then
                FloorInfo[floor] = {
                    coords = def.coords,
                    z = def.coords.z,
                }
            end
        end
    end

    for floor, keys in pairs(FloorAptKeys) do
        table.sort(keys, function(a, b)
            local roomA = tonumber(a:match("^(%d+)f")) or 0
            local roomB = tonumber(b:match("^(%d+)f")) or 0
            return roomA < roomB
        end)
    end

    for floor in pairs(FloorInfo) do
        OrderedFloors[#OrderedFloors + 1] = floor
    end
    table.sort(OrderedFloors)
end

local function unloadApartment(key)
    local apt = Apts[key]
    if not apt or not apt.interior or apt.interior == 0 then return end

    for _, set in ipairs({ "empty", "basic", "full" }) do
        if IsInteriorEntitySetActive(apt.interior, set) then
            DeactivateInteriorEntitySet(apt.interior, set)
        end
    end

    RefreshInterior(apt.interior)
    UnpinInterior(apt.interior)
    if type(ReleaseInterior) == "function" then
        ReleaseInterior(apt.interior)
    end
    if type(UnloadInterior) == "function" then
        UnloadInterior(apt.interior)
    end

    if apt.ipl and IsIplActive(apt.ipl) then
        RemoveIpl(apt.ipl)
    end

    apt.interior = 0
end

local function loadFloor(floor)
    if LoadedFloors[floor] then return end
    LoadedFloors[floor] = true

    local keys = FloorAptKeys[floor]
    if not keys then return end

    for i = 1, #keys do
        local key = keys[i]
        local def = APT_DEFS[key]
        initializeApartment(key, def)
        Wait(35)
    end

    dbg(("Floor %s loaded"):format(floor))
end

local function unloadFloor(floor)
    if not LoadedFloors[floor] then return end
    LoadedFloors[floor] = nil

    local keys = FloorAptKeys[floor]
    if not keys then return end

    for i = 1, #keys do
        unloadApartment(keys[i])
    end

    dbg(("Floor %s unloaded"):format(floor))
end

exports("SetApartmentMode", function(key, mode)
    if not VALID_MODES[mode] then return false end
    local def = APT_DEFS[key]
    if not def then return false end

    if not Apts[key] or not Apts[key].interior then
        initializeApartment(key, def)
    end

    if not Apts[key] then return false end

    Apts[key].mode = mode
    applyModeSets(key, Apts[key])
    return true
end)

exports("SetFloorMode", function(floor, mode)
    floor = tonumber(floor)
    if not floor or not VALID_MODES[mode] then return false end

    Config.FloorModes = Config.FloorModes or {}
    Config.FloorModes[floor] = mode

    for key, def in pairs(APT_DEFS) do
        if getFloorFromKey(key) == floor then
            if not Apts[key] or not Apts[key].interior then
                initializeApartment(key, def)
            end
            applyModeSets(key, Apts[key])
        end
    end
    return true
end)

exports("ApplyApartment", function(key)
    local def = APT_DEFS[key]
    if not def then return false end

    if not Apts[key] or not Apts[key].interior then
        initializeApartment(key, def)
    else
        applyModeSets(key, Apts[key])
    end
    return true
end)

exports("ApplyFloor", function(floor)
    floor = tonumber(floor)
    if not floor then return false end

    for key, def in pairs(APT_DEFS) do
        if getFloorFromKey(key) == floor then
            if not Apts[key] or not Apts[key].interior then
                initializeApartment(key, def)
            else
                applyModeSets(key, Apts[key])
            end
        end
    end
    return true
end)

CreateThread(function()
    buildFloorMaps()
    for i = 1, #OrderedFloors do
        local floor = OrderedFloors[i]
        local keys = FloorAptKeys[floor]
        if keys then
            for j = 1, #keys do
                local key = keys[j]
                local def = APT_DEFS[key]
                initializeApartment(key, def)
                Wait(60)
            end
            LoadedFloors[floor] = true
        end
    end
    dbg("All apartments initialized")
    while true do
        local ped = PlayerPedId()
        local pedCoords = GetEntityCoords(ped)
        local camCoords = nil
        if type(GetFinalRenderedCamCoord) == "function" then
            camCoords = GetFinalRenderedCamCoord()
        end
        if (not camCoords or (camCoords.x == 0.0 and camCoords.y == 0.0 and camCoords.z == 0.0))
            and type(GetGameplayCamCoord) == "function" then
            camCoords = GetGameplayCamCoord()
        end

        local loadRadius2 = LOAD_RADIUS * LOAD_RADIUS
        local nearestFloor = nil
        local nearestDz = nil
        local inRange = false

        local function findNearestFloor(testCoords)
            local foundFloor = nil
            local foundDz = nil
            local foundInRange = false

            for i = 1, #OrderedFloors do
                local floor = OrderedFloors[i]
                local info = FloorInfo[floor]
                if info then
                    local dx = testCoords.x - info.coords.x
                    local dy = testCoords.y - info.coords.y
                    local dist2 = (dx * dx + dy * dy)
                    if dist2 <= loadRadius2 then
                        foundInRange = true
                        local dz = math.abs(testCoords.z - info.z)
                        if dz <= HEIGHT_WINDOW and (not foundDz or dz < foundDz) then
                            foundDz = dz
                            foundFloor = floor
                        end
                    end
                end
            end

            return foundInRange, foundFloor, foundDz
        end

        local inSpectate = type(NetworkIsInSpectatorMode) == "function" and NetworkIsInSpectatorMode()
        if not inSpectate then
            inRange, nearestFloor, nearestDz = findNearestFloor(pedCoords)
        end

        if camCoords and camCoords.x and camCoords.y and camCoords.z then
            local camInRange, camFloor, camDz = findNearestFloor(camCoords)
            if camInRange and camFloor and (not nearestDz or (camDz and camDz < nearestDz)) then
                inRange = camInRange
                nearestFloor = camFloor
                nearestDz = camDz
            end
        end

        if not inRange or not nearestFloor then
            for floor in pairs(LoadedFloors) do
                unloadFloor(floor)
            end
        else
            for floor in pairs(LoadedFloors) do
                if floor ~= nearestFloor then
                    unloadFloor(floor)
                end
            end
            loadFloor(nearestFloor)
        end

        Wait(CHECK_INTERVAL)
    end
end)

CreateThread(function()
    Wait(2000)
    applyCafeState()
    while true do
        Wait(15000)
        applyCafeState()
    end
end)

CreateThread(function()
    Wait(15000)
    while true do
        for floor in pairs(LoadedFloors) do
            local keys = FloorAptKeys[floor]
            if keys then
                for i = 1, #keys do
                    local key = keys[i]
                    local def = APT_DEFS[key]
                    local interior = GetInteriorAtCoords(def.coords.x, def.coords.y, def.coords.z)
                    if interior == 0 or not IsValidInterior(interior) then
                        dbg(key, "Reinitializing missing interior")
                        initializeApartment(key, def)
                    end
                end
            end
        end
        Wait(15000)
    end
end)
