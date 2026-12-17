-- Optional add-on bridge: features split out of the base mod answer over TONGA's cross-plugin Events bus.
--   Tonga-BotNames   broadcasts "TongaBotsAddon:BotNamesBatch" { names = { name | false, ... }, at = t }
--                    (false = use the base WW2 generator for that bot; the base queues the batch and pops one per bot)
--   Tonga-TankGuards broadcasts "TongaBotsAddon:TankGuards:State" and listens to "TongaBotsAddon:VehicleBailed"
-- With no add-on loaded everything falls back to the base behaviour (WW2 names, no wreck / seat / reserve guards).
-- The base only ever passes/receives plain tables of strings/numbers/booleans - never functions - across the bus.

local Log = require('Log')

local Addons = {}

local tank = {
    wrecked = {},         -- vehicle id -> true
    driverLocked = {},    -- vehicle id -> true
    specialPatterns = {}, -- player-only special/summon tank type patterns
    reserveVehicles = 0,  -- free vehicles kept for humans (0 = off)
    reserveArmour = false,
    at = -1e9,
}
local nameQueue, nameHead = {}, 1
local dispatchOk, guardLogged, namesLogged = true, false, false

local function dispatch(eventName, payload)
    if not dispatchOk then
        return false
    end
    local ok, err = pcall(function()
        Events:Dispatch(eventName, payload)
    end)
    if not ok then
        dispatchOk = false
        Log.Warn(string.format("[ADDONS] Events:Dispatch unavailable (%s) - optional add-ons disabled", tostring(err)))
        return false
    end
    return true
end

function Addons.BridgeReady()
    return dispatchOk
end

-- The next name from the Tonga-BotNames add-on, or nil to use the base WW2 generator's `english` name.
function Addons.NextBotName()
    if nameHead > #nameQueue then
        if #nameQueue > 0 then
            nameQueue, nameHead = {}, 1
        end
        return nil
    end
    local v = nameQueue[nameHead]
    nameQueue[nameHead] = nil
    nameHead += 1
    if type(v) == "string" and v ~= "" then
        return v
    end
    return nil -- false = english tier slot: the base generator supplies the name
end

-- A crew bailed out of a stuck vehicle (Tonga-TankGuards counts these into wrecks).
function Addons.VehicleBailed(id, typeName, position)
    dispatch("TongaBotsAddon:VehicleBailed", {
        id = id,
        type = typeName,
        x = position and position.x or 0,
        y = position and position.y or 0,
        z = position and position.z or 0,
    })
end

function Addons.IsDriverLocked(id)
    return id ~= nil and tank.driverLocked[id] == true
end

function Addons.IsWreck(id)
    return id ~= nil and tank.wrecked[id] == true
end

function Addons.ArmourReserved()
    return tank.reserveArmour == true
end

function Addons.ReserveVehicles()
    local n = tonumber(tank.reserveVehicles)
    return n and n > 0 and n or 0
end

function Addons.IsSpecialTank(typeName)
    local lower = (typeName or ""):lower()
    if lower == "" then
        return false
    end
    for _, pat in ipairs(tank.specialPatterns or {}) do
        if type(pat) == "string" and pat ~= "" and lower:find(pat:lower(), 1, true) then
            return true
        end
    end
    return false
end

local function countKeys(t)
    local n = 0
    for _ in pairs(t) do
        n += 1
    end
    return n
end

Events:Subscribe("TongaBotsAddon:BotNamesBatch", function(batch)
    if type(batch) ~= "table" or type(batch.names) ~= "table" then
        return
    end
    local pending = #nameQueue - nameHead + 1
    if pending >= 64 then
        return -- buffer is already stocked; skip this batch
    end
    for _, v in ipairs(batch.names) do
        if type(v) == "string" then
            nameQueue[#nameQueue + 1] = v
        elseif v == false then
            nameQueue[#nameQueue + 1] = false
        end
    end
    if not namesLogged then
        namesLogged = true
        Log.Notice(string.format("[ADDONS] Tonga-BotNames connected: queued %d name slot(s)", #nameQueue))
    end
end)

Events:Subscribe("TongaBotsAddon:TankGuards:State", function(state)
    if type(state) ~= "table" then
        return
    end
    tank = {
        wrecked = type(state.wrecked) == "table" and state.wrecked or {},
        driverLocked = type(state.driverLocked) == "table" and state.driverLocked or {},
        specialPatterns = type(state.specialPatterns) == "table" and state.specialPatterns or {},
        reserveVehicles = tonumber(state.reserveVehicles) or 0,
        reserveArmour = state.reserveArmour == true,
        at = tonumber(state.at) or 0,
    }
    if not guardLogged then
        guardLogged = true
        Log.Notice(string.format("[ADDONS] Tonga-TankGuards connected: %d wreck(s), %d driver lock(s), %d special pattern(s), reserve=%d, reserved=%s",
            countKeys(tank.wrecked), countKeys(tank.driverLocked), #tank.specialPatterns, tank.reserveVehicles,
            tostring(tank.reserveArmour)))
    end
end)

return Addons
