local Geometry = {}
BootyMap.Services.Geometry = Geometry
function Geometry.Dimensions(options)
    local size = options.size
    if options.shape == "wide" then return size, math.floor(size * 2 / 3 + 0.5) end
    if options.shape == "tall" then return math.floor(size * 2 / 3 + 0.5), size end
    return size, size
end
function Geometry.Contains(shape, width, height, x, y, inset)
    if type(x) ~= "number" or type(y) ~= "number" or x - x ~= 0 or y - y ~= 0 then return false end
    inset = inset or 0
    if type(inset) ~= "number" or inset < 0 or inset - inset ~= 0 then return false end
    local hw, hh = width / 2 - inset, height / 2 - inset
    if hw <= 0 or hh <= 0 then return false end
    if shape == "circle" then return x * x / (hw * hw) + y * y / (hh * hh) <= 1 end
    if math.abs(x) > hw or math.abs(y) > hh then return false end
    if shape == "octagon" then return math.abs(x) + math.abs(y) <= math.sqrt(2) * math.min(hw, hh) end
    if shape == "rounded" then
        local radius = math.max(0, math.min(width, height) * 0.18 - inset)
        local dx, dy = math.max(0, math.abs(x) - (hw - radius)), math.max(0, math.abs(y) - (hh - radius))
        return dx * dx + dy * dy <= radius * radius
    end
    return math.abs(x) <= hw and math.abs(y) <= hh
end
function Geometry.Mask(shape)
    if shape == "circle" then return "Textures\\MinimapMask" end
    if shape == "rounded" or shape == "octagon" then return "Interface\\AddOns\\BootyLib\\Assets\\Minimap\\" .. shape .. ".tga" end
    return "Interface\\Buttons\\WHITE8X8"
end

function Geometry.ClampPosition(x, y, options, scaleRatio, width, height)
    local widthMap, heightMap = Geometry.Dimensions(options)
    local ratio = scaleRatio / 2
    local half, halfY = widthMap * ratio, heightMap * ratio
    x, y = math.max(half, math.min(width - half, x)), math.max(halfY, math.min(height - halfY, y))
    if options.snap then
        if x - half < 12 then x = half elseif width - x - half < 12 then x = width - half end
        if y - halfY < 12 then y = halfY elseif height - y - halfY < 12 then y = height - halfY end
    end
    return x, y
end
function Geometry.InformationSide(side, options, y, half, ratio, screenHeight)
    local required = (options.zoneFontSize + 12 + 2 * (options.informationFontSize + 6)) * ratio
    if side == "bottom" and y * ratio - half < required then return "top" end
    if side == "top" and screenHeight - y * ratio - half < required then return "bottom" end
    return side
end

function Geometry.PanelSize(count, options)
    local columns = math.min(count, options.buttonColumns)
    local rows, size, gap = math.ceil(count / columns), options.buttonSize, options.buttonSpacing
    return 12 + columns * size + (columns - 1) * gap, 12 + rows * size + (rows - 1) * gap, columns
end
function Geometry.PanelSide(side,x,y,half,halfY,pw,ph,screenW,screenH,gap)
    if side == "top" and y + halfY + gap + ph > screenH then return "bottom"
    elseif side == "bottom" and y - halfY - gap - ph < 0 then return "top"
    elseif side == "left" and x - half - 8 - pw < 0 then return "right"
    elseif side == "right" and x + half + 8 + pw > screenW then return "left" end
    return side
end
function Geometry.PanelPosition(side,x,y,half,halfY,pw,ph,screenW,screenH,gap)
    if side == "top" then y = y + halfY + gap + ph / 2
    elseif side == "bottom" then y = y - halfY - gap - ph / 2
    elseif side == "left" then x = x - half - 8 - pw / 2
    else x = x + half + 8 + pw / 2 end
    return math.max(pw / 2,math.min(screenW-pw/2,x)), math.max(ph/2,math.min(screenH-ph/2,y))
end
function Geometry.PanelSlot(index,columns,size,gap)
    local column,row=math.mod(index-1,columns),math.floor((index-1)/columns)
    return 6+column*(size+gap),-6-row*(size+gap)
end
function Geometry.InformationLayout(options,clockSide,coordsSide)
    local offset = options.zoneVisible and options.zoneFontSize + 12 or 4
    local clockOffset = clockSide == options.zonePosition and offset or 4
    local coordsOffset = coordsSide == options.zonePosition and offset or 4
    if options.clockVisible and coordsSide == clockSide then coordsOffset = coordsOffset + options.informationFontSize + 6 end
    return clockOffset,coordsOffset
end
function Geometry.InformationGap(options,clockSide,coordsSide,clockOffset,coordsOffset,side,ratio)
    local extent=0
    if options.clockVisible and clockSide == side then extent=clockOffset+options.informationFontSize+4 end
    if options.coordsVisible and coordsSide == side then extent=math.max(extent,coordsOffset+options.informationFontSize+4) end
    return math.max(8,extent*ratio+6)
end
