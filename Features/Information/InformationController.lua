local Map = BootyMap
local Information = {}
Map.Features.Information.Controller = Information
local Service, geometry, screen
local api
function Information.Configure(deps) api = deps; Service, geometry, screen = deps.service, deps.geometry, deps.screen end
local state = {active = false, elapsed = 0, clockElapsed = 0, updates = 0}
local frame, clockText, coordsText, clockRow, coordsRow, options, lastClock, lastCoords, wasOpen, view
local function OpenMap() return api.native.IsWorldMapOpen() end
local function Update(force)
    local open = OpenMap()
    if options.coordsVisible and (force or wasOpen ~= open) then Service.Synchronize(open) end
    wasOpen = open
    if options.clockVisible and (force or state.clockElapsed >= 1) then
        state.clockElapsed = 0
        local text = Service.Clock(options.clockSource, options.clockFormat)
        if text ~= lastClock then view:SetClock(text); lastClock = text end
    end
    if options.coordsVisible then
        local text = Service.Coordinates(open)
        if text ~= lastCoords then view:SetCoordinates(text); lastCoords = text end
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
        view:SetUpdate(nil)
        state.failure = tostring(reason)
        api.failure(state.failure)
    end
end
local function Wake()
    if state.active and not state.hoverPaused and view:IsVisible() then
        view:SetUpdate(OnUpdate)
        if options.coordsVisible then
            view:SubscribeCoordinates()
        end
    end
end
local function Sleep() view:SetUpdate(nil); view:Unsubscribe() end
local function OnEvent()
    if options and options.coordsVisible then
        Service.Synchronize(OpenMap()); Update(false)
    end
end
local function OnFrameEvent()
    local ok, reason = pcall(OnEvent)
    if not ok then api.failure(tostring(reason)) end
end
local function Ensure()
    if frame then return end
    view = screen.Create(api.native.GetFrame(), Wake, Sleep, OnFrameEvent)
    frame, clockText, coordsText = view.frame, view.clockText, view.coordsText
    clockRow, coordsRow = view.clockRow, view.coordsRow
    state.frame, state.clockText, state.coordsText = frame, clockText, coordsText
    state.clockRow, state.coordsRow = clockRow, coordsRow
end
local function ResolveSide(side)
    local y, half, ratio, screenHeight = api.native.GetInformationBounds()
    return geometry.InformationSide(side, options, y, half, ratio, screenHeight)
end
function Information.GetPanelGap(side)
    if not state.active then return 8 end
    return geometry.InformationGap(options,state.clockSide,state.coordsSide,state.clockOffset,state.coordsOffset,side,api.native.GetScaleRatio())
end
function Information.Apply(value)
    if not value.clockVisible and not value.coordsVisible then Information.Stop(); return end
    Ensure(); options = value
    state.active, state.failure = true, nil
    state.elapsed, state.clockElapsed = 0, 0
    local clockSide, coordsSide = ResolveSide(value.clockPositionText), ResolveSide(value.coordsPositionText)
    local clockOffset, coordsOffset = geometry.InformationLayout(value,clockSide,coordsSide)
    state.clockSide, state.coordsSide, state.clockOffset, state.coordsOffset = clockSide, coordsSide, clockOffset, coordsOffset
    view:Layout(value, clockSide, coordsSide, clockOffset, coordsOffset)
    view:Unsubscribe()
    if api.native.IsVisible() then Update(true) end
    view:Show(); Wake()
end
function Information.Stop()
    state.active, state.hoverPaused = false, false; options = nil
    if frame then Sleep(); view:Unsubscribe(); view:Hide() end
end
function Information.SetHoverPaused(value)
    if state.hoverPaused == (value == true) then return end
    state.hoverPaused = value == true
    if not frame then return end
    if state.hoverPaused then Sleep()
    elseif state.active and view:IsVisible() and api.native.IsActive() then Update(true); Wake() end
end
function Information.SetHoverRows(value)
    if view then view:SetHoverRows(value) end
end
function Information.GetState() return state end

function Information.AppendHover(options, collector) if state.active then view:AppendHover(options,collector) end end
function Information.GetProfilingFrame() return frame end
