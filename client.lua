local config = lib.require('config')
local spawnedCanes = {}
local isDancing = false

DoesEntityExist = DoesEntityExist
DeleteEntity = DeleteEntity
GetEntityCoords = GetEntityCoords
CreateObject = CreateObject
GetGameTimer = GetGameTimer
GetGamePool = GetGamePool
ApplyForceToEntity = ApplyForceToEntity
SetEntityCoords = SetEntityCoords
SetEntityRotation = SetEntityRotation

-- yeet da canes
local function cleanupCanes()
    if #spawnedCanes == 0 then
        return
    end

    for _, caneData in ipairs(spawnedCanes) do
        if DoesEntityExist(caneData.entity) then
            DeleteEntity(caneData.entity)
        end
    end

    spawnedCanes = {}
    isDancing = false

    lib.notify(config.Notifications.endDancing)
end

-- make da canes
local function spawnCanes()
    if isDancing then
        lib.notify(config.Notifications.alreadyDancing)
        return
    end

    local playerCoords = GetEntityCoords(cache.ped)
    local caneModel = 'prop_cs_walking_stick'

    lib.requestModel(caneModel)

    isDancing = true
    spawnedCanes = {}

    for i = 1, config.caneOptions.caneCount do
        local angle = (i - 1) * (360 / config.caneOptions.caneCount)
        local radians = math.rad(angle)
        local x = playerCoords.x + config.caneOptions.radius * math.cos(radians)
        local y = playerCoords.y + config.caneOptions.radius * math.sin(radians)
        local z = playerCoords.z

        local cane = CreateObject(caneModel, x, y, z, true, true, false)

        table.insert(spawnedCanes, {
            entity = cane,
            originalAngle = angle,
            baseCoords = {x = x, y = y, z = z}
        })
    end

    CreateThread(function()
        local startTime = GetGameTimer()

        lib.notify(config.Notifications.startDancing)

        while GetGameTimer() - startTime < config.caneOptions.duration and isDancing do
            local currentTime = GetGameTimer()
            local playerCoords = GetEntityCoords(cache.ped)

            -- cars
            local nearbyVehicles = GetGamePool('CVehicle')
            for _, vehicle in ipairs(nearbyVehicles) do
                local vehicleCoords = GetEntityCoords(vehicle)
                local distance = #(playerCoords - vehicleCoords)

                if distance < config.caneOptions.radius + 2.0 and distance > 1.0 then
                    local direction = vehicleCoords - playerCoords
                    direction = direction / distance

                    local force = config.caneOptions.vortexForce / (distance * distance)
                    ApplyForceToEntity(vehicle, 1, direction.x * force, direction.y * force, direction.z * force * 0.5, 0.0, 0.0, 0.0, false, false, true, true, false, true)
                end
            end

            -- peds
            local nearbyPeds = GetGamePool('CPed')
            for _, ped in ipairs(nearbyPeds) do
                if ped ~= cache.ped then
                    local pedCoords = GetEntityCoords(ped)
                    local distance = #(playerCoords - pedCoords)

                    if distance < config.caneOptions.radius and distance > 1.0 then
                        local direction = pedCoords - playerCoords
                        direction = direction / distance

                        local force = config.caneOptions.vortexForce / (distance * distance)
                        ApplyForceToEntity(ped, 1, direction.x * force, direction.y * force, direction.z * force * 0.3, 0.0, 0.0, 0.0, false, false, true, true, false, true)
                    end
                end
            end

            -- canes
            for i, caneData in ipairs(spawnedCanes) do
                if DoesEntityExist(caneData.entity) then
                    local timeOffset = (currentTime / 1000) * config.caneOptions.rotationSpeed
                    local angle = caneData.originalAngle + (timeOffset * 57.2958) -- convert to deg
                    local radians = math.rad(angle)

                    local x = playerCoords.x + config.caneOptions.radius * math.cos(radians)
                    local y = playerCoords.y + config.caneOptions.radius * math.sin(radians)

                    local bobOffset = math.sin((currentTime / 200) + i) * config.caneOptions.bobHeight
                    local z = playerCoords.z + bobOffset

                    SetEntityCoords(caneData.entity, x, y, z, false, false, false, false)
                    SetEntityRotation(caneData.entity, 0.0, 0.0, angle + 90.0, 2, true)
                end
            end
            Wait(0)
        end

        cleanupCanes()
        SetModelAsNoLongerNeeded(caneModel)

        SetTimeout(config.caneOptions.duration + 1000, function()
            if isDancing then
                cleanupCanes()
            end
        end)
    end)
end

RegisterNetEvent('mad-cane:spawnCanes', function()
    spawnCanes()
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        cleanupCanes()
    end
end)

AddEventHandler('playerDropped', function()
    cleanupCanes()
end)
