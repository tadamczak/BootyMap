local Map = BootyMap
local Runtime = Map.Core.Runtime
Map.GetMinimapGeometry = Map.Adapters.NativeMinimap.GetGeometry
Map.ContainsMinimapPoint = Map.Adapters.NativeMinimap.ContainsPoint
function Map.GetProfilingTargets()
    local D, Native = BootyLib.Diagnostics, Map.Adapters.NativeMinimap
    local descriptor = D.CreateProfilingDescriptor(Map.version,
        "Minimap appearance/button/hover refresh, clock/coordinate services and existing active information/hover scripts. New scripts after Start, native/GPU drawing and the private drag-position observer are outside the fixed scope.")
    D.AddProfilingFunction(descriptor, Native, "Apply", "Minimap apply")
    D.AddProfilingFunction(descriptor, Native, "RefreshButtons", "Button layout")
    D.AddProfilingFunction(descriptor, Native, "RefreshHover", "Hover layout")
    D.AddProfilingFunction(descriptor, Runtime, "SetPosition", "Set minimap position")
    local service, information, hover = Map.Services.Information, Map.Features.Information.Controller, Map.Features.Hover.Controller
    D.AddProfilingFunction(descriptor, service, "Clock", "Clock text")
    D.AddProfilingFunction(descriptor, service, "Coordinates", "Coordinate text")
    D.AddProfilingFunction(descriptor, service, "Synchronize", "Map coordinate synchronization")
    D.AddProfilingFunction(descriptor, information, "Apply", "Information layout")
    D.AddProfilingFunction(descriptor, hover, "Enter", "Hover enter")
    D.AddProfilingFunction(descriptor, hover, "Leave", "Hover leave")
    local informationState = information and information.GetState and information.GetState()
    local hoverState = hover and hover.GetState and hover.GetState()
    D.AddProfilingScript(descriptor, informationState and informationState.frame, "OnUpdate", "Active information update", true)
    D.AddProfilingScript(descriptor, informationState and informationState.frame, "OnEvent", "Information events", true)
    D.AddProfilingScript(descriptor, hoverState and hoverState.frame, "OnUpdate", "Active hover animation", true)
    return descriptor
end

Map.Core.Product.Register()
