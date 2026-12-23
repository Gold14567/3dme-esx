local function frameworkName()
    if Config.Framework ~= 'auto' then return Config.Framework end
    if GetResourceState('es_extended') == 'started' then return 'esx' end
    if GetResourceState('qb-core') == 'started' then return 'qb' end
    return 'standalone'
end

local function characterName(src)
    local mode = frameworkName()
    local ok, name = pcall(function()
        if mode == 'esx' and GetResourceState('es_extended') == 'started' then
            local available, core = pcall(function() return exports['es_extended']:getSharedObject() end)
            if not available or not core then
                TriggerEvent('esx:getSharedObject', function(object) core = object end)
            end
            if not core then return nil end
            local player = core.GetPlayerFromId(src)
            if player then
                if player.getName then return player.getName() end
                return player.name
            end
        elseif mode == 'qb' and GetResourceState('qb-core') == 'started' then
            local player = exports['qb-core']:GetCoreObject().Functions.GetPlayer(src)
            local info = player and player.PlayerData and player.PlayerData.charinfo
            if info then return ((info.firstname or '') .. ' ' .. (info.lastname or '')):match('^%s*(.-)%s*$') end
        end
    end)
    if ok and type(name) == 'string' and name ~= '' then return name end
    return GetPlayerName(src) or 'Unknown'
end

local function syncMode()
    local mode = GetConvar('onesync', 'off'):lower()
    if mode == 'legacy' then return 'legacy' end
    if mode == 'on' or mode == 'infinity' then return 'infinity' end
    return 'off'
end

local function playerPosition(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    local pos = GetEntityCoords(ped)
    if not pos or (pos.x == 0 and pos.y == 0 and pos.z == 0) then return nil end
    return pos
end

local function publish(src, kind, message)
    local name = characterName(src)
    local mode = syncMode()
    local origin = mode ~= 'off' and playerPosition(src) or nil
    if origin then
        local bucket = GetPlayerRoutingBucket(src)
        for _, id in ipairs(GetPlayers()) do
            local target = tonumber(id)
            if GetPlayerRoutingBucket(target) == bucket then
                local pos = playerPosition(target)
                if target == src or (pos and #(pos - origin) <= Config.Distance) then
                    TriggerClientEvent('roleplay3d:show', target, src, kind, name, message)
                end
            end
        end
    else
        -- With OneSync off, positions are only available on clients.
        TriggerClientEvent('roleplay3d:show', -1, src, kind, name, message)
    end
end

local function notify(src, message)
    TriggerClientEvent('chat:addMessage', src, { args = { '3D RP', message } })
end

local function cleanText(value)
    return (value:gsub('[%c]', ' '):gsub('~', '')):match('^%s*(.-)%s*$'):sub(1, Config.MaxTextLength)
end

RegisterNetEvent('roleplay3d:emote', function(kind, text)
    local src = source
    if src <= 0 or (kind ~= 'me' and kind ~= 'do') or type(text) ~= 'string' then return end
    local message = cleanText(text)
    if message ~= '' then publish(src, kind, message) end
end)

local function rollCommand(src, args)
    if src <= 0 then return end
    local count = tonumber(args[1] or Config.DefaultDice)
    local sides = tonumber(args[2] or Config.DefaultSides)
    if not count or not sides or count % 1 ~= 0 or sides % 1 ~= 0
        or count < 1 or count > Config.MaxDice or sides < 2 or sides > Config.MaxSides then
        notify(src, ('Usage /%s [dice 1-%d] [sides 2-%d]'):format(Config.RollCommand, Config.MaxDice, Config.MaxSides))
        return
    end
    local values, total = {}, 0
    for i = 1, count do
        values[i] = math.random(1, sides)
        total = total + values[i]
    end
    publish(src, 'roll', ('rolled %dd%d: %s (total %d)'):format(count, sides, table.concat(values, ', '), total))
end

RegisterCommand(Config.RollCommand, rollCommand, false)
for _, alias in ipairs(Config.RollAliases) do
    if alias ~= Config.RollCommand then RegisterCommand(alias, rollCommand, false) end
end

CreateThread(function()
    print(('[3d-roleplay] Framework: %s | OneSync: %s'):format(frameworkName(), syncMode()))
end)
