local ESX = exports['es_extended']:getSharedObject()
local activeMissions = {}
local cooldowns = {}

local webhook = "" -- ton webhook

local function sendDiscordLog(title, fields, color)
    if not webhook or webhook == '' then return end

    local description = ""
    if type(fields) == "table" then
        for _, data in ipairs(fields) do
            description = description .. ("**%s :** %s\n"):format(data.key, data.value)
        end
    else
        description = fields
    end

    local embed = {
        {
            ["color"] = color or 5763719,
            ["title"] = title,
            ["description"] = description,
            ["footer"] = {
                ["text"] = os.date('%d/%m/%Y %H:%M:%S')
            }
        }
    }

    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST',
        json.encode({ username = 'OldXBlunt', embeds = embed, avatar_url = 'https://i.goopics.net/sek245.png' }),
        { ['Content-Type'] = 'application/json' })
end



ESX.RegisterServerCallback('old_missionWeazel:canStartMission', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local identifier = xPlayer.identifier
        local currentTime = os.time()

        if cooldowns[identifier] and currentTime < cooldowns[identifier] then
            local remaining = cooldowns[identifier] - currentTime
            xPlayer.showNotification("~r~Je n'ai plus de mission pour toi, re passe plus tard")
            cb(false)
        else
            activeMissions[source] = true
            cb(true)
        end
    else
        cb(false)
    end
end)

ESX.RegisterServerCallback('old_missionWeazel:finishMission', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        if activeMissions[source] then
            local ped = GetPlayerPed(source)
            local pedCoords = GetEntityCoords(ped)
            local npcCoords = vector3(Config.StartNPC.coords.x, Config.StartNPC.coords.y, Config.StartNPC.coords.z)
            local distance = #(pedCoords - npcCoords)

            if distance <= 10.0 then
                xPlayer.addMoney(Config.Reward)
                xPlayer.showNotification("~g~Mission terminée. Voici votre récompense.")
                activeMissions[source] = nil
                cooldowns[xPlayer.identifier] = os.time() + Config.Cooldown
                sendDiscordLog("Mission weazel", {
                    { key = "Joueur", value = GetPlayerName(source) },
                    { key = "Action", value = "Mission terminée" }
                }, 3447003)
                cb(true)
            else
                print("cheater ?", source)
                cb(false)
            end
        else
            cb(false)
        end
    else
        cb(false)
    end
end)

AddEventHandler('playerDropped', function()
    activeMissions[source] = nil
end)
