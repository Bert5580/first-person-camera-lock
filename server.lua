local tableName = (Config and Config.TableName) or 'fp_toggles'

-- Create table if it doesn't exist
CreateThread(function()
    if not (Config and Config.EnableLogging) then return end
    local ddl = ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            id          INT AUTO_INCREMENT PRIMARY KEY,
            identifier  VARCHAR(64) NOT NULL,
            action      ENUM('enable','disable') NOT NULL,
            ts          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]):format(tableName)
    MySQL.Async.execute(ddl, {}, function(_) end)
end)

-- Best-effort identifier resolution (ESX license/identifier → fallback)
local function resolveIdentifier(source)
    -- ESX
    local ok, esx = pcall(function() return exports['es_extended']:getSharedObject() end)
    if ok and esx and esx.GetPlayerFromId then
        local xPlayer = esx.GetPlayerFromId(source)
        if xPlayer and xPlayer.identifier then
            return xPlayer.identifier
        end
        if xPlayer and xPlayer.getIdentifier then
            local id = xPlayer:getIdentifier()
            if id then return id end
        end
    end

    -- Generic license from player identifiers
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if type(id) == 'string' and id:find('license:') == 1 then
            return id
        end
    end

    -- Fallback to first identifier or a labeled source
    local first = GetPlayerIdentifier(source, 0)
    return first or ('src:' .. tostring(source))
end

RegisterNetEvent('fplock:server:logToggle', function(state)
    if not (Config and Config.EnableLogging) then return end
    local src = source
    local identifier = resolveIdentifier(src)
    local action = state and 'enable' or 'disable'

    MySQL.Async.execute(
        ('INSERT INTO `%s` (identifier, action) VALUES (?, ?)'):format(tableName),
        { identifier, action },
        function(_) end
    )
end)
