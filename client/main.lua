local ESX = exports['es_extended']:getSharedObject()
local missionActive = false
local photosTaken = 0
local targetPeds = {}
local mainPed = nil
local currentProp = nil

local function updateWaypoint()
    for i = 1, #targetPeds do
        if not targetPeds[i].taken then
            SetNewWaypoint(targetPeds[i].coords.x, targetPeds[i].coords.y)
            return
        end
    end
    SetNewWaypoint(Config.StartNPC.coords.x, Config.StartNPC.coords.y)
end

local function takePhoto(targetIndex)
    local ped = PlayerPedId()
    local animDict = 'cellphone@female'
    local animName = 'cellphone_text_read_base_cover_low'
    local propModel = GetHashKey('prop_ing_camera_01')
    local ptfxAsset = 'scr_bike_business'
    local ptfxName = 'scr_bike_cfid_camera_flash'

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(10)
    end

    RequestModel(propModel)
    while not HasModelLoaded(propModel) do
        Wait(10)
    end

    RequestNamedPtfxAsset(ptfxAsset)
    while not HasNamedPtfxAssetLoaded(ptfxAsset) do
        Wait(10)
    end

    TaskPlayAnim(ped, animDict, animName, 4.0, -4.0, -1, 49, 0, false, false, false)

    local startCoords = GetEntityCoords(ped)
    currentProp = CreateObject(propModel, startCoords.x, startCoords.y, startCoords.z, true, true, false)
    AttachEntityToEntity(currentProp, ped, GetPedBoneIndex(ped, 28422), 0.010000, -0.030000, 0.052000, -172.048706,
        -163.938904, -29.022100, true, true, false, true, 1, true)

    Wait(200)

    local endTime = GetGameTimer() + 5000
    local nextFlash = 0
    local failed = false

    while GetGameTimer() < endTime do
        Wait(10)

        local currentCoords = GetEntityCoords(ped)
        if #(currentCoords - startCoords) > 0.5 then
            failed = true
            break
        end

        if GetGameTimer() > nextFlash then
            UseParticleFxAssetNextCall(ptfxAsset)
            StartParticleFxNonLoopedOnEntity(ptfxName, currentProp, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, false, false,
                false)
            nextFlash = GetGameTimer() + math.random(400, 700)
        end
    end

    ClearPedTasks(ped)
    DeleteEntity(currentProp)
    currentProp = nil

    if failed then
        ESX.ShowNotification("~r~La photo est floue car vous avez bougé. Veuillez recommencer.")
        return
    end

    targetPeds[targetIndex].taken = true
    photosTaken = photosTaken + 1

    if photosTaken >= 1 then
        ESX.ShowNotification("~g~Vous avez la photo. Retournez voir le contact.")
    end
    updateWaypoint()
end

local function startMission()
    ESX.TriggerServerCallback('old_missionWeazel:canStartMission', function(canStart)
        if canStart then
            local availableTargets = {}
            for i = 1, #Config.Targets do
                table.insert(availableTargets, Config.Targets[i])
            end

            math.randomseed(GetGameTimer())
            if #availableTargets > 0 then
                local randomIndex = math.random(1, #availableTargets)
                currentTargetData = availableTargets[randomIndex]

                SetNuiFocus(true, true)
                SendNUIMessage({
                    action = 'open',
                    model = currentTargetData.model
                })
            end
        end
    end)
end

RegisterNUICallback('acceptMission', function(data, cb)
    SetNuiFocus(false, false)
    if currentTargetData then
        TriggerServerEvent('old_missionWeazel:setActive')
        missionActive = true
        photosTaken = 0
        targetPeds = {}
        ESX.ShowNotification("Mission acceptée. Rendez-vous au point GPS pour prendre la cible en photo.")

        local model = GetHashKey(currentTargetData.model)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end

        local ped = CreatePed(4, model, currentTargetData.coords.x, currentTargetData.coords.y,
            currentTargetData.coords.z, currentTargetData.coords.w, false, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        FreezeEntityPosition(ped, true)

        RequestAnimDict(currentTargetData.animDict)
        while not HasAnimDictLoaded(currentTargetData.animDict) do
            Wait(10)
        end
        TaskPlayAnim(ped, currentTargetData.animDict, currentTargetData.animName, 8.0, -8.0, -1, 1, 0, false, false,
            false)

        table.insert(targetPeds, { ped = ped, coords = currentTargetData.coords, taken = false })
        updateWaypoint()
    end
    cb('ok')
end)

RegisterNUICallback('closeUI', function(data, cb)
    SetNuiFocus(false, false)
    currentTargetData = nil
    cb('ok')
end)

local function finishMission()
    ESX.TriggerServerCallback('old_missionWeazel:finishMission', function(success)
        if success then
            missionActive = false

            for i = 1, #targetPeds do
                if DoesEntityExist(targetPeds[i].ped) then
                    DeleteEntity(targetPeds[i].ped)
                end
            end
            targetPeds = {}
        end
    end)
end

Citizen.CreateThread(function()
    local model = GetHashKey(Config.StartNPC.model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end
    mainPed = CreatePed(4, model, Config.StartNPC.coords.x, Config.StartNPC.coords.y, Config.StartNPC.coords.z,
        Config.StartNPC.coords.w, false, true)
    SetEntityInvincible(mainPed, true)
    SetBlockingOfNonTemporaryEvents(mainPed, true)
    FreezeEntityPosition(mainPed, true)

    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)

        local distMain = #(coords - vector3(Config.StartNPC.coords.x, Config.StartNPC.coords.y, Config.StartNPC.coords.z))
        if distMain < 3.0 then
            wait = 0
            if not missionActive then
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour lancer la mission")
                if IsControlJustPressed(0, 51) then
                    startMission()
                end
            elseif missionActive and photosTaken >= 1 then
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour terminer la mission")
                if IsControlJustPressed(0, 51) then
                    finishMission()
                end
            end
        end

        if missionActive and photosTaken < 1 then
            for i = 1, #targetPeds do
                if not targetPeds[i].taken then
                    local pedCoords = GetEntityCoords(targetPeds[i].ped)
                    local distTarget = #(coords - pedCoords)
                    if distTarget < 10.0 and HasEntityClearLosToEntity(playerPed, targetPeds[i].ped, 17) then
                        wait = 0
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour prendre la photo")
                        if IsControlJustPressed(0, 51) then
                            takePhoto(i)
                        end
                    end
                end
            end
        end
        Wait(wait)
    end
end)

CreateThread(function()
    for _, info in ipairs(Config.Blips) do
        local blip = AddBlipForCoord(info.coords.x, info.coords.y, info.coords.z)
        SetBlipSprite(blip, info.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, info.scale)
        SetBlipColour(blip, info.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(info.name)
        EndTextCommandSetBlipName(blip)
    end
end)



AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if mainPed and DoesEntityExist(mainPed) then
            DeleteEntity(mainPed)
        end
        for i = 1, #targetPeds do
            if DoesEntityExist(targetPeds[i].ped) then
                DeleteEntity(targetPeds[i].ped)
            end
        end
        if currentProp and DoesEntityExist(currentProp) then
            DeleteEntity(currentProp)
        end
    end
end)
