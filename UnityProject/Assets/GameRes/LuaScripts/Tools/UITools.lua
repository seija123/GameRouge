local UITools = {}

function UITools.FindChildOrChildComponent(uiWidget, childPath, componentType)
    local childWidget = uiWidget.transform:Find(childPath)

    if componentType ~= nil then
        return childWidget:GetComponent(componentType)
    end
    return childWidget.gameObject
end

local levelFramePaths = {
    "Assets/GameRes/UI/Common/image/itemQualityFrame1.png",
    "Assets/GameRes/UI/Common/image/itemQualityGreen.png",
    "Assets/GameRes/UI/Common/image/itemQualityGolden.png",
    "Assets/GameRes/UI/Common/image/itemQualityFrame4.png"
}

function UITools.GetLevelFrameImagePath(level)
    return levelFramePaths[level]
end

return UITools