local Map = BootyMap
local Runtime = Map.Core.Runtime
Map.GetMinimapGeometry = Map.Adapters.NativeMinimap.GetGeometry
Map.ContainsMinimapPoint = Map.Adapters.NativeMinimap.ContainsPoint
function Map.GetProfilingTargets()
    local D, Native = BootyLib.Diagnostics, Map.Features.Minimap.Controller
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
    local informationFrame=information.GetProfilingFrame()
    local hoverFrame=hover.GetProfilingFrame()
    D.AddProfilingScript(descriptor, informationFrame, "OnUpdate", "Active information update", true, 0, 0)
    D.AddProfilingScript(descriptor, informationFrame, "OnEvent", "Information events", true, 0, 0)
    D.AddProfilingScript(descriptor, hoverFrame, "OnUpdate", "Active hover animation", true, 0, 0)
    return descriptor
end

Map.Core.Composition.Configure()
Map.Core.Product.Register()
