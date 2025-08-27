Dispatch = {}

local GetResourceState = GetResourceState
local ipairs = ipairs

local dispatches = {
    {name = 'linden_outlawalert', bridge = 'linden_outlawalert'},
}

local dispatchFound = false

for _, resource in ipairs(dispatches) do
    if GetResourceState(resource.name) == 'started' then
        lib.load(('bridge.dispatch.%s.client'):format(resource.bridge))
        lib.print.debug(('Dispatch found: %s'):format(resource.name))
        dispatchFound = true
        break
    end
end

if not dispatchFound then
    lib.load('bridge.dispatch.custom.client')
    lib.print.warn('No dispatch resource found: falling back to custom')
end