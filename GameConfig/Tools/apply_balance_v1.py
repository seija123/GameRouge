# -*- coding: utf-8 -*-
"""
数值重做 v1 —— 直接修改 GameConfig 下的 Excel 源表（改前自动备份到 Backup_日期/）。
改完请运行 excel2lua.py 导出到 Unity。

设计目标
  难度曲线: 怪物成长改成"单公式": 每只怪线性成长(health/attackLevelModifier) ×
            每个难度一条平滑的波次倍率(HealthModifier/DifficultyModifyValue)。
            目标: 小兔第1波被打 20 下死, 第12波 6~8 下; 小怪 1~3 刀死; Boss 一刀 ≈ 玩家 25% 血。
  武器:     基础伤害每级 ≈ ×1.28, 属性系数逐级上升; 非暴击武器基础暴击 5%;
            价格统一 28/56/98/182 (盾 20/40/70/130); 每一级 DPS 必须单调递增。
  升级选项: 灵力=物理; 移速/攻速/伤害加成提到有感知的幅度; 血量加大。
  经验表:   exp(L) = 20 + 10L + 0.5L², 每波 2~3 级。
  道具价格: 按属性单价表自动定价, 带负面属性的打 6 折, 有品阶保底价。
"""
import os, shutil, datetime, math
import openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = os.path.dirname(HERE)
L_PATH = os.path.join(CFG, 'LevelData.xlsx')
W_PATH = os.path.join(CFG, 'Weapon.xlsx')


def backup():
    d = os.path.join(CFG, 'Backup_' + datetime.date.today().isoformat())
    os.makedirs(d, exist_ok=True)
    for p in (L_PATH, W_PATH):
        dst = os.path.join(d, os.path.basename(p))
        if not os.path.exists(dst):
            shutil.copy2(p, dst)
    print('备份到', d)


def header_index(ws):
    return {ws.cell(4, c).value: c for c in range(3, ws.max_column + 1) if ws.cell(4, c).value}


def rows_by_id(ws):
    out = {}
    for r in range(8, ws.max_row + 1):
        v = ws.cell(r, 3).value
        if v is None:
            continue
        out[str(v)] = r
    return out


def setv(ws, r, col, v):
    if isinstance(v, float):
        v = round(v, 4)
        if v.is_integer():
            v = int(v)
    ws.cell(r, col).value = v


changes = []


def log(sheet, key, field, old, new):
    if str(old) != str(new):
        changes.append('%-14s %-8s %-22s %10s -> %s' % (sheet, key, field, old, new))


# ======================= LevelData.xlsx =======================
def patch_monsters(ws):
    H = header_index(ws)
    R = rows_by_id(ws)
    # id: (damage, attackLevelModifier, health, healthLevelModifier)
    plan = {
        1:  (1.0, 0.60, 11, 6),      # 噩梦小兔  基础近战
        2:  (1.0, 0.45, 7, 4),       # 小鸡      群体
        3:  (1.5, 0.80, 9, 5),       # 大眼怪    远程
        4:  (1.0, 0.45, 30, 12),     # 毒气花    站桩, 真实伤害走百分比毒气 debuff
        5:  (2.0, 1.00, 12, 7),      # 冲刺兽    爆发
        6:  (8.0, 1.00, 2000, 120),  # 独眼巨人  终盘 Boss
        7:  (1.0, 0.60, 60, 6),      # Boss 召唤的小兔(高血)
        8:  (5.0, 0.60, 900, 60),    # 独眼巨人  中段 Boss
        9:  (1.0, 0.60, 15, 5),      # 召唤小兔
        10: (1.2, 0.40, 800, 60),    # 三头鸡    中段 Boss (注意: 蓄力弹是 damage×10, 见 ShotToPlayerState.lua:99)
        11: (4.0, 0.80, 3000, 200),  # 三头鸡2   终盘 Boss
        15: (1.0, 0.45, 30, 12),
        16: (5.0, 0.60, 700, 60),    # 独眼巨人  难度三多只版
        17: (1.0, 0.60, 40, 5),
        18: (1.0, 0.45, 80, 12),     # 毒气花精英
    }
    for mid, (dmg, dmod, hp, hmod) in plan.items():
        r = R[str(mid)]
        for field, v in (('damage', dmg), ('attackLevelModifier', dmod), ('health', hp), ('healthLevelModifier', hmod)):
            log('Monster', mid, field, ws.cell(r, H[field]).value, v)
            setv(ws, r, H[field], v)


