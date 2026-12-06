local data = {
    [1] = {
        ['id'] = 1,
        ['debuffActionName'] = '持续扣血',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffAction_Gas',
        ['params'] = {damageInterval = 1, damage = 4},
    },
    [2] = {
        ['id'] = 2,
        ['debuffActionName'] = '改绿颜色',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffAction_SetPlayerColor',
        ['params'] = {r = 0.1, g = 1, b = 0},
    },
    [3] = {
        ['id'] = 3,
        ['debuffActionName'] = '减速',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffAction_ModifyAttribute',
        ['params'] = {attrName = "MoveSpeed", operator = "mul", val = "0.6"},
    },
    [4] = {
        ['id'] = 4,
        ['debuffActionName'] = '改蓝颜色',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffAction_SetPlayerColor',
        ['params'] = {r = 0, g = 0.2, b = 1},
    },
    [5] = {
        ['id'] = 5,
        ['debuffActionName'] = '增加易伤',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffAction_AddBuffTag',
        ['params'] = {tag = "Vulnerable"},
    },
    [6] = {
        ['id'] = 6,
        ['debuffActionName'] = '改红颜色',
        ['debuffActionClassPath'] = 'Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffAction_SetPlayerColor',
        ['params'] = {r = 1, g = 0.2, b = 0},
    },
}
return data