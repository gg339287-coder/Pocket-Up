-- Frostbyte Engine: responsive redesigned home screen.
-- Navigation and project-opening logic remain compatible with Pocket Up.

local function decodeString(encoded)
    local decoded = ""
    for _, v in ipairs(encoded) do
        decoded = decoded .. string.char(v)
    end
    return decoded
end

function scene_menu()
    local groupScene = display.newGroup()
    app.scene = "menu"
    app.scenes[app.scene] = {groupScene}

    local topBarArray = topBar(groupScene, "Frostbyte Engine", nil, nil, nil)
    topBarArray[4].alpha = 0

    local scrollItems = plugins.widget.newScrollView({
        width = display.contentWidth,
        height = display.contentHeight - topBarArray[1].height,
        horizontalScrollDisabled = true,
        isBounceEnabled = true,
        hideBackground = true,
    })
    scrollItems.x = CENTER_X
    scrollItems.anchorY = 0
    scrollItems.y = topBarArray[1].y + topBarArray[1].height
    groupScene:insert(scrollItems)

    local width = display.contentWidth
    local left = CENTER_X - width/2 + 20
    local cardWidth = width - 40
    local titleSize = math.max(app.fontSize1, 23)
    local bodySize = math.max(app.fontSize2, 17)
    local y = topBarArray[1].height/2 + 34
    local gap = 16

    local function addText(parent, value, x, yy, size, color, maxWidth)
        local item = display.newText({
            text = value,
            x = x,
            y = yy,
            width = maxWidth,
            fontSize = size,
            align = "left"
        })
        item.anchorX = 0
        item:setFillColor(color[1], color[2], color[3])
        parent:insert(item)
        return item
    end

    local function addCard(x, yy, w, h, color)
        local card = display.newRoundedRect(x, yy, w, h, 18)
        card:setFillColor(color[1], color[2], color[3])
        card.strokeWidth = 1
        card:setStrokeColor(48/255, 67/255, 88/255)
        scrollItems:insert(card)
        return card
    end

    local function openRecentProject(projectId, projectName)
        local scenesData = plugins.json.decode(funsP["получить сохранение"](projectId .. "/scenes"))
        if scenesData == nil or scenesData[1] == nil then
            funsP["вызвать уведомление"]("Не удалось открыть последний проект")
            return
        end
        isBackScene = "back"
        display.remove(app.scenes[app.scene][1])
        app.idProject = projectId
        app.nmProject = projectName
        scene_objects(projectId .. "/scene_" .. scenesData[1][2] .. "/objects", projectName, scenesData[1])
    end

    local lastProjectRaw = funsP["получить сохранение"]("lastProject")
    local recentProjectName, recentProjectId = "", "0"
    if lastProjectRaw ~= "[]" and lastProjectRaw ~= nil then
        local ok, recent = pcall(function() return require("json").decode(lastProjectRaw) end)
        if ok and type(recent) == "table" then
            recentProjectName = recent.name or ""
            recentProjectId = recent.id or "0"
        end
    end

    -- Welcome panel
    local heroHeight = width/2.55
    local hero = addCard(CENTER_X, y + heroHeight/2, cardWidth, heroHeight, {17/255, 29/255, 44/255})
    local accent = display.newRoundedRect(left + 5, y + 24, 5, heroHeight - 48, 3)
    accent.anchorY = 0
    accent:setFillColor(56/255, 132/255, 196/255)
    scrollItems:insert(accent)
    addText(scrollItems, "РАБОЧЕЕ ПРОСТРАНСТВО", left + 24, y + 34, bodySize, {112/255, 174/255, 224/255}, cardWidth - 48)
    addText(scrollItems, "Создавай свои игры", left + 24, y + 82, titleSize*1.35, {245/255, 248/255, 252/255}, cardWidth - 48)
    addText(scrollItems, "Сцены, объекты и визуальное программирование — в одном месте.", left + 24, y + 128, bodySize, {177/255, 192/255, 208/255}, cardWidth - 56)
    y = y + heroHeight + gap

    -- Continue project
    if recentProjectName ~= "" then
        local continueHeight = width/3.5
        local continueCard = addCard(CENTER_X, y + continueHeight/2, cardWidth, continueHeight, {25/255, 43/255, 62/255})
        addText(scrollItems, "ПРОДОЛЖИТЬ", left + 20, y + 25, bodySize, {112/255, 174/255, 224/255}, cardWidth - 40)
        addText(scrollItems, recentProjectName, left + 20, y + continueHeight/2 + 7, titleSize, {245/255, 248/255, 252/255}, cardWidth - 92)
        local arrow = display.newText("›", left + cardWidth - 35, y + continueHeight/2 + 3, nil, titleSize*1.7)
        arrow:setFillColor(112/255, 174/255, 224/255)
        scrollItems:insert(arrow)
        continueCard:addEventListener("touch", function(event)
            if event.phase == "began" then
                display.getCurrentStage():setFocus(event.target, event.id)
                event.target:setFillColor(34/255, 57/255, 81/255)
            elseif event.phase == "moved" then
                if math.abs(event.y-event.yStart) > 12 then
                    scrollItems:takeFocus(event)
                end
            elseif event.phase == "ended" then
                display.getCurrentStage():setFocus(event.target, nil)
                event.target:setFillColor(25/255, 43/255, 62/255)
                if math.abs(event.y-event.yStart) < 18 then
                    openRecentProject(recentProjectId, recentProjectName)
                end
            end
            return true
        end)
        y = y + continueHeight + gap
    end

    addText(scrollItems, "БИБЛИОТЕКА", left + 4, y + 8, bodySize, {132/255, 151/255, 171/255}, cardWidth)
    y = y + 34

    local function addNavigationCard(title, subtitle, symbol, height, callback, featured)
        local card = addCard(CENTER_X, y + height/2, cardWidth, height,
            featured and {31/255, 65/255, 94/255} or {22/255, 35/255, 51/255})
        local iconBack = display.newRoundedRect(left + 36, y + height/2, height/1.65, height/1.65, 13)
        iconBack:setFillColor(featured and 56/255 or 36/255, featured and 132/255 or 55/255, featured and 196/255 or 78/255)
        scrollItems:insert(iconBack)
        local iconText = display.newText(symbol, iconBack.x, iconBack.y, nil, titleSize*1.1)
        iconText:setFillColor(1, 1, 1)
        scrollItems:insert(iconText)
        addText(scrollItems, title, left + 76, y + height/2 - 9, titleSize, {245/255, 248/255, 252/255}, cardWidth - 120)
        addText(scrollItems, subtitle, left + 76, y + height/2 + 20, bodySize, {164/255, 181/255, 199/255}, cardWidth - 120)
        local arrow = display.newText("›", left + cardWidth - 25, y + height/2, nil, titleSize*1.5)
        arrow:setFillColor(132/255, 164/255, 194/255)
        scrollItems:insert(arrow)
        card:addEventListener("touch", function(event)
            if event.phase == "began" then
                display.getCurrentStage():setFocus(event.target, event.id)
                event.target:setFillColor(38/255, 57/255, 78/255)
            elseif event.phase == "moved" then
                if math.abs(event.y-event.yStart) > 12 then
                    scrollItems:takeFocus(event)
                end
            elseif event.phase == "ended" then
                display.getCurrentStage():setFocus(event.target, nil)
                event.target:setFillColor(featured and 31/255 or 22/255, featured and 65/255 or 35/255, featured and 94/255 or 51/255)
                if math.abs(event.y-event.yStart) < 18 then callback() end
            end
            return true
        end)
        y = y + height + 12
    end

    addNavigationCard(app.words[661], "Открыть, создать и упорядочить игры", "▦", width/3.65, function()
        isBackScene = "back"
        display.remove(app.scenes[app.scene][1])
        scene_projects()
    end, true)

    addNavigationCard("Настройки", "Параметры редактора и проектов", "⚙", width/3.65, function()
        isBackScene = "back"
        display.remove(app.scenes[app.scene][1])
        scene_settings()
    end, false)

    local footer = display.newText("FROSTBYTE STUDIOS  •  GAME CREATION", CENTER_X, y + 22, nil, bodySize*0.85)
    footer:setFillColor(95/255, 113/255, 132/255)
    scrollItems:insert(footer)
    scrollItems:setScrollHeight(y + 72)
end
