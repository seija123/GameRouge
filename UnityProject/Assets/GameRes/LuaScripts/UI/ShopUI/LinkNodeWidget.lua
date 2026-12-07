local UITools = require("Tools.UITools")

--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local function ctor(self, widget, index, res)
    assert(res ~= nil, "LinkNodeWidget: need a ResHolder (pass the owner ui.res)")
    self.res = res
    self.index = index
    self.widget = widget
    self.position = self.widget.transform.position
    self.isEmpty = true

    self.dragEnabled = true

    self.iconImage = UITools.FindChildOrChildComponent(self.widget, "icon_Image", "Image") 
    self.frameImage = self.widget:GetComponent("Image")

    self.onDragEnd = nil --luaDelegate
    self.draggableComp = self.widget:GetComponent("DraggableUIWidget")

    local dragTime = 0
    self.draggableComp.onStartDrag = function(eventData)
        dragTime = CS.UnityEngine.Time.time
        self.widget.transform:SetAsLastSibling()
    end

    self.draggableComp.onDragEnd = function(eventData)
        --禁了拖动，但是点击还是需要的！
        if not self.dragEnabled then
            if self.onClick ~= nil then
                self.onClick:Invoke(self)
            end
            return
        end

        --拖动时间不够长的话就算做点击这个
        if CS.UnityEngine.Time.time - dragTime < 0.2 then
            if self.onClick ~= nil then
                self.onClick:Invoke(self)
            end
            self.widget.transform.position = self.position
            dragTime = 0
            return
        end
        if self.onDragEnd then
            self.onDragEnd:Invoke(self, eventData)
        end
        self.widget.transform.position = self.position
        dragTime = 0
    end
end

local LinkNodeWidget = Class(ctor)

function LinkNodeWidget:UpdateNode(linkNode)
    self.linkNode = linkNode
    self.draggableComp.enabled = true
    self.iconImage.enabled = true
    self.iconImage.sprite = self.res:LoadSpriteFromAtlas(AllAtlasPath.LinkNode, linkNode.configData["icon"])
    self.frameImage.sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(linkNode.tier))
    self.isEmpty = false
end

function LinkNodeWidget:SetEmpty()
    self.draggableComp.enabled = false
    self.iconImage.enabled = false
    self.frameImage.sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(1))
    self.isEmpty = true
end

function LinkNodeWidget:SetDragEnabled(enabled)
    self.dragEnabled = enabled
    self.draggableComp.isCustomMove = not enabled
end

return LinkNodeWidget