local ctor = function(self, widget)
    self.widget = widget
    self.content_Text = self.widget:Find("content_Text"):GetComponent("Text")
    self.animation = self.widget:GetComponent("Aniamtion")
end

local TipsWidget = Class(ctor)

function TipsWidget:ShowContent(content)
    self.content_Text.text = content
    self.animation:Play()
end

return TipsWidget