def patch_waves(wb):
    # 每个难度: (起始血量倍率, 每波增量, 起始伤害倍率, 每波增量)
    curves = {
        'YaoGuaiForest':  (0.00, 0.05, 0.00, 0.07),
        'YaoGuaiForest2': (0.25, 0.05, 0.15, 0.07),
        'YaoGuaiForest3': (0.50, 0.06, 0.30, 0.08),
    }
    for name, (h0, dh, d0, dd) in curves.items():
        ws = wb[name]
        H = header_index(ws)
        for r in range(8, ws.max_row + 1):
            if ws.cell(r, 3).value is None:
                continue
            w = int(float(ws.cell(r, 3).value))
            hm, dm = round(h0 + dh * (w - 1), 2), round(d0 + dd * (w - 1), 2)
            log(name, w, 'HealthModifier', ws.cell(r, H['HealthModifier']).value, hm)
            log(name, w, 'DifficultyModifyValue', ws.cell(r, H['DifficultyModifyValue']).value, dm)
            setv(ws, r, H['HealthModifier'], hm)
            setv(ws, r, H['DifficultyModifyValue'], dm)
            # 关卡时长统一成数字
            lt = ws.cell(r, H['LevelTime']).value
            setv(ws, r, H['LevelTime'], float(lt))
            setv(ws, r, 3, w)
    # 难度一终盘 Boss 波给足时间
    ws = wb['YaoGuaiForest']
    H = header_index(ws)
    r = rows_by_id(ws)['12']
    log('YaoGuaiForest', 12, 'LevelTime', ws.cell(r, H['LevelTime']).value, 90)
    setv(ws, r, H['LevelTime'], 90)


