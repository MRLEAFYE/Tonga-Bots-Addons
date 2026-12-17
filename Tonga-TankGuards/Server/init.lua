-- Tonga-TankGuards: standalone vehicle-guard plugin for Tonga-Bots 0.1.1-hooks+ (optional).
-- It watches the server's ground vehicles itself and talks to the base mod only over TONGA's cross-plugin Events bus:
--   broadcasts "TongaBotsAddon:TankGuards:State" { wrecked, driverLocked, specialPatterns, reserveVehicles,
--     reserveArmour, at } every PollSeconds (the base caches this snapshot for its claim / deploy checks)
--   listens to "TongaBotsAddon:VehicleBailed" { id, type, x, y, z } (the base reports every bail out of a stuck vehicle)
-- No Tonga-Bots file is edited by this plugin.
-- Chat: !tankguards | !tankguards reset

local Config = require('../Shared/Config')

local TAG = "[TankGuards] "
local function log(msg)
    print("info", TAG .. tostring(msg))
end
local function warn(msg)
    print("warning", TAG .. tostring(msg))
end

local now = 0.0
local pollTimer = 0.0
local lastSummaryAt = 0.0
local lastWarnAt = -1e9
local seatHuman = {} -- vehicle id -> true while a human sits in seat 0
local locks = {}     -- vehicle id -> until time (human left the driver seat)
local bails = {}     -- vehicle id -> { count, firstAt }
local wrecked = {}   -- vehicle id -> { x, z }
local known = {}     -- vehicle id -> { x, y, z, armour, crewTeam } from the latest poll
local counts = { bails = 0, wrecks = 0, cleared = 0, locks = 0 }

local function flat(ax, az, bx, bz)
    local dx, dz = ax - bx, az - bz
    return math.sqrt(dx * dx + dz * dz)
end

local function isArmourType(typeName)
    local lower = (typeName or ""):lower()
    return lower:find("/veh_tank_", 1, true) ~= nil or lower:find("/veh_armoredcar_", 1, true) ~= nil
end

local function countKeys(t)
    local n = 0
    for _ in pairs(t) do
        n += 1
    end
    return n
end

local function activeLockCount()
    local n = 0
    for id, untilT in pairs(locks) do
        if untilT > now and known[id] then
            n += 1
        end
    end
    return n
end

local function humansCount()
    local n = 0
    for _, p in ipairs(PlayerManager:GetPlayers()) do
        if p.onlineId ~= 0 then
            n += 1
        end
    end
    return n
end

local function freeArmourCount()
    local n = 0
    for id, v in pairs(known) do
        if v.armour and v.crewTeam == 0 and not wrecked[id] then
            n += 1
        end
    end
    return n
end

local function resetLevel()
    now, pollTimer, lastSummaryAt, lastWarnAt = 0.0, 0.0, 0.0, -1e9
    seatHuman, locks, bails, wrecked, known = {}, {}, {}, {}, {}
end

Events:Subscribe("Level:Loaded", function()
    resetLevel()
end)

-- One poll: refresh the vehicle snapshot, run the driver-seat lock state machine and clear wrecks that moved.
local function poll()
    local fresh = {}
    local ok, err = pcall(function()
        local iterator = EntityManager:GetIterator("ServerVehicleEntity")
        local entity = iterator:Next()
        while entity do
            local vehicle = VehicleEntity(entity)
            if vehicle.isValid then
                local transform = vehicle.transform
                if transform and transform.trans then
                    local id = vehicle.uniqueId
                    local pos = transform.trans
                    local crewTeam, humanDriver = 0, false
                    for seat = 0, (vehicle.entryCount or 0) - 1 do
                        local p = vehicle:GetPlayerInEntry(seat)
                        if p then
                            if crewTeam == 0 then
                                crewTeam = p.teamId
                            end
                            if seat == 0 and p.onlineId ~= 0 then
                                humanDriver = true
                            end
                        end
                    end
                    fresh[id] = {
                        x = pos.x, y = pos.y, z = pos.z,
                        armour = isArmourType(vehicle.controllableType),
                        crewTeam = crewTeam,
                    }
                    if humanDriver then
                        seatHuman[id] = true
                        locks[id] = nil
                    elseif seatHuman[id] then
                        seatHuman[id] = nil
                        local lockSeconds = tonumber(Config.DriverLockSeconds) or 60
                        locks[id] = now + lockSeconds
                        counts.locks += 1
                        log(string.format("[TG-LOCK] human left the driver seat of id=%s - bots wait %.0f s",
                            tostring(id), lockSeconds))
                    end
                end
            end
            entity = iterator:Next()
        end
    end)
    if not ok then
        if now - lastWarnAt > 30.0 then
            lastWarnAt = now
            warn("vehicle poll error: " .. tostring(err))
        end
        return
    end
    -- Vehicles that left the world lose their seat history and lock.
    for id in pairs(seatHuman) do
        if not fresh[id] then
            seatHuman[id] = nil
            locks[id] = nil
        end
    end
    for id in pairs(locks) do
        if not fresh[id] then
            locks[id] = nil
        end
    end
    -- A confirmed wreck clears when the hull moved > 5 m from the marked spot (and its bail count resets).
    for id, w in pairs(wrecked) do
        local v = fresh[id]
        if v then
            local moved = flat(v.x, v.z, w.x, w.z)
            if moved > 5.0 then
                wrecked[id] = nil
                bails[id] = nil
                counts.cleared += 1
                log(string.format("[TG-WRECK] cleared: id=%s moved %.1f m from its wreck mark",
                    tostring(id), moved))
            end
        end
    end
    known = fresh
