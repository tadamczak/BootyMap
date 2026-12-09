local Map=BootyMap
local Composition={}
Map.Core.Composition=Composition
function Composition.Configure()
    local native=Map.Adapters.NativeMinimap
    local minimap=Map.Features.Minimap.Controller
    local information=Map.Features.Information.Controller
    local hover=Map.Features.Hover.Controller
    local buttons=Map.Features.AddonButtons.Controller
    minimap.Configure({native=native,information=information,hover=hover,buttons=buttons,
        compatibility=Map.Adapters.Compatibility,decoration=Map.Features.Minimap.DecorationScreen,
        screen=Map.Features.Minimap.Screen,configuration=Map.Services.Configuration})
    native.Configure({state=minimap.GetState(),maskChanged=Map.Adapters.Compatibility.SetMaskOwned,failure=minimap.Fail,hoverEnter=hover.Enter,hoverLeave=hover.Leave,dragFinished=minimap.DragFinished})
    Map.Features.Minimap.DecorationScreen.Configure({getParent=native.GetFrame,getSurfaceLayer=native.GetSurfaceLayer,
        getEditorLevel=native.GetEditorLevel,write=native.Must,hide=native.HideOwned,
        onDragStart=native.EditorDragStart,onDragStop=native.EditorDragStop,onHidden=native.EditorHidden})
    Map.Adapters.Compatibility.Configure({ownsGeometry=native.OwnsGeometry,failure=minimap.Fail,contains=Map.Services.Geometry.Contains})
    information.Configure({native={IsWorldMapOpen=native.IsWorldMapOpen,GetFrame=native.GetFrame,
        GetInformationBounds=native.GetInformationBounds,GetScaleRatio=native.GetScaleRatio,IsVisible=native.IsVisible,IsActive=native.IsActive},failure=minimap.Fail,service=Map.Services.Information,geometry=Map.Services.Geometry,screen=Map.Features.Information.Screen})
    buttons.Configure({native={ReleaseButtons=native.ReleaseButtons,HideOwned=native.HideOwned,Fail=native.Fail,
        HasButtonCollector=native.HasButtonCollector,IsButtonCandidate=native.IsButtonCandidate,VisitButtons=native.VisitButtons,
        IsButtonInPanel=native.IsButtonInPanel,ButtonName=native.ButtonName,ReleaseButton=native.ReleaseButton,
        DiscoverButtons=native.DiscoverButtons,FindButton=native.FindButton,GetPanelBounds=native.GetPanelBounds,PlaceButton=native.PlaceButton},state=minimap.GetState(),screen=Map.Features.AddonButtons.Screen,
        geometry=Map.Services.Geometry,informationGap=information.GetPanelGap,refresh=minimap.RefreshButtons,configuration=Map.Services.Configuration,ui=Map.UI.ComponentsAPI})
    hover.Configure({ui=Map.UI.ComponentsAPI,refresh=minimap.ApplyHover,initialAlpha=native.InitialHoverAlpha,animateAlpha=native.AnimateHoverAlpha,
        releaseAlpha=native.ReleaseHoverAlpha,bind=native.BindHover,force=native.DecorationForced,failure=minimap.Fail,
        isVisible=native.IsVisible,getParent=native.GetFrame,pauseInformation=information.SetHoverPaused,enableRows=information.SetHoverRows})
end