# ======================= Weapon.xlsx =======================
def patch_weapons(ws):
    H = header_index(ws)
    R = rows_by_id(ws)
    COST = [28, 56, 98, 182]
    SHIELD_COST = [20, 40, 70, 130]
    # id: tier -> dict(字段=值)
    plan = {
        # 楼观剑: 暴击流, AoE 刀光
        1: dict(AttackSpeed=[0.9, 1.0, 1.1, 1.2], bulletCount=[1, 1, 1, 1], BaseDamage=[9, 12, 15, 19],
                damageRatios=['physicsDamage = 1', 'physicsDamage = 1.2', 'physicsDamage = 1.4', 'physicsDamage = 1.6'],
                criticalChance=[0.35, 0.4, 0.45, 0.5], criticalDamageFactor=[1.5, 1.7, 1.8, 2.0], cost=COST),
        # 封魔针: 多发穿透, 灵力
        2: dict(AttackSpeed=[1.8, 1.8, 1.8, 1.8], bulletCount=[3, 4, 5, 5], BaseDamage=[6, 8, 10, 13],
                damageRatios=['lingLiDamage = 0.5', 'lingLiDamage = 0.6', 'lingLiDamage = 0.7', 'lingLiDamage = 0.8'],
                criticalChance=[0.05] * 4, criticalDamageFactor=[1.5] * 4, cost=COST),
        # 炼丹炉: 激光, 高系数低基础, 吃灵力
        3: dict(AttackSpeed=[1.0, 1.1, 1.2, 1.3], bulletCount=[1, 1, 1, 1], BaseDamage=[8, 10, 13, 16],
                damageRatios=['lingLiDamage = 1.2, physicsDamage = 0.25', 'lingLiDamage = 1.5, physicsDamage = 0.25',
                              'lingLiDamage = 1.8, physicsDamage = 0.25', 'lingLiDamage = 2.2, physicsDamage = 0.25'],
                criticalChance=[0.05] * 4, criticalDamageFactor=[1.5] * 4, cost=COST),
        # 魔棒: 爆炸弹 AoE
        4: dict(AttackSpeed=[1.0, 1.1, 1.2, 1.3], bulletCount=[1, 1, 2, 2], BaseDamage=[10, 13, 16, 20],
                damageRatios=['lingLiDamage = 0.7', 'lingLiDamage = 0.8', 'lingLiDamage = 0.9', 'lingLiDamage = 1'],
                criticalChance=[0.05] * 4, criticalDamageFactor=[1.5] * 4, cost=COST),
        # 荆棘盾: 受击反击, 吃防御
        5: dict(BaseDamage=[10, 13, 16, 20],
                damageRatios=['defense = 0.4, physicsDamage = 0.3', 'defense = 0.5, physicsDamage = 0.3',
                              'defense = 0.6, physicsDamage = 0.3', 'defense = 0.7, physicsDamage = 0.3'],
                criticalChance=[0.05] * 4, criticalDamageFactor=[1.5] * 4, cost=SHIELD_COST),
        # 飞刀: 多发不穿透, 攻速流
        6: dict(AttackSpeed=[1.0, 1.4, 1.8, 2.0], bulletCount=[3, 5, 7, 9], BaseDamage=[6, 8, 10, 12],
                damageRatios=['physicsDamage = 0.5', 'physicsDamage = 0.6', 'physicsDamage = 0.7', 'physicsDamage = 0.8'],
                criticalChance=[0.05] * 4, criticalDamageFactor=[1.5, 1.6, 1.7, 1.8], cost=COST),
        # 巨型飞刀: 单发穿透, 重击 + 中等暴击
        7: dict(AttackSpeed=[0.6, 0.7, 0.8, 0.9], bulletCount=[1, 1, 1, 1], BaseDamage=[13, 16, 20, 25],
                damageRatios=['physicsDamage = 1', 'physicsDamage = 1.2', 'physicsDamage = 1.4', 'physicsDamage = 1.6'],
                criticalChance=[0.2, 0.25, 0.3, 0.3], criticalDamageFactor=[1.5, 1.6, 1.7, 1.8], cost=COST),
    }
    for wid, fields in plan.items():
        for tier in range(1, 5):
            r = R['%d.%d' % (wid, tier)]
            for field, vals in fields.items():
                log('Weapon', '%d.%d' % (wid, tier), field, ws.cell(r, H[field]).value, vals[tier - 1])
                setv(ws, r, H[field], vals[tier - 1])


def patch_bullets(ws):
    H = header_index(ws)
    R = rows_by_id(ws)
    # 激光持续时间(=玩家被锁定不能动的时间) 缩短; 伤害跳动间隔在 Bullet_Laser.lua 里从 0.8 改成 0.25
    for bid, life in ((5, 0.5), (17, 0.6)):
        r = R[str(bid)]
        log('Bullet', bid, 'life', ws.cell(r, H['life']).value, life)
        setv(ws, r, H['life'], life)


def patch_attr_up(ws):
    H = header_index(ws)
    R = rows_by_id(ws)
    plan = {  # id: (level1..level4)
        '1': (2, 3, 4, 5),            # 物理
        '2': (2, 3, 4, 5),            # 灵力 (原 1/2/3/4, 与物理拉平)
        '3': (1, 2, 3, 4),            # 防御
        '4': (4, 6, 8, 10),           # 幸运
        '5': (4, 8, 12, 16),          # 血量 (原 3/6/9/12)
        '6': (2, 3, 4, 5),            # 回血
        '7': (0.15, 0.3, 0.45, 0.6),  # 移速 (原 0.03.. 基础 5, 原值等于 0.6%)
        '8': (3, 6, 9, 12),           # 闪避
        '9': (0.03, 0.05, 0.07, 0.09),  # 暴击率
        '10': (0.02, 0.04, 0.06, 0.08),  # 吸血 (原 0.01..)
        '11': (0.03, 0.05, 0.08, 0.12),  # 伤害加成 (原 0.01..0.04)
        '12': (0.05, 0.08, 0.11, 0.15),  # 攻速 (原 0.02..0.08)
        '13': (0.05, 0.1, 0.15, 0.2),  # 暴伤
    }
    for aid, vals in plan.items():
        r = R[aid]
        for i, v in enumerate(vals):
            f = 'level%dVal' % (i + 1)
            log('AttrUp', aid, f, ws.cell(r, H[f]).value, v)
            setv(ws, r, H[f], v)


