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

    local OnUIResLoaded = function(uiObj)
        --uiObj = CS.UnityEngine.GameObject.Instantiate(uiObj)
        uiObj.transform:SetParent(self.layers[ui.layer])

        ui.root = uiObj
        ui.root.transform.anchorMax = CS.UnityEngine.Vector2.one;
        ui.root.transform.anchoredPosition = CS.UnityEngine.Vector2.zero;
        ui.root.transform.sizeDelta = CS.UnityEngine.Vector2.zero;
        ui.root.transform.localScale = CS.UnityEngine.Vector3.one
        ui.root.transform.localPosition = CS.UnityEngine.Vector2.zero;
        
        ui.onUILoaded:Invoke()
    end
    --因为都已经使用pc了，这样的加载资源方式好像不太合适，一般还是整两个，一个同步加载，一个异步加载。。。
    CS.ResManager.Instance:LoadAssetForXLua(ui.uiPath, OnUIResLoaded)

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
    
    self.allUI[uiLuaPath] = nil
end

function uiMgr:GetUI(uiLuaPath)
    return self.allUI[uiLuaPath]
end

return uiMgr