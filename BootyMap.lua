local Map = BootyMap
local Runtime = Map.Core.Runtime
Map.GetMinimapGeometry = Map.Modules.NativeMinimap.GetGeometry
Map.ContainsMinimapPoint = Map.Modules.NativeMinimap.ContainsPoint
function Map.GetProfilingTargets()
    local D, Native = BootyLib.Diagnostics, Map.Modules.NativeMinimap
    local descriptor = D.CreateProfilingDescriptor(Map.version,
        "Minimap appearance/button/hover refresh, clock/coordinate services and existing active information/hover scripts. New scripts after Start, native/GPU drawing and the private drag-position observer are outside the fixed scope.")
    D.AddProfilingFunction(descriptor, Native, "Apply", "Minimap apply")
    D.AddProfilingFunction(descriptor, Native, "RefreshButtons", "Button layout")
    D.AddProfilingFunction(descriptor, Native, "RefreshHover", "Hover layout")
    D.AddProfilingFunction(descriptor, Runtime, "SetPosition", "Set minimap position")
    local service, information, hover = Map.Services.Information, Map.Modules.Information, Map.Modules.Hover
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

Map.Product = {
    id = "map", name = "BootyMap", title = "BootyMap", settingsLabel = "Map",
    version = Map.version, apiVersion = Map.API_VERSION, namespace = Map,
    description = "Layout, appearance, zoom and native indicators for your minimap.",
    requiredAddons = {"BootyLib"},
    Initialize = Runtime.Initialize, OnHostReady = Runtime.OnHostReady,
    OnActivationFailed = Runtime.OnActivationFailed,
    GetDatabase = Map.Database.Ensure, GetSettings = Map.GetSettings, GetProfilingTargets = Map.GetProfilingTargets,
    Stop = Runtime.Stop, Start = Runtime.Start, IsBusy = Runtime.IsBusy,
    BeginSettingsBatch = Runtime.BeginSettingsBatch, EndSettingsBatch = Runtime.EndSettingsBatch,
    OnSettingsProfileApplied = Runtime.OnSettingsProfileApplied,
    views = {{id = "map", label = "Map", icon = "monitor", create = Runtime.CreateView,
        IsAvailable = Runtime.IsAvailable, width = 580, height = 450, minWidth = 350, minHeight = 300}},
    GetQuickMenu = function(host)
        return {{text = "Map", icon = "monitor", enabled = Runtime.IsAvailable(), action = function() return host.OpenView("map") end},
            {text = "Settings", icon = "settings", action = function() return host.OpenSettings() end},
            {text = "Reset minimap layout", icon = "monitor", action = Runtime.ResetLayout}}
    end,
}
local product, failure = BootyLib.RegisterProduct(Map.Product)
if not product then BootyLib.Print(failure) end
SlashCmdList = SlashCmdList or {}
SLASH_BOOTYMAP1, SLASH_BOOTYMAP2 = "/bm", "/bootymap"
SlashCmdList.BOOTYMAP = function(command)
    command = string.lower(string.gsub(string.gsub(command or "", "^%s+", ""), "%s+$", ""))
    local ok, reason = Runtime.Open(command)
    if ok == false and reason then BootyLib.Print("BootyMap: " .. tostring(reason)) end
    return ok, reason
end