def patch_exp(ws):
    H = header_index(ws)
    for r in range(8, ws.max_row + 1):
        lv = ws.cell(r, 3).value
        if lv is None:
            continue
        lv = int(float(lv))
        v = int(5 * round((20 + 10 * lv + 0.5 * lv * lv) / 5.0))
        log('Exp', lv, 'level_exp', ws.cell(r, H['level_exp']).value, v)
        setv(ws, r, H['level_exp'], v)


def patch_characters(ws):
    H = header_index(ws)
    R = rows_by_id(ws)
    log('Character', 2, 'maxHealth', ws.cell(R['2'], H['maxHealth']).value, 14)
    setv(ws, R['2'], H['maxHealth'], 14)   # 刺客 10 血太脆, 第 1 波小兔 10 下、第 3 波 4 下


ATTR_VALUE = {  # 每 1 单位属性值多少"分"
    'physicsDamage': 4, 'lingLiDamage': 4, 'maxHealth': 2, 'defense': 4, 'regeneration': 3,
    'dodgeChance': 1.2, 'criticalChance': 60, 'criticalDamageFactor': 30, 'AtkSpeed': 80,
    'damageBonus': 100, 'MoveSpeed': 20, 'vampire': 100, 'luck': 1.5, 'XPBonus': 40,
    'PickUpRange': 10, 'freeRefreshCount': 15, 'Harvest': 1.5,
}
GRADE_MIN = {1: 10, 2: 25, 3: 45, 4: 80}


def patch_items(wb):
    wsA = wb['ItemAttributes']
    HA = header_index(wsA)
    attrs = {}
    for r in range(8, wsA.max_row + 1):
        aid = wsA.cell(r, 3).value
        if aid is None:
            continue
        # 把仅有的两个公式单元格(=-3, =-2)改成字面值, 否则 openpyxl 保存后缓存值丢失
        c = wsA.cell(r, HA['val'])
        if isinstance(c.value, str) and c.value.startswith('='):
            c.value = float(c.value[1:])
        gid = int(str(aid).split('.')[0])
        attrs.setdefault(gid, []).append((wsA.cell(r, HA['attrName']).value, wsA.cell(r, HA['operator']).value, float(c.value)))

    wsI = wb['ItemData']
    HI = header_index(wsI)
    for r in range(8, wsI.max_row + 1):
        iid = wsI.cell(r, 3).value
        if iid is None:
            continue
        aid = wsI.cell(r, HI['attributeId']).value
        if aid is None:
            continue   # 献祭/福袋 等脚本道具保持原价
        pos = neg = 0.0
        for name, op, val in attrs.get(int(aid), []):
            if name == 'ProductCostRatio':
                pts = (1 - val) * 300
            else:
                pts = ATTR_VALUE.get(name, 0) * val
            if pts >= 0:
                pos += pts
            else:
                neg += -pts
        grade = int(wsI.cell(r, HI['grade']).value)
        cost = max(GRADE_MIN[grade], int(round((pos - 0.6 * neg) * 2.2)))
        log('Item', '%s %s' % (iid, wsI.cell(r, HI['name']).value), 'cost', wsI.cell(r, HI['cost']).value, cost)
        setv(wsI, r, HI['cost'], cost)


def main():
    backup()
    wb = openpyxl.load_workbook(L_PATH)
    patch_monsters(wb['Monster'])
    patch_waves(wb)
    wb.save(L_PATH)

    wb = openpyxl.load_workbook(W_PATH)
    patch_weapons(wb['Weapon'])
    patch_bullets(wb['Bullet'])
    patch_attr_up(wb[wb.sheetnames[-2]])
    patch_exp(wb[wb.sheetnames[-1]])
    patch_characters(wb['PlayerCharacter'])
    patch_items(wb)
    wb.save(W_PATH)

    print('\n'.join(changes))
    print('\n共 %d 处修改' % len(changes))


if __name__ == '__main__':
    main()
