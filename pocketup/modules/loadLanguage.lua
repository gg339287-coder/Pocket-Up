-- Loads the selected language dictionary. Safe against missing/invalid files.
local function loadLanguage()
    local selected = funsP['получить сохранение']('selectLanguage')
    if selected == nil or selected == '[]' or selected == '' then
        selected = 'Русский'
    end

    local files = {
        English = 'eng',
        ['Русский'] = 'ru'
    }
    local fileName = files[selected] or 'ru'
    local filePath = system.pathForFile("pocketup/languages/" .. fileName .. ".json")
    local file = io.open(filePath, "r")
    if not file then
        print("Frostbyte: language file could not be opened: " .. tostring(filePath))
        return {}
    end

    local content = file:read("*a")
    file:close()

    local ok, words = pcall(function()
        return plugins.json.decode(content)
    end)
    if not ok or type(words) ~= "table" then
        print("Frostbyte: invalid language JSON for " .. tostring(selected))
        return {}
    end
    return words
end

return loadLanguage