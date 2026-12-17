-- Tonga-TankGuards settings (require Tonga-Bots with the Server/Addons.lua hook layer):
--   * three bails within WreckWindowSeconds mark a stuck vehicle a wreck: bots pass it by for the rest of the
--     level (or until it moves > 5 m)
--   * DriverLockSeconds after a human leaves the driver seat, bots wait for the seat instead of driving off
--   * SpecialTankPatterns: player-only summon/special tanks - bots never deploy into or walk-claim them
--   * ReserveVehicles: with humans on the server, keep this many usable free armour vehicles (0 = off)
-- Chat: !tankguards | !tankguards reset

local Config = {
    -- Wrecks
    WreckBails = 3,           -- bails counted while stuck that confirm a wreck
    WreckWindowSeconds = 600, -- s the bails must all fall within to count together

    -- Human driver-seat protection
    DriverLockSeconds = 60,   -- s after the human leaves seat 0 that bots leave the wheel alone

    -- Player-only special / summon tanks (plain substring match on the controllable type name, any case).
    SpecialTankPatterns = { "StugIV", "ChurchillGC", "ChurchillGunCarrier", "Archer", "Sturmtiger", "GrilleH",
        "Hummel", "Bishop", "ChurchillCrocodile", "Sherman_Calliope" },

    -- Free vehicles kept for humans
    ReserveVehicles = 1,      -- usable free armour vehicles left open (0 = off)
    ReserveMinHumans = 2,     -- only with at least this many humans on the server (1 human: vanilla AI flow)

    -- Vehicle poll / state publish interval in seconds (0.25 = 4 Hz).
    PollSeconds = 0.25,
}

return Config
