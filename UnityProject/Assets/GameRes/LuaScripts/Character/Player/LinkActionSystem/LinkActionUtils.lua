local LinkActionUtils = {
    
}

function LinkActionUtils:GetConditionDesc(conditionType, param)
    if conditionType == 1 then
        return Main.localizationMgr:GetLocalizationText(199) .. tostring(param)--"击中怪物的血量大于" .. tostring(param)
    elseif conditionType == 2 then  -- 是否暴击
        return Main.localizationMgr:GetLocalizationText(200)--"造成暴击"
    elseif conditionType == 3 then  -- 是否击杀
        return Main.localizationMgr:GetLocalizationText(201)--"造成击杀"
    elseif conditionType == 4 then  -- 概率触发
        return string.format(Main.localizationMgr:GetLocalizationText(202), tostring(param))  --"击中后，有" .. tostring(param) .. "的概率触发"
    elseif conditionType == 5 then  -- 定时触发， 在别的地方处理了,不走ontrigger，这里直接返回false
        return Main.localizationMgr:GetLocalizationText(203)--"定时触发"
    elseif conditionType == 6 then  -- 怪物死亡并且还有概率
        return string.format(Main.localizationMgr:GetLocalizationText(204), tostring(param))--"击杀后，有" .. tostring(param) .. "的概率触发"
    elseif conditionType == 8 then
        return "击杀" .. tostring(param) .. "个怪物后触发"
    elseif conditionType == 7 then  -- 受击触发
        return Main.localizationMgr:GetLocalizationText(205)--"受到攻击时触发"
    end
    return Main.localizationMgr:GetLocalizationText(206)--"击中触发"
end

return LinkActionUtils