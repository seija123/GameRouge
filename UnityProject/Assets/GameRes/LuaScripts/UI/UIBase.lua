local ctor = function(self)
    --print("dont starve class!!!!")
    self.uiPath = nil
    self.layer = "Panel" --Panel Tip GameScene
    self.root = nil
    local LuaDelegateClass = require("Tools.LuaDelegate")
    self.onUILoaded = LuaDelegateClass(self, self.OnInit)
end

local UIBase = Class(ctor)

--virtual
function UIBase:OnInit()
    print(self.uiPath)
end

function UIBase:GetWidget(widgetName, componentType)
    if componentType == nil then
        return self.root.transform:Find(widgetName)
    end
    local gobj = self.root.transform:Find(widgetName)
    if CS.LuaUtils.IsNull(gobj) then
        error(widgetName .. "is null!!!!!")
        return nil
    end

    return gobj:GetComponent(componentType)
end

--virtual
function UIBase:OnClosed()
    
end

function UIBase:ShowUI(isShow)
    --local isShow = isShow ~= nil and isShow or true
    self.root:SetActive(isShow)
end

function UIBase:Close()
    Main.uiMgr:Close();
end

return UIBase