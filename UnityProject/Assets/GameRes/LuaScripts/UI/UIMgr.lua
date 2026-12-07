local uiMgr = {
    allUI = {},
    uiRoot = nil,
}

function uiMgr:Init()
    self:InitUIRoot()
end

function uiMgr:InitUIRoot()
    local uiObj = CS.UnityEngine.Resources.Load("UIRoot")
    self.uiRoot = CS.UnityEngine.GameObject.Instantiate(uiObj)

    self.layers = {
        ["GameScene"] = self.uiRoot.transform:Find("GameScene"),
        ["Panel"] = self.uiRoot.transform:Find("Panel"),
        ["Tip"] = self.uiRoot.transform:Find("Tip")
    }
end

function uiMgr:OpenUI(uiLuaPath)
    --print("uiMgr:OpenUI" .. uiLuaPath)
    if self.allUI[uiLuaPath] ~= nil then
        self.allUI[uiLuaPath]:ShowUI(true)
        return self.allUI[uiLuaPath]
    end

    local uiClass = require(uiLuaPath)
    local ui = uiClass()
    self.allUI[uiLuaPath] = ui

    --UI prefab 的 loader 交给 ui 持有，CloseUI 时释放。
    --这里保持同步加载：调用方拿到返回值后会直接用 ui.root。
    local loader = CS.ResManager.Instance:LoadAsset(ui.uiPath)
    ui.rootLoader = loader
    if CS.LuaUtils.IsNull(loader.Asset) then
        CS.UnityEngine.Debug.LogError("[uiMgr:OpenUI] load ui prefab failed: " .. tostring(ui.uiPath))
        self.allUI[uiLuaPath] = nil
        ui:ReleaseRes()
        return nil
    end

    local uiObj = CS.UnityEngine.GameObject.Instantiate(loader.Asset)
    uiObj.transform:SetParent(self.uiRoot.transform)
    local canvas = UnityUtils.CreateOrGetComponent(uiObj, typeof(CS.UnityEngine.Canvas));
    canvas.worldCamera = Main.GloalGameObjectManager.UICamera:GetComponent(typeof(CS.UnityEngine.Camera));

    ui.root = uiObj;
    ui.root.transform.anchorMax = CS.UnityEngine.Vector2.one;
    ui.root.transform.anchoredPosition = CS.UnityEngine.Vector2.zero;
    ui.root.transform.sizeDelta = CS.UnityEngine.Vector2.zero;
    ui.root.transform.localScale = CS.UnityEngine.Vector3.one
    ui.root.transform.localPosition = CS.UnityEngine.Vector2.zero;

    ui.onUILoaded:Invoke()
    return ui
end

function uiMgr:CloseUI(uiLuaPath)
    print("uiMgr:CloseUI" .. uiLuaPath)
    --print(self.allUI)
    if self.allUI[uiLuaPath] == nil then
        CS.UnityEngine.Debug.LogError(uiLuaPath .. " is not opened!!!")
        return
    end
    local ui = self.allUI[uiLuaPath]
    print("[uiMgr:CloseUI] Close" .. uiLuaPath .. ui.uiPath)
    ui:OnClosed()
    if ui.root and not CS.LuaUtils.IsNull(ui.root) then
        CS.UnityEngine.GameObject.Destroy(ui.root)
    end
    --root 销毁后再释放这个 UI 持有的资源（prefab、图标等）
    ui:ReleaseRes()

    self.allUI[uiLuaPath] = nil
end

function uiMgr:GetUI(uiLuaPath)
    return self.allUI[uiLuaPath]
end

return uiMgr
