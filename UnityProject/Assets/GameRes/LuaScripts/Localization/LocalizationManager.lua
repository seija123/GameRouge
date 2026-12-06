local localizationConfig = require("LuaGameConfig/localization")

local allLanguageType = {
    jtzw = "jtzw",
    english = "english",
}

local LocalizationManager = {
    currentLanguage = "jtzw"  --jtzw english
}

function LocalizationManager:Init()
    CS.LocalizationToText.onLocalizationToTextAwake = function (localToTextComp)
        local content = localizationConfig[localToTextComp.id][self.currentLanguage]
        if content == nil then
            PrintWarring("[".. tostring(localToTextComp.gameObject.name) .."]".."localToTextComp.id " .. tostring(localToTextComp.id) .. "is nil !!!!")
            return
        end
        localToTextComp:SetText(content)
    end

    local currentLanguage = CS.UnityEngine.PlayerPrefs.GetString("languageType") or "jtzw";
    self:SetCurrentLanguage(currentLanguage)
end

function LocalizationManager:ContainLanguageType(languageType)
    for key, value in pairs(allLanguageType) do
        if languageType == value then
            return true
        end
    end
    return false
end

--Main.localizationMgr:SetCurrentLanguage("jtzw")
--Main.localizationMgr:SetCurrentLanguage("english")
function LocalizationManager:SetCurrentLanguage(languageType)
    if not self:ContainLanguageType(languageType) then
        PrintWarring(tostring(languageType) .. " languageType is not Existed!!!")
        return
    end
    self.currentLanguage = languageType
    local localizationTexts = CS.LocalizationToText.localizationToTexts

    for i = 0, localizationTexts.Count - 1 do
        local content = localizationConfig[localizationTexts[i].id][self.currentLanguage]
        if content == nil then
            PrintWarring("[".. tostring(localizationTexts[i].gameObject.name) .."]".."localToTextComp.id " .. tostring(localizationTexts[i].id) .. "is nil !!!!")
            return
        end
        localizationTexts[i]:SetText(content)
    end
    CS.UnityEngine.PlayerPrefs.SetString("languageType", self.currentLanguage);
end

function LocalizationManager:GetLocalizationText(localizationId)
    if not localizationConfig[localizationId] then
        PrintWarring("[LocalizationManager:GetLocalizationText] localizationId " .. tostring(localizationId) .. "is not Existed !!!!")
        return ""
    end

    local content = localizationConfig[localizationId][self.currentLanguage]
    if content == nil then
        PrintWarring("[LocalizationManager:GetLocalizationText]self.currentLanguage " .. tostring(self.currentLanguage) .. "is not Existed !!!!")
        return ""
    end
    return tostring(content)
end

return LocalizationManager