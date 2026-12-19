-- Frostbyte Engine settings screen.
-- Existing Pocket Up preference storage is retained.

function scene_settings()
    local groupScene = display.newGroup()
    app.scene = "settings"
    app.scenes[app.scene] = {groupScene}

    local back = {function()
        display.remove(groupScene)
        scene_menu()
    end}
    local topBarArray = topBar(groupScene, "Настройки", nil, nil, back)

    local width = display.contentWidth
    local left = CENTER_X - width/2 + 20
    local cardWidth = width - 40
    local titleSize = math.max(app.fontSize1, 23)
    local bodySize = math.max(app.fontSize2, 17)
    local y = topBarArray[1].y + topBarArray[1].height + width/12

    local function label(value, x, yy, size, color, maxWidth)
        local object = display.newText({
            text = value,
            x = x,
            y = yy,
            width = maxWidth,
            fontSize = size,
            align = "left"
        })
        object.anchorX = 0
        object:setFillColor(color[1], color[2], color[3])
        groupScene:insert(object)
        return object
    end

    label("ПЕРСОНАЛИЗАЦИЯ", left + 4, y, bodySize, {112/255, 174/255, 224/255}, cardWidth)
    y = y + 34

    local cardHeight = math.max(width/2.25, 170)
    local card = display.newRoundedRect(CENTER_X, y + cardHeight/2, cardWidth, cardHeight, 18)
    card:setFillColor(20/255, 34/255, 50/255)
    card.strokeWidth = 1
    card:setStrokeColor(48/255, 67/255, 88/255)
    groupScene:insert(card)

    label("Сортировка проектов", left + 20, y + 34, titleSize, {245/255, 248/255, 252/255}, cardWidth - 40)
    label("Недавно открытые проекты будут выше в списке.", left + 20, y + 76, bodySize, {166/255, 183/255, 201/255}, cardWidth - 40)

    local enabled = funsP["прочитать сс сохранение"]("наличие сортировки проектов") == "true"
    local switchX = left + cardWidth - 48
    local switchY = y + cardHeight - 42
    local switchTrack = display.newRoundedRect(switchX, switchY, 54, 30, 15)
    switchTrack:setFillColor(enabled and 56/255 or 65/255, enabled and 132/255 or 78/255, enabled and 196/255 or 94/255)
    groupScene:insert(switchTrack)

    local switchKnob = display.newCircle(enabled and switchX + 12 or switchX - 12, switchY, 10)
    switchKnob:setFillColor(245/255, 248/255, 252/255)
    groupScene:insert(switchKnob)

    local stateText = display.newText(enabled and "Включено" or "Выключено", left + 20, switchY, nil, bodySize)
    stateText.anchorX = 0
    stateText:setFillColor(166/255, 183/255, 201/255)
    groupScene:insert(stateText)

    local function toggleSort()
        enabled = not enabled
        funsP["записать сс сохранение"]("наличие сортировки проектов", tostring(enabled))
        switchTrack:setFillColor(enabled and 56/255 or 65/255, enabled and 132/255 or 78/255, enabled and 196/255 or 94/255)
        switchKnob.x = enabled and switchX + 12 or switchX - 12
        stateText.text = enabled and "Включено" or "Выключено"
    end
    switchTrack:addEventListener("tap", function() toggleSort(); return true end)
    switchKnob:addEventListener("tap", function() toggleSort(); return true end)
    card:addEventListener("tap", function(event)
        if math.abs(event.x - switchX) < 70 then toggleSort() end
        return true
    end)

    y = y + cardHeight + width/7
    label("О ДВИЖКЕ", left + 4, y, bodySize, {112/255, 174/255, 224/255}, cardWidth)
    y = y + 34

    local aboutHeight = math.max(width/3, 130)
    local about = display.newRoundedRect(CENTER_X, y + aboutHeight/2, cardWidth, aboutHeight, 18)
    about:setFillColor(20/255, 34/255, 50/255)
    about.strokeWidth = 1
    about:setStrokeColor(48/255, 67/255, 88/255)
    groupScene:insert(about)
    label("Frostbyte Engine", left + 20, y + 34, titleSize, {245/255, 248/255, 252/255}, cardWidth - 40)
    label("Редактор игр от Frostbyte Studios", left + 20, y + 72, bodySize, {166/255, 183/255, 201/255}, cardWidth - 40)
    label("Основа: Pocket Up • Версия интерфейса 1.0", left + 20, y + 102, bodySize*0.9, {115/255, 135/255, 156/255}, cardWidth - 40)
end
