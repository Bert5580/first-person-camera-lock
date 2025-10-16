local fpEnabled = false
local viewModeFirstPerson = 4 -- Works for ped & vehicle cameras

-- ========= Utilities =========

local function notify(msg)
    local ok, esx = pcall(function() return exports['es_extended']:getSharedObject() end)
    if ok and esx and esx.ShowNotification then
        esx.ShowNotification(msg)
        return
    end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

local function forceFirstPersonCamera()
    if GetFollowPedCamViewMode() ~= viewModeFirstPerson then
        SetFollowPedCamViewMode(viewModeFirstPerson)
    end
    if GetFollowVehicleCamViewMode() ~= viewModeFirstPerson then
        SetFollowVehicleCamViewMode(viewModeFirstPerson)
    end
end

local function disableEscapesAndFreeze()
    -- Always block cinematic/next-cam escape, regardless of policy
    DisableControlAction(0, 0,   true) -- INPUT_NEXT_CAMERA
    DisableControlAction(0, 95,  true) -- INPUT_VEH_CIN_CAM

    if IsCinematicCamRendering() then
        -- Best-effort stop cinematic mode if it somehow engaged
        -- (Two natives are common; either may exist depending on gamebuild)
        if SetCinematicModeActive then SetCinematicModeActive(false) end
        if InvalidateIdleCam then InvalidateIdleCam() end
    end

    if Config.FreezeNonCameraControls then
        if Config.FrozenControls then
            for _, control in ipairs(Config.FrozenControls) do
                DisableControlAction(0, control, true)
            end
        end
    end

    -- Always allow look axes so player can look around
    if Config.CameraLookAxes then
        for _, axis in ipairs(Config.CameraLookAxes) do
            EnableControlAction(0, axis, true)
        end
    end
end

-- ========= Enforcement Loop =========

local function startEnforcementThread()
    CreateThread(function()
        while fpEnabled do
            forceFirstPersonCamera()
            disableEscapesAndFreeze()
            Wait(0)
        end
    end)
end

-- ========= State Control =========

local function setFpEnabled(state, silent)
    state = not not state
    if state == fpEnabled then
        if not silent then
            if state then notify(Config.Locale.already_on) else notify(Config.Locale.already_off) end
        end
        return
    end

    fpEnabled = state
    if fpEnabled then
        forceFirstPersonCamera()
        startEnforcementThread()
        if not silent then notify(Config.Locale.enabled) end
    else
        -- When loop stops, controls are no longer disabled each tick;
        -- explicitly re-enable the commonly affected ones as a safety net:
        if Config.FrozenControls then
            for _, control in ipairs(Config.FrozenControls) do
                EnableControlAction(0, control, true)
            end
        end
        -- No direct native to "restore third-person"; the player can cycle if desired.
        if not silent then notify(Config.Locale.disabled) end
    end

    -- Server log (optional)
    if Config.EnableLogging then
        TriggerServerEvent('fplock:server:logToggle', fpEnabled)
    end
end

-- ========= Commands =========
-- /fp           -> toggle
-- /fp on        -> enable
-- /fp off       -> disable
RegisterCommand('fp', function(_, args)
    local sub = (args and args[1] or ''):lower()
    if sub == 'on' then
        setFpEnabled(true)
    elseif sub == 'off' then
        setFpEnabled(false)
    else
        setFpEnabled(not fpEnabled)
    end
end, false)

-- ========= Export for other resources =========
local function IsFirstPersonLocked()
    return fpEnabled
end
exports('IsFirstPersonLocked', IsFirstPersonLocked)

-- ========= Cleanup =========
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if fpEnabled then
        -- Gracefully unlock on stop to avoid lingering restrictions
        setFpEnabled(false, true) -- silent
    end
end)
