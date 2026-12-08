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
    --root 上的 UIWidgetTable 缓存，见 GetWidgetTable
    self.widgetTable = nil
    self.widgetTableRoot = nil
    local LuaDelegateClass = require("Tools.LuaDelegate")
    self.onUILoaded = LuaDelegateClass(self, self.OnInit)
end

local UIBase = Class(ctor)

--virtual
function UIBase:OnInit()
    print(self.uiPath)
end

--取 root 上的控件表（UIWidgetTable），没挂返回 nil。结果缓存，root 变化时重新取。
function UIBase:GetWidgetTable()
    if self.widgetTableRoot ~= self.root then
        self.widgetTableRoot = self.root
        self.widgetTable = nil
        if self.root ~= nil and not CS.LuaUtils.IsNull(self.root) then
            local has, table = self.root:TryGetComponent(typeof(CS.UIWidgetTable))
            if has then
                self.widgetTable = table
            end
        end
    end
    return self.widgetTable
end

--按 key 找子节点的 GameObject：
--  1. 先查预制体上 UIWidgetTable 记录的 key → 节点（Inspector「自动收集」或手动填）；
--  2. 查不到再退回 transform:Find(路径)，兼容还没收集过的预制体和 "a/b/c" 这种路径写法。
--找不到返回 nil。
function UIBase:FindWidgetGameObject(key)
    local widgetTable = self:GetWidgetTable()
    if widgetTable ~= nil then
        local gobj = widgetTable:Get(key)
        if not CS.LuaUtils.IsNull(gobj) then
            return gobj
        end
    end

    local trans = self.root.transform:Find(key)
    if CS.LuaUtils.IsNull(trans) then
        return nil
    end
    return trans.gameObject
end

--componentType 为空时返回 Transform（保持旧用法），否则返回该组件。找不到节点直接报错。
function UIBase:GetWidget(widgetName, componentType)
    local gobj = self:FindWidgetGameObject(widgetName)
    if gobj == nil then
        error(tostring(self.uiPath) .. " widget [" .. tostring(widgetName) .. "] is null!!!!!")
        return nil
    end

    if componentType == nil then
        return gobj.transform
    end

    local comp = gobj:GetComponent(componentType)
    if CS.LuaUtils.IsNull(comp) then
        error(tostring(self.uiPath) .. " widget [" .. tostring(widgetName) .. "] has no component " .. tostring(componentType))
        return nil
    end
    return comp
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
