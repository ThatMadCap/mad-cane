lib.addCommand('cane', {
    help = 'Start the canification',
}, function(source, args, raw)
    TriggerClientEvent('mad-cane:spawnCanes', source)
end)