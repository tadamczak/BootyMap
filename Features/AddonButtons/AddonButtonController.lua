local Map = BootyMap
local Controller = {}
Map.Features.AddonButtons.Controller = Controller
local api, state, screen, geometry, informationGap, panel, events, refresh, configuration, ui
function Controller.Configure(deps)
    api, state, screen, geometry, informationGap, refresh = deps.native, deps.state, deps.screen, deps.geometry, deps.informationGap, deps.refresh
    configuration, ui = deps.configuration, deps.ui
end
function Controller.Stop()
    if events then events:UnregisterAllEvents() end
    api.ReleaseButtons()
    local ok, reason = api.HideOwned(panel); if not ok then api.Fail(reason) end
    state.buttonCount, state.buttonNames, state.buttonStatus = 0, "", ""
end
function Controller.Apply(options)
    if not options.collectButtons then Controller.Stop(); return end
    if api.HasButtonCollector() then
        Controller.Stop(); state.buttonStatus = "MinimapButtonFrame owns addon buttons; disable it and reload to use this panel."; return
    end
    state.buttonStatus = ""
    if not panel then
        panel = screen.Create(); state.buttonPanel = panel
        events = ui.CreateContainer("BootyMapButtonEvents", UIParent)
        events:SetScript("OnEvent", function() refresh() end)
    end
    events:RegisterEvent("ADDON_LOADED"); events:RegisterEvent("PLAYER_ENTERING_WORLD")
    local exceptions = configuration.ParseButtonNames(options.buttonExceptions)
    local ranks = configuration.ParseButtonNames(options.buttonOrder)
    local includes = configuration.ParseButtonNames(options.buttonIncludes)
    local list, seen = {}, {}
    local function Add(frame, explicitOnly)
        if not seen[frame] and api.IsButtonCandidate(frame, exceptions, includes) then
            seen[frame] = explicitOnly and "explicit" or true; table.insert(list, frame)
        end
    end
    api.VisitButtons(function(frame, explicitOnly)
        if not api.IsButtonInPanel(frame, panel) or (explicitOnly and not includes[api.ButtonName(frame)]) or not api.IsButtonCandidate(frame, exceptions, includes) then api.ReleaseButton(frame)
        else Add(frame, explicitOnly) end
    end)
    api.DiscoverButtons(Add)
    for name in pairs(includes) do local frame = api.FindButton(name); if frame then Add(frame, true) end end
    table.sort(list, function(a,b)
        local an, bn = api.ButtonName(a), api.ButtonName(b)
        local ar, br = ranks[an] or 9999, ranks[bn] or 9999
        if ar ~= br then return ar < br end
        return an < bn
    end)
    local count = table.getn(list); state.buttonCount = count
    if count == 0 then state.buttonNames = ""; screen.Hide(panel); return end
    local width, height, columns = geometry.PanelSize(count, options)
    screen.Size(panel, width, height)
    local x,y,half,halfY,screenW,screenH = api.GetPanelBounds()
    local pw,ph = screen.GetSize(panel)
    local gap = (options.buttonSide == "top" or options.buttonSide == "bottom") and informationGap(options.buttonSide) or 8
    local side = geometry.PanelSide(options.buttonSide,x,y,half,halfY,pw,ph,screenW,screenH,gap)
    if side == "top" or side == "bottom" then gap = informationGap(side) end
    x,y = geometry.PanelPosition(side,x,y,half,halfY,pw,ph,screenW,screenH,gap)
    screen.Position(panel,x,y)
    local names = {}
    for index, frame in ipairs(list) do
        local bx,by = geometry.PanelSlot(index,columns,options.buttonSize,options.buttonSpacing)
        api.PlaceButton(frame,panel,options.buttonSize,bx,by,seen[frame] == "explicit")
        names[index] = api.ButtonName(frame)
    end
    state.buttonNames = table.concat(names, ", "); screen.Show(panel)
end
function Controller.AppendHover(options, collector)
    if panel and options.collectButtons and state.buttonCount > 0 then
        collector:Root("BootyMapHoverPanel",panel)
        api.VisitButtons(function(frame) collector:Root(api.ButtonName(frame),frame) end)
        if options.hoverButtons then collector:Target("BootyMapHoverPanel",panel) end
    end
end
