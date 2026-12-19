-- Frostbyte Engine navigation bar.
-- Callback behavior is intentionally kept compatible with the original editor.

funBack = nil
local function funBackListener(event)
    if ((event.keyName=="back" or event.keyName=="deleteBack" or event.keyName=="escape") and funBack~=nil and event.phase=="up") then
        funBack[1]("systemBack")
        return true
    end
end
Runtime:addEventListener("key", funBackListener)

function topBar(group, idWord, onTouchMenu, onTouchCheck, onTouchBack, isHorizontal)
    if onTouchBack ~= nil then
        funBack = onTouchBack
    else
        funBack = nil
    end

    local cx, cy = CENTER_X, CENTER_Y
    local contentW = display.contentWidth
    local contentH = display.contentHeight
    if isHorizontal then
        cx, cy = CENTER_Y, CENTER_X
        contentW, contentH = display.contentHeight, display.contentWidth
    end

    -- Anchor the toolbar to the actual top edge, not to a square based on screen width.
    -- The old contentW/2 calculation left a large blank strip on tall phones.
    local barHeight = math.max(contentW/7.2, 52)
    local topY = cy-contentH/2
    local barCenterY = topY+(barHeight+12)/2
    local rectTopBar = display.newRoundedRect(cx, topY, contentW, barHeight+12, 0)
    rectTopBar.anchorY = 0
    rectTopBar:setFillColor(13/255, 22/255, 34/255)

    local accent = display.newRect(cx, rectTopBar.y+rectTopBar.height-2, contentW, 2)
    accent.anchorY = 0
    accent:setFillColor(56/255, 132/255, 196/255)

    local buttonBack = display.newRoundedRect(cx-contentW/2+barHeight/1.35, barCenterY, barHeight/1.55, barHeight/1.55, 12)
    buttonBack:setFillColor(31/255, 48/255, 67/255)
    buttonBack.isVisible = onTouchBack ~= nil
    local backGlyph = display.newText("‹", buttonBack.x, buttonBack.y-2, nil, barHeight*0.82)
    backGlyph:setFillColor(230/255, 239/255, 248/255)
    backGlyph.isVisible = onTouchBack ~= nil

    local buttonCheck = display.newRoundedRect(cx+contentW/2-barHeight*1.35, buttonBack.y, barHeight/1.55, barHeight/1.55, 12)
    buttonCheck:setFillColor(31/255, 48/255, 67/255)
    buttonCheck.isVisible = onTouchCheck ~= nil
    local checkGlyph = display.newText("✓", buttonCheck.x, buttonCheck.y, nil, barHeight*0.38)
    checkGlyph:setFillColor(230/255, 239/255, 248/255)
    checkGlyph.isVisible = onTouchCheck ~= nil

    local headerBar = display.newText({
        text = type(idWord)=="number" and app.words[idWord] or idWord,
        x = onTouchBack ~= nil and (buttonBack.x+buttonBack.width/2+12) or (cx-contentW/2+22),
        y = buttonBack.y,
        width = contentW-(onTouchBack ~= nil and barHeight*2.7 or barHeight*1.1),
        height = app.fontSize0*1.2,
        fontSize = app.fontSize1,
        align = "left"
    })
    headerBar.anchorX = 0
    headerBar:setFillColor(245/255, 248/255, 252/255)

    local buttonMenu = display.newRoundedRect(cx+contentW/2-barHeight/1.35, buttonBack.y, barHeight/1.55, barHeight/1.55, 12)
    buttonMenu:setFillColor(31/255, 48/255, 67/255)
    buttonMenu.isVisible = onTouchMenu ~= nil
    local menuGlyph = display.newText("···", buttonMenu.x, buttonMenu.y-4, nil, barHeight*0.36)
    menuGlyph:setFillColor(230/255, 239/255, 248/255)
    menuGlyph.isVisible = onTouchMenu ~= nil

    local function touchAction(event)
        if event.phase == "began" then
            display.getCurrentStage():setFocus(event.target, event.id)
            event.target.alpha = 0.72
        elseif event.phase == "moved" then
            event.target.alpha = 1
        elseif event.phase == "ended" then
            display.getCurrentStage():setFocus(event.target, nil)
            event.target.alpha = 1
            if event.target == buttonBack or event.target == backGlyph then
                if onTouchBack ~= nil then onTouchBack[1]() end
            elseif event.target == buttonCheck or event.target == checkGlyph then
                if onTouchCheck ~= nil then onTouchCheck[1]() end
            elseif event.target == buttonMenu or event.target == menuGlyph then
                if onTouchMenu ~= nil then onTouchMenu[1]() end
            end
        end
        return true
    end

    buttonBack:addEventListener("touch", touchAction)
    backGlyph:addEventListener("touch", touchAction)
    buttonCheck:addEventListener("touch", touchAction)
    checkGlyph:addEventListener("touch", touchAction)
    buttonMenu:addEventListener("touch", touchAction)
    menuGlyph:addEventListener("touch", touchAction)

    group:insert(rectTopBar)
    group:insert(accent)
    group:insert(buttonBack)
    group:insert(backGlyph)
    group:insert(headerBar)
    group:insert(buttonMenu)
    group:insert(menuGlyph)
    group:insert(buttonCheck)
    group:insert(checkGlyph)

    return {rectTopBar, buttonBack, headerBar, buttonMenu, buttonCheck}
end
