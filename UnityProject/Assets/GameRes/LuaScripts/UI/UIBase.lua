local ResHolder = require("Tools.ResHolder")

local ctor = function(self)
    --print("dont starve class!!!!")
    self.uiPath = nil
    self.layer = "Panel" --Panel Tip GameScene
    self.root = nil
    --UI prefab 本身的 loader，由 UIMgr 赋值和释放
    self.rootLoader = nil
    --这个 UI（包括它的子 widget）加载的图标等资源，UI 关闭时统一释放
    self.res = ResHolder()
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

--加载资源，生命周期跟随这个 UI
function UIBase:LoadAsset(path)
    return self.res:LoadAsset(path)
end

function UIBase:LoadSprite(path)
    return self.res:LoadSprite(path)
end

function UIBase:LoadSpriteFromAtlas(atlasPath, spriteName)
    return self.res:LoadSpriteFromAtlas(atlasPath, spriteName)
end

--virtual
function UIBase:OnClosed()

end

--UIMgr 在 root 销毁后调用，释放这个 UI 持有的全部资源
function UIBase:ReleaseRes()
    self.res:ReleaseAll()
    if self.rootLoader ~= nil then
        self.rootLoader:Release()
        self.rootLoader = nil
    end
end

function UIBase:ShowUI(isShow)
    --local isShow = isShow ~= nil and isShow or true
    self.root:SetActive(isShow)
end

function UIBase:Close()
    Main.uiMgr:Close();
end

return UIBase
