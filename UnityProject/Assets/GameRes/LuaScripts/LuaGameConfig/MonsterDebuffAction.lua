local data = {
    [1] = {
        ['id'] = 1,
        ['debuffActionName'] = '易伤',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.MonsterBuffAction.MonsterBuffAction_Vulnerable',
    },
    [2] = {
        ['id'] = 2,
        ['debuffActionName'] = '易伤颜色特效',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.CommonBuffAction.CommonBuffAction_ColorTintSetter',
        ['params'] = {color = {r = 0.8, g = 0.5, b = 0.5}},
    },
    [3] = {
        ['id'] = 3,
        ['debuffActionName'] = '减速',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.MonsterBuffAction.MonsterBuffAction_AttrMuller',
        ['params'] = {factor = 0.5, attrName = "speed"},
    },
    [4] = {
        ['id'] = 4,
        ['debuffActionName'] = '减速颜色特效',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.CommonBuffAction.CommonBuffAction_ColorTintSetter',
        ['params'] = {color = {r = 0.3, g = 0.5, b = 0.9}},
    },
}
return data