end

-- Broadcast the snapshot the base mod reads (plain tables of strings / numbers / booleans only).
local function publish()
    local state = {
        wrecked = {},
        driverLocked = {},
        specialPatterns = {},
        reserveVehicles = 0,
        reserveArmour = false,
        at = now,
    }
    for id in pairs(wrecked) do
        state.wrecked[id] = true
    end
    for id, untilT in pairs(locks) do
        if untilT > now and known[id] then
            state.driverLocked[id] = true
        end
    end
    for _, pat in ipairs(Config.SpecialTankPatterns or {}) do
        if type(pat) == "string" and pat ~= "" then
            state.specialPatterns[#state.specialPatterns + 1] = pat
        end
    end
    local reserve = math.floor(tonumber(Config.ReserveVehicles) or 0)
    if reserve < 0 then
        reserve = 0
    end
    state.reserveVehicles = reserve
    local minHumans = tonumber(Config.ReserveMinHumans) or 2
    state.reserveArmour = humansCount() >= minHumans and reserve > 0 and freeArmourCount() <= reserve
    local ok, err = pcall(function()
        Events:Dispatch("TongaBotsAddon:TankGuards:State", state)
    end)
    if not ok then
        if now - lastWarnAt > 30.0 then
            lastWarnAt = now
            warn("Events:Dispatch failed: " .. tostring(err))
        end
    end
end

-- A bot bailed out of a stuck vehicle: count it, and the third within the window marks the hull a wreck.
Events:Subscribe("TongaBotsAddon:VehicleBailed", function(info)
    if type(info) ~= "table" or info.id == nil then
        return
    end
    local id = info.id
    local window = tonumber(Config.WreckWindowSeconds) or 600
    local needed = tonumber(Config.WreckBails) or 3
    local w = bails[id]
    if not w or now - w.firstAt > window then
        w = { count = 0, firstAt = now }
    end
    w.count += 1
    bails[id] = w
    counts.bails += 1
    if w.count >= needed and not wrecked[id] then
        local x, z = tonumber(info.x) or 0, tonumber(info.z) or 0
        wrecked[id] = { x = x, z = z }
        counts.wrecks += 1
        log(string.format("[TG-WRECK] id=%s (%s) marked a wreck after %d bails in %.0f s at [%.0f, %.0f] - bots pass it by",
            tostring(id), tostring(info.type or "?"), w.count, now - w.firstAt, x, z))
    end
end)

Events:Subscribe("UpdateManager:Update", function(deltaTime, pass)
    if pass ~= UpdatePass.UpdatePass_PreSim then
        return
    end
    now += deltaTime
    pollTimer -= deltaTime
    if pollTimer <= 0 then
        pollTimer = tonumber(Config.PollSeconds) or 0.25
        poll()
        publish()
    end
    if now - lastSummaryAt >= 60.0 then
        lastSummaryAt = now
        log(string.format("[TG-STATS] wrecks=%d cleared=%d locks=%d (set %d) bails=%d reserve=%d reserveArmour=%s freeArmour=%d humans=%d",
            countKeys(wrecked), counts.cleared, activeLockCount(), counts.locks, counts.bails,
            math.floor(tonumber(Config.ReserveVehicles) or 0),
            tostring(humansCount() >= (tonumber(Config.ReserveMinHumans) or 2)
                and (tonumber(Config.ReserveVehicles) or 0) > 0 and freeArmourCount() <= (tonumber(Config.ReserveVehicles) or 0)),
            freeArmourCount(), humansCount()))
    end
end)

local function reply(player, message)
    pcall(function()
        player:SendMessage("[TankGuards] " .. tostring(message))
    end)
end

Events:Subscribe("Player:Chat", function(player, channel, text)
    local rest = tostring(text or ""):match("^%s*!tankguards%s*(.*)$")
    if not rest then
        return nil
    end
    local word = (rest:match("^(%S*)") or ""):lower()
    if word == "reset" then
        bails, wrecked = {}, {}
        reply(player, string.format("wreck marks cleared (%d active)", countKeys(wrecked)))
        return nil
    end
    if word ~= "" and word ~= "show" and word ~= "status" then
        reply(player, "usage: !tankguards [show] | !tankguards reset")
        return nil
    end
    reply(player, string.format("wrecks=%d locks=%d bails=%d | reserve=%s minHumans=%s | freeArmour=%d humans=%d | special=%d patterns",
        countKeys(wrecked), activeLockCount(), counts.bails, tostring(Config.ReserveVehicles),
        tostring(Config.ReserveMinHumans), freeArmourCount(), humansCount(), #(Config.SpecialTankPatterns or {})))
    return nil
end)

log(string.format("loaded: wreck after %d bail(s)/%.0f s, driver lock %.0f s, reserve=%d (humans>=%s), %d special pattern(s), poll %.2f s",
    tonumber(Config.WreckBails) or 3, tonumber(Config.WreckWindowSeconds) or 600,
    tonumber(Config.DriverLockSeconds) or 60, math.floor(tonumber(Config.ReserveVehicles) or 0),
    tostring(Config.ReserveMinHumans), #(Config.SpecialTankPatterns or {}), tonumber(Config.PollSeconds) or 0.25))
