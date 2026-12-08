local Map = BootyMap
local Information = {}
Map.Features.Information.Controller = Information
local Service = Map.Services.Information
local state = {active = false, elapsed = 0, clockElapsed = 0, updates = 0}
local frame, clockText, coordsText, clockRow, coordsRow, options, lastClock, lastCoords, wasOpen
local function OpenMap() return Map.Adapters.NativeMinimap.IsWorldMapOpen() end
local function Update(force)
    local open = OpenMap()
    if options.coordsVisible and (force or wasOpen ~= open) then Service.Synchronize(open) end
    wasOpen = open
    if options.clockVisible and (force or state.clockElapsed >= 1) then
        state.clockElapsed = 0
        local text = Service.Clock(options.clockSource, options.clockFormat)
        if text ~= lastClock then clockText:SetText(text); lastClock = text end
    end
    if options.coordsVisible then
        local text = Service.Coordinates(open)
        if text ~= lastCoords then coordsText:SetText(text); lastCoords = text end
    end
    state.updates = state.updates + 1
end
local function OnUpdate()
    local delta = type(arg1) == "number" and arg1 or 0
    state.elapsed, state.clockElapsed = state.elapsed + delta, state.clockElapsed + delta
    local interval = options.coordsVisible and 0.25 or 1
    if state.elapsed < interval then return end
    state.elapsed = 0
    local ok, reason = pcall(Update, false)
    if not ok then
        frame:SetScript("OnUpdate", nil)
        state.failure = tostring(reason)
        Map.Adapters.NativeMinimap.ReportInformationFailure(state.failure)
    end
end
local function Wake()
    if state.active and not state.hoverPaused and frame:IsVisible() then
        frame:SetScript("OnUpdate", OnUpdate)
        if options.coordsVisible then
            frame:RegisterEvent("PLAYER_ENTERING_WORLD"); frame:RegisterEvent("ZONE_CHANGED")
            frame:RegisterEvent("ZONE_CHANGED_NEW_AREA"); frame:RegisterEvent("MINIMAP_ZONE_CHANGED")
        end
    end
end
local function Sleep() frame:SetScript("OnUpdate", nil); frame:UnregisterAllEvents() end
local function OnEvent()
    if options and options.coordsVisible then
        Service.Synchronize(OpenMap()); Update(false)
    end
end
local view
local function OnFrameEvent()
    local ok, reason = pcall(OnEvent)
    if not ok then Map.Adapters.NativeMinimap.ReportInformationFailure(tostring(reason)) end
end
local function Ensure()
    if frame then return end
    view = Map.Features.Information.Screen.Create(Map.Adapters.NativeMinimap.GetFrame(), Wake, Sleep, OnFrameEvent)
    frame, clockText, coordsText = view.frame, view.clockText, view.coordsText
    clockRow, coordsRow = view.clockRow, view.coordsRow
    state.frame, state.clockText, state.coordsText = frame, clockText, coordsText
    state.clockRow, state.coordsRow = clockRow, coordsRow
end
local function ResolveSide(side)
    local y, half, ratio, screenHeight = Map.Adapters.NativeMinimap.GetInformationBounds()
    return Map.Services.Geometry.InformationSide(side, options, y, half, ratio, screenHeight)
end
function Information.GetPanelGap(side)
    if not state.active then return 8 end
    local extent = 0
    if options.clockVisible and state.clockSide == side then extent = state.clockOffset + options.informationFontSize + 4 end
    if options.coordsVisible and state.coordsSide == side then extent = math.max(extent, state.coordsOffset + options.informationFontSize + 4) end
    local ratio = Map.Adapters.NativeMinimap.GetScaleRatio()
    return math.max(8, extent * ratio + 6)
end
function Information.Apply(value)
    if not value.clockVisible and not value.coordsVisible then Information.Stop(); return end
    Ensure(); options = value
    state.active, state.failure = true, nil
    state.elapsed, state.clockElapsed = 0, 0
    local offset = value.zoneVisible and value.zoneFontSize + 12 or 4
    local clockSide, coordsSide = ResolveSide(value.clockPositionText), ResolveSide(value.coordsPositionText)
    local clockOffset = clockSide == value.zonePosition and offset or 4
    local coordsOffset = coordsSide == value.zonePosition and offset or 4
    if value.clockVisible and coordsSide == clockSide then coordsOffset = coordsOffset + value.informationFontSize + 6 end
    state.clockSide, state.coordsSide, state.clockOffset, state.coordsOffset = clockSide, coordsSide, clockOffset, coordsOffset
    view:Layout(value, clockSide, coordsSide, clockOffset, coordsOffset)
    frame:UnregisterAllEvents()
    if Map.Adapters.NativeMinimap.IsVisible() then Update(true) end
    frame:Show(); Wake()
end
function Information.Stop()
    state.active, state.hoverPaused = false, false; options = nil
    if frame then Sleep(); frame:UnregisterAllEvents(); frame:Hide() end
end
function Information.SetHoverPaused(value)
    if state.hoverPaused == (value == true) then return end
    state.hoverPaused = value == true
    if not frame then return end
    if state.hoverPaused then Sleep()
    elseif state.active and frame:IsVisible() and Map.Adapters.NativeMinimap.GetState().active then Update(true); Wake() end
end
function Information.SetHoverRows(value)
    if clockRow then clockRow:EnableMouse(value and 1 or nil); coordsRow:EnableMouse(value and 1 or nil) end
end
function Information.GetState() return state end
