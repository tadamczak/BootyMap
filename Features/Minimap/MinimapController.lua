local Map = BootyMap
local Controller = {}
Map.Features.Minimap.Controller = Controller
local native, information, hover, buttons, compatibility, decoration, screen, configuration
local store, failureObserver
local status = {active=false,editing=false,restorationBlocked=false,foreignChanges=0,compatibility="",buttonCount=0,buttonNames="",buttonStatus=""}
function Controller.GetState() return status end
function Controller.Configure(deps)
    native, information, hover, buttons, compatibility, decoration, screen, configuration = deps.native, deps.information, deps.hover, deps.buttons, deps.compatibility, deps.decoration, deps.screen, deps.configuration
    for _, key in ipairs({"GetGeometry","ContainsPoint","OwnsGeometry","SetPositionObserver"}) do Controller[key] = native[key] end
end
function Controller.SetFailureObserver(callback) failureObserver = type(callback) == "function" and callback or nil end
function Controller.Fail(reason)
    local original = tostring(reason)
    local restored, restoreReason = Controller.Stop()
    local state = status
    state.failure = original .. (restored and "" or " Restoration: " .. tostring(restoreReason))
    if failureObserver then
        local ok, failure = native.Invoke(failureObserver,state.failure)
        if not ok then state.failure = state.failure .. " Notification: " .. tostring(failure) end
    end
    return false,state.failure
end
Controller.ReportInformationFailure = Controller.Fail
function Controller.Stop()
    native.Disarm()
    local failures = {}
    local function Attempt(callback)
        local ran,ok,reason=native.Invoke(callback)
        if not ran or ok == false then table.insert(failures,tostring(ran and reason or ok)) end
    end
    Attempt(native.CancelDrag);Attempt(compatibility.Stop);Attempt(hover.Stop);Attempt(information.Stop);Attempt(buttons.Stop)
    Attempt(decoration.StopEditor);Attempt(decoration.StopSurface)
    local ok, reason = native.RestoreProperties(failures)
    if ok then store = nil end
    return ok, reason
end
local function UpdateEditor(options)
    local state=status
    if state.active and options and (state.editing or options.locked == false) then
        decoration.EnsureEditor();state.editFrame=decoration.GetEditor()
        native.SetMovable(true);decoration.ShowEditor()
    else
        native.CancelDrag();decoration.HideEditor();native.SetMovable(nil)
    end
end
function Controller.ApplyHover()
    local options=store.preferences
    hover.Stop()
    local collector=native.CreateHoverCollector(options)
    information.AppendHover(options,collector);buttons.AppendHover(options,collector)
    collector:Decorations();decoration.AppendHover(options,collector)
    hover.Apply(options,collector.roots,collector.targets)
end
function Controller.RefreshHover()
    if not status.active or not store then return false,"Native minimap is not active." end
    local ok,reason=native.Invoke(Controller.ApplyHover)
    if not ok then return Controller.Fail(reason) end
    return true
end
function Controller.RefreshButtons()
    if not status.active or not store then return false,"Enable BootyMap before refreshing buttons." end
    local ok,reason=native.Invoke(buttons.Apply,store.preferences)
    if not ok then return Controller.Fail(reason) end
    return Controller.RefreshHover()
end
function Controller.DragFinished(options)
    information.Apply(options)
    if options.collectButtons then native.Must(Controller.RefreshButtons) else native.Must(Controller.RefreshHover) end
    return true
end
local function ApplyAll()
    native.Prepare();hover.Stop()
    local options=store.preferences
    local width,height=native.ApplyProperties(options)
    native.ApplyBorder(options);decoration.ApplyBorder(options);native.ApplyWidgets(options)
    information.Apply(options);buttons.Apply(options);compatibility.Apply(options,width,height)
    if options.shape ~= "circle" and native.HasQuestAddons() then native.Note("pfQuest corner discovery remains circular; viewport clipping is optional. Its files and the pfUI namespace stay unchanged.") end
    UpdateEditor(options);hover.Refresh()
end
function Controller.Apply(value)
    if not status.active then return false,"Native minimap is not active." end
    local valid,failure=configuration.Validate(value)
    if not valid then return false,failure end
    if not value or type(value.preferences) ~= "table" then return false,"Minimap preferences are unavailable." end
    store=value;native.SetStore(value)
    local ok,reason=native.Invoke(ApplyAll)
    if not ok then return Controller.Fail(reason) end
    status.failure=nil
    return true
end
function Controller.Start(value)
    local valid,failure=configuration.Validate(value)
    if not valid then return false,failure end
    if not value or type(value.preferences) ~= "table" then return false,"Minimap preferences are unavailable." end
    if status.restorationBlocked then local ok,reason=Controller.Stop();if not ok then return false,reason end end
    native.Begin(value)
    local ok,reason=Controller.Apply(value)
    if not ok and status.active then return Controller.Fail(reason) end
    return ok,reason
end
function Controller.SetEditing(value)
    if type(value) ~= "boolean" then return false,"Choose edit mode on or off." end
    if value and not status.active then return false,"Native minimap is not active." end
    local ok,reason=native.Invoke(function()
        if value then decoration.EnsureEditor();status.editFrame=decoration.GetEditor() end
        native.SetEditFlag(value);UpdateEditor(store and store.preferences)
        if status.active then native.Must(Controller.RefreshHover) end
    end)
    if not ok then return Controller.Fail(reason) end
    return true
end
local viewModel={}
function Controller.CreateOverview(parent,host,runtime)
    local view
    local function Result(ok,failure)
        if not ok and failure then host.Print(failure) end
        view:Refresh()
    end
    local function ToggleEnabled()
        local failure,enabled,exists=runtime.GetViewStatus()
        if not exists then host.Print(failure);return end
        Result(runtime.SetEnabled(not enabled))
    end
    local function Model()
        local state=status
        local failure,enabled=runtime.GetViewStatus()
        local message=state.active and "Minimap customizations are active." or "Native minimap customizations are disabled."
        if state.editing then message=message.." Edit mode: drag the minimap to move it." end
        if state.buttonStatus ~= "" then message=message.."\n"..state.buttonStatus
        elseif state.buttonCount > 0 then message=message.."\nAddon panel: "..state.buttonCount.." buttons." end
        local status=compatibility.GetStatus()
        if status ~= "" then message=message.."\n"..status end
        if state.compatibility and state.compatibility ~= "" then message=message.."\n"..tostring(state.compatibility) end
        if state.foreignChanges and state.foreignChanges > 0 then message=message.."\nAnother addon changed minimap controls. Disable and enable BootyMap after choosing one minimap owner." end
        viewModel.message=failure or message;viewModel.editing=state.editing;viewModel.active=state.active;viewModel.enabled=enabled
        return viewModel
    end
    view=screen.Create(parent,{
        GetModel=Model,settings=function() host.OpenSettings() end,
        edit=function() Result(runtime.SetEditing(not status.editing)) end,
        enabled=ToggleEnabled,layout=function() Result(runtime.ResetLayout()) end,reset=function() Result(runtime.ResetAll()) end,
        classic=function() Result(runtime.ApplyPreset("Classic")) end,booty=function() Result(runtime.ApplyPreset("Booty")) end,
        compact=function() Result(runtime.ApplyPreset("Compact")) end,
        hidden=function() if status.editing then local ok,failure=runtime.SetEditing(false);if not ok then host.Print(failure) end end end,
    })
    return view
end
