local Map=BootyMap
local UI=Map.UI.ComponentsAPI
local Screen={}
Map.Features.Minimap.DecorationScreen=Screen
local surface,editor,api
function Screen.Configure(boundary) api=boundary end
function Screen.ApplyBorder(options)
    if options.border == "booty" then
        if not surface then
            local parent=api.getParent();local strata,level=api.getSurfaceLayer()
            surface=UI.CreateContainer(nil,parent)
            surface:EnableMouse(false);surface:SetFrameStrata(strata);surface:SetFrameLevel(level)
            surface:SetPoint("TOPLEFT",parent,"TOPLEFT",-4,4);surface:SetPoint("BOTTOMRIGHT",parent,"BOTTOMRIGHT",4,-4)
        end
        UI.Window.ApplyProjectSurface(surface)
        api.write(surface.SetBackdropColor,surface,0.015,0.015,0.015,0)
        api.write(surface.Show,surface)
    elseif surface then api.write(surface.Hide,surface) end
end
function Screen.EnsureEditor()
    if editor then return end
    local parent=api.getParent();local level=api.getEditorLevel()
    editor=UI.CreateContainer("BootyMapEditOverlay",parent)
    editor:SetAllPoints(parent);editor:SetFrameStrata("DIALOG");editor:SetFrameLevel(level)
    UI.Window.ApplyProjectSurface(editor,nil,nil,0.25)
    editor:EnableMouse(true);editor:RegisterForDrag("LeftButton")
    editor:SetScript("OnDragStart",api.onDragStart);editor:SetScript("OnDragStop",api.onDragStop)
    editor:SetScript("OnHide",api.onHidden)
    if UI.CreateHeading then local label=UI.CreateHeading(editor,"BootyMap",3,"gold","settings");label:SetPoint("CENTER",editor,"CENTER",0,0) end
    editor:Hide()
end
function Screen.ShowEditor() api.write(editor.Show,editor) end
function Screen.HideEditor() if editor then api.write(editor.Hide,editor) end end
function Screen.StopEditor() return api.hide(editor) end
function Screen.StopSurface() return api.hide(surface) end
function Screen.AppendHover(options,collector)
    if options.hoverBorder and options.border == "booty" and surface then collector:Target("BootyMapHoverBorder",surface) end
    if editor and editor:IsShown() then collector:Root("BootyMapHoverEditor",editor) end
end
