
ESX = exports['es_extended']:getSharedObject()

-- Price in actual cash for each mod
local BuffPrices = {
  OptiBlack    = 10000,
  Dermaplating = 15000,
  AdrenaCore   = 20000,
  SynapBoost   = 12000
}

-- Duration in seconds for each buff
local BuffDurations = {
  OptiBlack    = 300,
  Dermaplating = 600,
  AdrenaCore   = 300,
  SynapBoost   = 300
}

RegisterServerEvent('biomods:purchaseBuff')
AddEventHandler('biomods:purchaseBuff', function(buffId)
  local src     = source
  local xPlayer = ESX.GetPlayerFromId(src)
  local price   = BuffPrices[buffId]

  if not price then
    return TriggerClientEvent('esx:showNotification', src, 'Invalid Bio-Mod')
  end

  if xPlayer.getMoney() >= price then
    xPlayer.removeMoney(price)

    local duration = BuffDurations[buffId] or 300
    TriggerClientEvent('biomods:buffEquipped', src, buffId, duration)
    TriggerClientEvent('esx:showNotification', src, 'Purchased Bio-Mod: ' .. buffId)
  else
    TriggerClientEvent('esx:showNotification', src, 'Not enough cash')
  end
end)


