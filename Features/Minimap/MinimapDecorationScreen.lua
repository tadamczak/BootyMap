local Map=BootyMap
local UI=Map.UI.ComponentsAPI
local Screen={}
Map.Features.Minimap.DecorationScreen=Screen
local surface,editor,api
function Screen.Configure(boundary) api=boundary end
function Screen.ApplyBorder(options)
    if options.border == "booty" then
        if not surface then
            local parent=api.GetFrame();local strata,level=api.GetSurfaceLayer()
            surface=UI.CreateContainer(nil,parent)
            surface:EnableMouse(false);surface:SetFrameStrata(strata);surface:SetFrameLevel(level)
            surface:SetPoint("TOPLEFT",parent,"TOPLEFT",-4,4);surface:SetPoint("BOTTOMRIGHT",parent,"BOTTOMRIGHT",4,-4)
        end
        UI.Window.ApplyProjectSurface(surface)
        api.Must(surface.SetBackdropColor,surface,0.015,0.015,0.015,0)
        api.Must(surface.Show,surface)
    elseif surface then api.Must(surface.Hide,surface) end
end
function Screen.EnsureEditor()
    if editor then return end
    local parent=api.GetFrame();local level=api.GetEditorLevel()
    editor=UI.CreateContainer("BootyMapEditOverlay",parent)
    editor:SetAllPoints(parent);editor:SetFrameStrata("DIALOG");editor:SetFrameLevel(level)
    UI.Window.ApplyProjectSurface(editor,nil,nil,0.25)
    editor:EnableMouse(true);editor:RegisterForDrag("LeftButton")
    editor:SetScript("OnDragStart",api.EditorDragStart);editor:SetScript("OnDragStop",api.EditorDragStop)
    editor:SetScript("OnHide",api.EditorHidden)
    if UI.CreateHeading then local label=UI.CreateHeading(editor,"BootyMap",3,"gold","settings");label:SetPoint("CENTER",editor,"CENTER",0,0) end
    editor:Hide()
end
function Screen.GetEditor() return editor end
function Screen.ShowEditor() api.Must(editor.Show,editor) end
function Screen.HideEditor() if editor then api.Must(editor.Hide,editor) end end
function Screen.StopEditor() return api.HideOwned(editor) end
function Screen.StopSurface() return api.HideOwned(surface) end
function Screen.AppendHover(options,collector)
    if options.hoverBorder and options.border == "booty" and surface then collector:Target("BootyMapHoverBorder",surface) end
    if editor and editor:IsShown() then collector:Root("BootyMapHoverEditor",editor) end
end
