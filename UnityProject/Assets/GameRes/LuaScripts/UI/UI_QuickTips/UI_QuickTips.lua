local UIBase = require("UI.UIBase")

local function ctor(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/QuickTips/UI_QuickTips.prefab"
    self.layer = "Tip"

    self.allTipsWidget = {}
    self.currentIndex = 1

end

local UI_QuickTips = Class(UIBase, ctor)

function UI_QuickTips:OnInit()
    local verticalPanel = self.root.transform:Find("verticalPanel") 
    for i = 0, 2 do
        local tipsWidget = verticalPanel:GetChild(i)
        table.insert(self.allTipsWidget, tipsWidget)
    end
end

function UI_QuickTips:ShowTips(content)
    self.currentIndex = self.currentIndex + 1
    if self.currentIndex > 3 then
        self.currentIndex = 1
    end

    local widget = self.allTipsWidget[self.currentIndex]
    --widget.gameObject:SetActive(false)
    widget:SetAsLastSibling()
    widget.gameObject:SetActive(true)
    widget:Find("content_Text"):GetComponent("Text").text = content
    --因为游戏暂停的方式是通过timeScale = 0来暂停的。。。我嘞个豆芽，所以动画不会播放的，动效不是都没了吗。。。这咋办呢。。。
    --可以不暂停因为进商店以后怪物都清掉了！
    widget:GetComponent("Animation"):Play();
    

end

return UI_QuickTips