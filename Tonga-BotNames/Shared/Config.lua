-- Tonga-BotNames settings: each newly created bot picks a name tier by weight (0 disables a tier; all 0 =
-- the base mod's original WW2 generator). Clean / NSFW names come from this plugin's data folder, one name per
-- line (edit data\bot_names_clean.txt / data\bot_names_nsfw.txt freely; reload the server/level after edits).
-- Defaults: ONLY the Clean tier is enabled (BotNameWeightClean = 1); English and NSFW are OFF (0).
-- Chat: !botnames | !botnames set <english|clean|nsfw> <weight>

local Config = {
    BotNameWeightEnglish = 0, -- 0 = off (default): English names come from Tonga-Bots's built-in WW2 generator
    BotNameWeightClean = 1,   -- names from data\bot_names_clean.txt (the only tier enabled by default)
    -- ⚠️ NSFW WARNING: setting this to >0 will put "adult" jokes in everyone's chat and your server WILL get
    -- reported. Keep it at 0 unless you enjoy explaining things to the server admins. You have been warned. ;)
    -- ⚠️ 警告：调成 >0 会把「成人向」整活名字刷进全服聊天，管理员的举报邮件马上到。默认值 0 是保命线。
    BotNameWeightNsfw = 0,    -- 0 = off (default): names from data\bot_names_nsfw.txt
    -- Longest single name in bytes; 0 = no limit. Note Tonga-Bots adds its Config.NamePrefix ("[BOT] ", 6 bytes):
    -- keep name bytes <= 30 when the prefix is "[BOT] " (CreatePlayer accepts 36 bytes total).
    BotNameMaxBytes = 0,
}

return Config
