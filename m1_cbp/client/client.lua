ESX = exports['es_extended']:getSharedObject()



local menuOpen = false



-- Shop location
local shop = vector4(500.0005, -605.0588, 25.6361, 5.7093)

Citizen.CreateThread(function()
  local model = `cs_vincent`
  RequestModel(model)
  while not HasModelLoaded(model) do Wait(1) end

  local ped = CreatePed(4, model, shop.x, shop.y, shop.z - 1.0, shop.w, false, true)
  FreezeEntityPosition(ped, true)
  SetEntityInvincible(ped, true)
  SetBlockingOfNonTemporaryEvents(ped, true)
end)

Citizen.CreateThread(function()
  local validMods = { 'OptiBlack', 'Dermaplating', 'AdrenaCore', 'SynapBoost' }
  local BuffPrices = {
    OptiBlack    = 10000,
    Dermaplating = 15000,
    AdrenaCore   = 20000,
    SynapBoost   = 12000
  }

  while true do
    Wait(0)
    local pos  = GetEntityCoords(PlayerPedId())
    local dist = #(pos - vector3(shop.x, shop.y, shop.z))

    if dist < 10.0 then
      DrawMarker(2, shop.x, shop.y, shop.z + 0.2, 0,0,0, 0,0,0, 1.0,1.0,0.2, 0,255,255,100)
      if dist < 1.5 then
        ESX.ShowHelpNotification('Press ~INPUT_CONTEXT~ to open the Bio-Mod Shop')
        if IsControlJustReleased(0, 38) then
          local elements = {}
          for _, key in ipairs(validMods) do
            table.insert(elements, {
              label = key .. ' — $' .. BuffPrices[key],
              value = key
            })
          end

          ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'biomod_shop', {
            title    = 'Bio-Mod Clinic',
            align    = 'top-left',
            elements = elements
          }, function(data, menu)
            menu.close()
            TriggerServerEvent('biomods:purchaseBuff', data.current.value)
          end, function(_, menu)
            menu.close()
          end)
        end
      end
    end
  end
end)

local function toggleMenu()
  menuOpen = not menuOpen
  SetNuiFocus(menuOpen, menuOpen)
  SendNUIMessage({ action = menuOpen and 'showMenu' or 'hideMenu' })
  if menuOpen then SendNUIMessage({ action = 'initDrag' }) end
end
RegisterCommand('openBiomods', toggleMenu, false)
RegisterKeyMapping('openBiomods', 'Open Bio-Mod Menu', 'keyboard', 'F10')

RegisterNUICallback('exit', function(_, cb)
  toggleMenu()
  cb('ok')
end)
RegisterNUICallback('applyBiomod', function(data, cb)
  TriggerServerEvent('biomods:purchaseBuff', data.buff)
  cb('ok')
end)

RegisterNetEvent('biomods:buffEquipped', function(buffId, duration)
  local expiresAt = GetGameTimer() + (duration * 1000)
  SendNUIMessage({ action = 'buffEquipped', buff = buffId, expiresAt = expiresAt })

  if buffId == 'OptiBlack' then
    SetNightvision(true)
    Citizen.SetTimeout(duration * 1000, function()
      SetNightvision(false)
    end)

  elseif buffId == 'Dermaplating' then
    SetPedArmour(PlayerPedId(), 100)

  elseif buffId == 'AdrenaCore' then
    StatSetFloat(`MP0_STAMINA_RECHARGE_MULTIPLIER`, 1.5)
    Citizen.SetTimeout(duration * 1000, function()
      StatSetFloat(`MP0_STAMINA_RECHARGE_MULTIPLIER`, 1.0)
    end)

  elseif buffId == 'SynapBoost' then
    SetRunSprintMultiplierForPlayer(PlayerId(), 2.0)
    Citizen.SetTimeout(duration * 1000, function()
      SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
    end)
  end
end)

Citizen.CreateThread(function()
  while true do
    Wait(0)
    if menuOpen then
      DisableAllControlActions(0)
      EnableControlAction(0, 1, true)
      EnableControlAction(0, 2, true)
    end
  end
end)
