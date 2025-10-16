Config = {}

-- Optional DB logging (mysql-async)
Config.EnableLogging = true
Config.TableName     = 'fp_toggles'

Config.Locale = {
    enabled  = 'First-person lock: ~g~ENABLED~s~ (camera free, controls frozen).',
    disabled = 'First-person lock: ~r~DISABLED~s~ (controls restored).',
    already_on  = 'First-person lock is already ON.',
    already_off = 'First-person lock is already OFF.'
}

-- Freeze non-camera controls while FP lock is active (look axes still allowed)
Config.FreezeNonCameraControls = true

-- Controls to freeze every frame while FP is enabled (when FreezeNonCameraControls=true).
-- Reference: https://docs.fivem.net/docs/game-references/controls/
-- Includes Next Camera (0) and Cinematic Cam (95) to prevent escaping FP.
Config.FrozenControls = {
    -- On-foot movement/action
    30,31,       -- move LR/UD
    21,22,23,    -- sprint, jump, enter vehicle
    24,25,26,    -- attack, aim, look behind
    37,44,45,47, -- select, cover, reload, detonate
    55,140,141,142,143, -- melee variations

    -- General / misc
    0,           -- INPUT_NEXT_CAMERA
    95,          -- INPUT_VEH_CIN_CAM (cinematic cam)
    199,200,     -- pause / alt pause
    27,          -- phone (optional UI lock; remove if undesired)

    -- Vehicle controls
    71,72,       -- accelerate, brake
    63,64,       -- veh move LR
    75,          -- exit vehicle
    69,70,       -- veh attack/aim
    76,91,92,    -- handbrake/veh aim left/right
}

-- Camera look axes explicitly ALLOWED while FP is on:
Config.CameraLookAxes = {
    1,  -- INPUT_LOOK_LR
    2,  -- INPUT_LOOK_UD
}
