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
    return view
end
