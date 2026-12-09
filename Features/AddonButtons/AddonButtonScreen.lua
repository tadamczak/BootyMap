local Map = BootyMap
local UI = Map.UI.ComponentsAPI
local Screen = {}
Map.Features.AddonButtons.Screen = Screen
function Screen.Create()
    local frame = UI.CreateContainer("BootyMapButtonPanel", UIParent)
    frame:SetFrameStrata("MEDIUM"); UI.Window.ApplyProjectSurface(frame)
    return frame
end
function Screen.Size(frame, width, height) frame:SetWidth(width); frame:SetHeight(height) end
function Screen.GetSize(frame) return frame:GetWidth(), frame:GetHeight() end
function Screen.Position(frame, x, y) frame:ClearAllPoints(); frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y) end
function Screen.Hide(frame) frame:Hide() end
function Screen.Show(frame) frame:Show() end
function Screen.AppendHover(frame, options, collector)
    collector:Root("BootyMapHoverPanel", frame)
    if options.hoverButtons then collector:Target("BootyMapHoverPanel", frame) end
end
