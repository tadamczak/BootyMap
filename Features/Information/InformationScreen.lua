local Map = BootyMap
local UI = Map.UI.ComponentsAPI
local Screen = {}
Map.Features.Information.Screen = Screen
local fonts = {friz = "Fonts\\FRIZQT__.TTF", arial = "Fonts\\ARIALN.TTF"}
local function Layout(view, label, row, visible, position, offset, options)
    label:SetFont(fonts[options.informationFont], options.informationFontSize, "")
    local color = options.informationColor
    label:SetTextColor(color[1], color[2], color[3], 1)
    local mapWidth = Map.Services.Geometry.Dimensions(options)
    label:SetWidth(math.max(mapWidth, 120)); label:SetHeight(options.informationFontSize + 4)
    row:SetWidth(math.max(mapWidth, 120)); row:SetHeight(options.informationFontSize + 4)
    label:ClearAllPoints()
    row:ClearAllPoints()
    if position == "top" then
        label:SetPoint("BOTTOM", view.map, "TOP", 0, offset); row:SetPoint("BOTTOM", view.map, "TOP", 0, offset)
    else
        label:SetPoint("TOP", view.map, "BOTTOM", 0, -offset); row:SetPoint("TOP", view.map, "BOTTOM", 0, -offset)
    end
    if visible then label:Show(); row:Show() else label:Hide(); row:Hide() end
end

function Screen.Create(parent, onShow, onHide, onEvent)
    local frame = UI.CreateContainer("BootyMapInformation", parent)
    frame:SetAllPoints(parent); frame:EnableMouse(false)
    local view = {frame = frame, map = parent}
    view.clockText = UI.CreateComponentLabel(frame, "", "gold")
    view.coordsText = UI.CreateComponentLabel(frame, "", "gold")
    view.clockRow = UI.CreateContainer(nil, frame); view.coordsRow = UI.CreateContainer(nil, frame)
    view.clockRow:EnableMouse(false); view.coordsRow:EnableMouse(false)
    frame:SetScript("OnShow", onShow); frame:SetScript("OnHide", onHide); frame:SetScript("OnEvent", onEvent)
    function view:Layout(options, clockSide, coordsSide, clockOffset, coordsOffset)
        Layout(self, self.clockText, self.clockRow, options.clockVisible, clockSide, clockOffset, options)
        Layout(self, self.coordsText, self.coordsRow, options.coordsVisible, coordsSide, coordsOffset, options)
    end
    function view:SetClock(text) self.clockText:SetText(text) end
    function view:SetCoordinates(text) self.coordsText:SetText(text) end
    function view:SetHoverRows(value) self.clockRow:EnableMouse(value and 1 or nil);self.coordsRow:EnableMouse(value and 1 or nil) end
    function view:AppendHover(options,collector)
        if options.clockVisible then collector:Root("BootyMapHoverClockRow",self.clockRow) end
        if options.coordsVisible then collector:Root("BootyMapHoverCoordsRow",self.coordsRow) end
        if options.hoverInformation then collector:Target("BootyMapHoverInformation",self.frame) end
    end
    function view:SetUpdate(callback) self.frame:SetScript("OnUpdate",callback) end
    function view:SubscribeCoordinates()
        self.frame:RegisterEvent("PLAYER_ENTERING_WORLD");self.frame:RegisterEvent("ZONE_CHANGED")
        self.frame:RegisterEvent("ZONE_CHANGED_NEW_AREA");self.frame:RegisterEvent("MINIMAP_ZONE_CHANGED")
    end
    function view:Unsubscribe() self.frame:UnregisterAllEvents() end
    function view:IsVisible() return self.frame:IsVisible() end
    function view:Show() self.frame:Show() end
    function view:Hide() self.frame:Hide() end
    return view
end
