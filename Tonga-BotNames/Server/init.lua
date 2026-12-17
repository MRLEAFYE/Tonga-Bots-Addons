-- Tonga-BotNames: standalone bot-name tier plugin (requires Tonga-Bots 0.1.1-hooks+ / the Server/Addons.lua hook layer).
-- The base mod consumes names over TONGA's cross-plugin Events bus: this plugin broadcasts
-- "TongaBotsAddon:BotNamesBatch" { names = { name | false, ... }, at = t } on load and every few seconds; the base
-- queues the batch and pops one entry per new bot (false = keep the base's original WW2 name for that bot).
-- No Tonga-Bots file is edited by this plugin.
-- Chat: !botnames | !botnames set <english|clean|nsfw> <weight>

local Config = require('../Shared/Config')

local TAG = "[BotNames] "
local function log(msg)
    print("info", TAG .. tostring(msg))
end
local function warn(msg)
    print("warning", TAG .. tostring(msg))
end

-- One name per line; skips blanks, header lines, "12. name" numbering, and duplicates.
local function parseList(text)
    local list, seen = {}, {}
    if type(text) ~= "string" then
        return list
    end
    for line in text:gmatch("[^\r\n]+") do
        local s = line:match("^%s*(.-)%s*$")
        local numbered = s:match("^%d+%.%s*(.+)$")
        if numbered then
            s = numbered:match("^%s*(.-)%s*$")
        end
        if s ~= "" and not s:match("^=+$") and not s:match("^游戏 Bot") and not s:match("^整理")
            and not s:match("^说明") and not seen[s] then
            seen[s] = true
            list[#list + 1] = s
        end
    end
    return list
end

local function loadList(filename)
    local ok, text = pcall(function()
        return File:Read(filename)
    end)
    if not ok then
        return {}, tostring(text)
    end
    return parseList(text), nil
end

local CLEAN, cleanErr = loadList("bot_names_clean.txt")
local NSFW, nsfwErr = loadList("bot_names_nsfw.txt")

local COUNTS = { english = 0, clean = 0, nsfw = 0 }

local function weight(key)
    local value = tonumber(Config[key])
    return value and value > 0 and value or 0
end

local function pickTier()
    local english = weight("BotNameWeightEnglish")
    local clean = weight("BotNameWeightClean")
    local nsfw = weight("BotNameWeightNsfw")
    if english + clean + nsfw <= 0 then
        return "english"
    end
    local r = math.random() * (english + clean + nsfw)
    if r < english then
        return "english"
    elseif r < english + clean then
        return "clean"
    end
    return "nsfw"
end

local function pickFrom(list, cap)
    local eligible = {}
    for _, name in ipairs(list) do
        if #name <= cap then
            eligible[#eligible + 1] = name
        end
    end
    if #eligible == 0 then
        return nil
    end
    return eligible[math.random(#eligible)]
end

local BATCH_SIZE = 256 -- names per broadcast (base buffer caps at 512, accepts when < 64 pending)
local REFILL_SECONDS = 5.0
local refillTimer = 0.0
local now = 0.0
local batchesSent = 0

local function buildBatch()
    local cap = tonumber(Config.BotNameMaxBytes) or 0
    if cap <= 0 then
        cap = math.huge
    end
    local names, usable = {}, 0
    for _ = 1, BATCH_SIZE do
        local tier = pickTier()
        local name = nil
        if tier == "clean" or tier == "nsfw" then
            local list = tier == "clean" and CLEAN or NSFW
            local other = tier == "clean" and NSFW or CLEAN
            name = pickFrom(list, cap) or pickFrom(other, cap)
        end
        if name then
            COUNTS[tier] = (COUNTS[tier] or 0) + 1
            usable += 1
            names[#names + 1] = name
        else
            COUNTS.english += 1
            names[#names + 1] = false -- english tier / no usable list name: base generator supplies it
        end
    end
    return names, usable
end

local function broadcast()
    local names, usable = buildBatch()
    if usable == 0 then
        return -- only english slots: nothing for the base to take from us
    end
    batchesSent += 1
    local ok, err = pcall(function()
        Events:Dispatch("TongaBotsAddon:BotNamesBatch", { names = names, at = now })
    end)
    if not ok then
        warn("Events:Dispatch failed: " .. tostring(err))
    end
end

Events:Subscribe("Level:Loaded", function()
    refillTimer = 0.0
end)

Events:Subscribe("UpdateManager:Update", function(deltaTime, pass)
    if pass ~= UpdatePass.UpdatePass_PreSim then
        return
    end
    now += deltaTime
    refillTimer -= deltaTime
    if refillTimer <= 0 then
        refillTimer = REFILL_SECONDS
        broadcast()
    end
end)

local WEIGHT_OF = { english = "BotNameWeightEnglish", clean = "BotNameWeightClean", nsfw = "BotNameWeightNsfw" }

local function reply(player, message)
    pcall(function()
        player:SendMessage("[BotNames] " .. tostring(message))
    end)
end

local function statusText()
    local cap = tonumber(Config.BotNameMaxBytes) or 0
    return string.format("weights english=%g clean=%g nsfw=%g | names clean=%d nsfw=%d | maxBytes=%s | queued e/c/n=%d/%d/%d | batches=%d",
        weight("BotNameWeightEnglish"), weight("BotNameWeightClean"), weight("BotNameWeightNsfw"),
        #CLEAN, #NSFW, cap > 0 and tostring(cap) or "off", COUNTS.english, COUNTS.clean, COUNTS.nsfw, batchesSent)
end

Events:Subscribe("Player:Chat", function(player, channel, text)
    local rest = tostring(text or ""):match("^%s*!botnames%s*(.*)$")
    if not rest then
        return nil
    end
    local word, args = rest:match("^(%S*)%s*(.-)$")
    word = (word or ""):lower()
    if word == "" or word == "show" or word == "status" then
        reply(player, statusText())
        return nil
    end
    if word == "set" then
        local tier, value = args:match("^(%S+)%s+(%S+)$")
        local key = tier and WEIGHT_OF[tier:lower()] or nil
        local number = tonumber(value or "")
        if not key or not number or number < 0 then
            reply(player, "usage: !botnames set <english|clean|nsfw> <weight >= 0>")
            return nil
        end
        Config[key] = number
        refillTimer = 0.0 -- broadcast a fresh batch with the new weights on the next tick
        log(string.format("%s set %s = %g by %s", tostring(player.name), key, number, tostring(player.name)))
        reply(player, statusText())
        return nil
    end
    reply(player, "usage: !botnames [show] | !botnames set <english|clean|nsfw> <weight>")
    return nil
end)

log(string.format("loaded: clean=%d names%s, nsfw=%d names%s | weights english=%g clean=%g nsfw=%g | maxBytes=%s",
    #CLEAN, cleanErr and (" (" .. cleanErr .. ")") or "", #NSFW, nsfwErr and (" (" .. nsfwErr .. ")") or "",
    weight("BotNameWeightEnglish"), weight("BotNameWeightClean"), weight("BotNameWeightNsfw"),
    (tonumber(Config.BotNameMaxBytes) or 0) > 0 and tostring(Config.BotNameMaxBytes) or "off"))
if #CLEAN == 0 and #NSFW == 0 then
    warn("both name lists are empty - every bot keeps the base mod's WW2 name")
end
if cleanErr then warn("bot_names_clean.txt: " .. tostring(cleanErr)) end
if nsfwErr then warn("bot_names_nsfw.txt: " .. tostring(nsfwErr)) end
