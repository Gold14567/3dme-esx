local active = {}

local styles = {
    me = { color = { 165, 82, 136 }, label = 'ME' },
    ['do'] = { color = { 45, 123, 99 }, label = 'DO' },
    roll = { color = { 165, 82, 136 }, label = 'ROLL' }
}

local function escapeHtml(text)
    return (text:gsub('&', '&amp;'):gsub('<', '&lt;'):gsub('>', '&gt;'):gsub('"', '&quot;'):gsub("'", '&#39;'))
end

local function streamedPed(serverId)
    local player = GetPlayerFromServerId(serverId)
    if player == -1 or not NetworkIsPlayerActive(player) then return nil end
    local ped = GetPlayerPed(player)
    if ped == 0 or not DoesEntityExist(ped) then return nil end
    return ped
end

local function submit(kind, raw)
    local text = raw:match('^%S+%s+(.+)$')
    if text then TriggerServerEvent('roleplay3d:emote', kind, text) end
end

RegisterCommand('me', function(_, _, raw) submit('me', raw) end, false)
RegisterCommand('do', function(_, _, raw) submit('do', raw) end, false)

RegisterNetEvent('roleplay3d:show', function(serverId, kind, name, message)
    local style = styles[kind]
    if not style or type(name) ~= 'string' or type(message) ~= 'string' then return end
    local ped = streamedPed(serverId)
    if not ped then return end
    local distance = #(GetEntityCoords(ped) - GetEntityCoords(PlayerPedId()))
    if distance > Config.Distance then return end

    TriggerEvent('chat:addMessage', {
        color = style.color,
        args = { style.label .. ' | ' .. escapeHtml(name), escapeHtml(message) }
    })
    local line = { id = serverId, text = message, color = style.color, expires = GetGameTimer() + Config.Duration }
    active[#active + 1] = line
end)

local function drawText(coords, text, color)
    local visible, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not visible then return end
    SetTextScale(0.5, 0.5)
    SetTextFont(0)
    SetTextProportional(true)
    SetTextColour(color[1], color[2], color[3], 255)
    SetTextCentre(true)
    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(x, y)
end

CreateThread(function()
    while true do
        if #active == 0 then
            Wait(250)
        else
            local now = GetGameTimer()
            local stacks = {}
            for i = #active, 1, -1 do
                local line = active[i]
                if now >= line.expires then
                    table.remove(active, i)
                else
                    local ped = streamedPed(line.id)
                    if ped then
                        local coords = GetEntityCoords(ped)
                        if #(coords - GetEntityCoords(PlayerPedId())) <= Config.Distance then
                            local level = stacks[line.id] or 0
                            stacks[line.id] = level + 1
                            drawText(vector3(coords.x, coords.y, coords.z + 1.0 + level * 0.22), line.text, line.color)
                        end
                    end
                end
            end
            Wait(0)
        end
    end
end)

CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/me', 'Describe your action', { { name = 'text', help = 'Action' } })
    TriggerEvent('chat:addSuggestion', '/do', 'Describe a scene or condition', { { name = 'text', help = 'Description' } })
    TriggerEvent('chat:addSuggestion', '/' .. Config.RollCommand, 'Roll dice', {
        { name = 'dice', help = 'Number of dice' }, { name = 'sides', help = 'Sides per die' }
    })
end)
