-- Frostbyte Engine settings screen.
-- This screen only exposes settings already supported by the original project.

function scene_settings()
    local groupScene = display.newGroup()
    app.scene = "settings"
    app.scenes[app.scene] = {groupScene}

    local back = {}
    back[1] = function ()
        display.remove(groupScene)
        scene_menu()
    end

    local topBarArray = topBar(groupScene, "Настройки", nil, nil, back)

    local function makeLabel(value, x, y, width, size)
        local label = display.newText({
            text = value,
            x = x,
            y = y,
            width = width,
            fontSize = size or app.fontSize1,
            align = "left"
        })
        label.anchorX = 0
        label:setFillColor(238/255, 243/255, 248/255)
        groupScene:insert(label)
        return label
    end

    local y = topBarArray[1].y + topBarArray[1].height + display.contentWidth/7
    local card = display.newRoundedRect(CENTER_X, y + display.contentWidth/7, display.contentWidth - 32, display.contentWidth/2.8, 16)
    card:setFillColor(22/255, 33/255, 48/255)
    groupScene:insert(card)

    makeLabel("Сортировка проектов", 28, y, display.contentWidth - 56, app.fontSize1)
    local description = display.newText({
        text = "Сначала показывать недавно открытые проекты",
        x = 28,
        y = y + display.contentWidth/9,
        width = display.contentWidth - 56,
        fontSize = app.fontSize2,
        align = "left"
    })
    description.anchorX = 0
    description:setFillColor(170/255, 185/255, 202/255)
    groupScene:insert(description)

    local enabled = funsP["прочитать сс сохранение"]("наличие сортировки проектов") == "true"
    local stateText = display.newText({
        text = enabled and "Включена" or "Выключена",
        x = display.contentWidth - 92,
        y = y + display.contentWidth/4.5,
        fontSize = app.fontSize2,
        align = "right"
    })
    stateText.anchorX = 1
    stateText:setFillColor(170/255, 205/255, 235/255)
    groupScene:insert(stateText)

    local toggle = display.newRoundedRect(CENTER_X, y + display.contentWidth/4.5, display.contentWidth - 56, display.contentWidth/10, 12)
    toggle:setFillColor(38/255, 61/255, 86/255)
    toggle.alpha = 0.01
    toggle.isHitTestable = true
    toggle:addEventListener("tap", function ()
        enabled = not enabled
        funsP["записать сс сохранение"]("наличие сортировки проектов", tostring(enabled))
        stateText.text = enabled and "Включена" or "Выключена"
        return true
    end)
    groupScene:insert(toggle)

    local note = display.newText({
        text = "Изменение применяется при следующем открытии списка проектов.",
        x = CENTER_X,
        y = card.y + card.height/2 + display.contentWidth/10,
        width = display.contentWidth - 48,
        fontSize = app.fontSize2,
        align = "center"
    })
    note:setFillColor(145/255, 160/255, 178/255)
    groupScene:insert(note)
end
