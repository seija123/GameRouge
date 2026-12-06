
--function GetPlayer()
--    return Main.gameModeManger.allGameMode["Gameing"].player
--end

--function GetMonsterSpawner()
--    return Main.gameModeManger.allGameMode["Gameing"].monsterSpawner
--end

--print(GetMonsterSpawner().monsterCount)

function PrintAllTimer()
    local tabT = require("Tools.TableUtility")
    print(tabT:ToString(Main.timerManager.allTimer))
end

function PrintAllPlayerLinkNode()
    local tabUtils = require("Tools.TableUtility")
    print(tabUtils:ToString(GetPlayer().linkActionNodeManager.linkActionNodes))
end

function RefreshShopProduct()
    Main.gameModeManger.allGameMode["Gameing"].shop:RandomProduct()
end

function PrintWarring(content)
    CS.UnityEngine.Debug.LogWarning(debug.traceback(content, 1))
end

function SpawnMonster(id)
    GetGamingMode().monsterSpawner:CreateMonsterByConfigID(id, CS.UnityEngine.Vector3(math.random(-15, 15), 0, math.random(-15, 15)))
end
-- GetPlayer().attribute:SetAttrVal("physicsDamage", -10000000000000)
function Wudi()
    GetPlayer().isInvicible = true
    GetPlayer().goldNum = 100000000
end

function TestSpawnMonster()
    for i = 1, 4 do
        SpawnMonster(1)
    end
end

function KillAllMonster()
    for key, value in pairs(GetGamingMode().monsterSpawner.allMonster) do
        value:Attacked(1000000000000000)
    end
end

function TestTimer()
    for i = 1, 10, 1 do
        Main.timerManager:AddTimer(nil, function()
            print(i)
        end, i * 0.1)
    end
    --Main.timerManager:CancelTimer()
end

--PrintTable(CS.UnityEngine.GameObject.Find("laser(Clone)"):GetComponent("BindLuaObj"):GetBindLuaObj())
function ShowAllMonsterContainer()
    PrintTable(GetGamingMode().monsterSpawner)
    PrintTable(GetGamingMode().allMonsterSpawnerMgr)
end

function TestShowTips()
    ShowTips("TestShowTips!!!!")
end

--6.4
function AddLinkNodeToPlayer(index, linkNodeConfigId)
    GetPlayer().linkActionNodeManager:AddNodeByConfigId(index, linkNodeConfigId)
end

function ShowLinkActionDamage(index)
    if index == nil then
        index = 1
    end
    GetPlayer().linkActionNodeManager:GetNode(index):DebugCurrentNodeDamage()
end

function ChaoWudi()
    GetPlayer().linkActionNodeManager:AddNodeByConfigId(1, 1.4)
    GetPlayer().linkActionNodeManager:AddNodeByConfigId(2, 2.4)
    GetPlayer().linkActionNodeManager:AddNodeByConfigId(3, 4.4)
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])
    GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[7])

    for i = 1, 10, 1 do
        GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[5])
    end

    for i = 1, 10, 1 do
        GetPlayer().playerItemsManager:AddItemByItemConfig(require("LuaGameConfig.item_data")[18])
    end
end

function PrintPlayerAllAttribute()
    GetPlayer().attribute:PrintAllAttribute()
end



--PrintTable(ClassTrackingTable)
--PrintTable(GetPlayer().linkActionNodeManager:GetNode(1).configData)
--configData

--require("Tools.UnityGameObjectLoader"):PrintPool()
--GetPlayer().characterAnimationController:PlayAttack()
--

--bug1，刷新boss的时间不对！√
--bug2，升级属性随机不出东西。√
--bug3, 追踪激光第四级伤害为0！！！暂时无法复现。。。 因为暴击伤害的公式为 damage = damage *（爆伤） 连锁并没有基础的爆伤率所以会导致结果直接变成0！！！ √
--问题3，参考土豆兄弟的boss刷新逻辑，是否停止其他怪物生成器的刷新，不然近战武器完全打不了boss。
--问题4，数值调整，boss属性过于高了，完全打不动。。。
--大眼怪的ai逻辑要调整一下，要是不是到处跑跑什么的。2.最好到达一定范围的时候直接转为一直追击会不会好点的？
--剧毒花的生成位置逻辑要修改一下，最好均匀的分布在场景内部什么的。
--冲刺技能可以的话最好能把碰撞体积取消了吧。
--bug4，关卡末尾清除怪物的时候。会触发bug卡住流程的恶性bug，这个在清理的时候增加是否死亡的判断。。。不知道可以解决吗。在所有删除逻辑的位置加了判断。概率好像少了很多。赶脚重复的删除有蛮多的.√
--再做一个boss！这个弹幕攻击多一点！。√
--这周把boss做完！√
--回去的时候打个包，找个朋友看看i3可以跑的动测试关卡吗！！！！至少稳定20帧就好了！！！打包出来笔记本跑160帧，应该没啥问题了！√
--还是想把生成点的逻辑改一下，一个基于场景生成的，而不是玩家位置！
--无尽挑战的时候整一种必定掉落大量金币还有血包的怪物。
--明天要把表填完！还是挺艰巨的！然后打一个包上传steam！！！


--今天把活下去关卡做完。制作思路是，只做两关，第一关给金币小鸡给特定的资源，然后看看能否在第二关存活，第二关时间巨长，
--然后刷的怪物越来越多，越来越强。第二关的回血道具很低，但是会固定刷新会爆回血道具的鸡。
--增加一个关卡可以修改爆率的表，可以给活下去关卡使用，每个级别的道具都可以爆出。√
--新增一个玩家减速buff的剧毒花。√ 
--新增玩家改色的buffAction √
--新增一个不会攻击的巡逻怪物，到处跑，一般会给好东西。需要玩家主动过去攻击。√
--数据统计的时候新增一个存活时间吧，把所有存活的时间累计下来。这样玩无尽活下去关卡的时候有区分的！
--第一关一定要有一把武器还有连锁这个太坑了，一会给他改掉，不然，给的道具太少了！表里面加一个布尔值吧！√

--剧毒花增加预警显示。。。√