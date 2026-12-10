# -*- coding: utf-8 -*-
"""
数值平衡分析：直接读 GameConfig 下的 Excel，按游戏代码里的公式推算每一波的
怪物血量/伤害、玩家预期 DPS、击杀耗时(TTK)、玩家被几下打死(HTK)、Boss 击杀时间、
经验与金币收入。用法:
    python balance_report.py            # 难度一
    python balance_report.py 2          # 难度二 (YaoGuaiForest2)
    python balance_report.py 1 --all    # 打印全部武器 DPS 表
    python balance_report.py 1 --weapon 3   # 指定武器推演
公式来源:
    Monster:SetData        dmg = (damage + attackMod*(w-1)) * (1+DifficultyModifyValue)
                           hp  = (health + healthMod*(w-1)) * (1+HealthModifier)
    DamageUtils            dmg = (base + Σattr*ratio) * (1+damageBonus) * (1 + crit*(cf-1))
    Player:Attacked        reduction = 10/(10+def/1.5), 至少 1 点
    WeaponBase/Animator    攻击周期 = 动画 AttackEnd 事件时刻 / (AttackSpeed*AtkSpeed) + tick 延迟
"""
import os, sys, math
import openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = os.path.dirname(HERE)


# ---------- 读表 ----------
def sheet_rows(path, sheet):
    ws = openpyxl.load_workbook(path, read_only=True, data_only=True)[sheet]
    rows = list(ws.iter_rows(values_only=True))
    names = rows[3]
    out = []
    for r in rows[7:]:
        if r[2] is None:
            continue
        d = {}
        for ci in range(2, len(names)):
            if names[ci] is not None and ci < len(r):
                d[names[ci]] = r[ci]
        out.append(d)
    return out


def num(v, default=0.0):
    try:
        return float(v)
    except (TypeError, ValueError):
        return default


def parse_lua_table(s):
    """'physicsDamage = 1, lingLiDamage = 0.5' -> dict ; '{2, 20}' -> list"""
    if s is None:
        return {}
    s = str(s).strip().strip('{}')
    if '=' not in s:
        return [num(x) for x in s.split(',') if x.strip()]
    d = {}
    for part in s.split(','):
        if '=' in part:
            k, v = part.split('=', 1)
            d[k.strip()] = v.strip().strip('"')
    return d


def load():
    L = os.path.join(CFG, 'LevelData.xlsx')
    W = os.path.join(CFG, 'Weapon.xlsx')
    data = {}
    data['monsters'] = {int(m['id']): m for m in sheet_rows(L, 'Monster')}
    groups = {}
    for g in sheet_rows(L, 'MonsterGrop'):
        gid = int(str(g['id']).split('.')[0])
        groups.setdefault(gid, []).append(g)
    data['groups'] = groups
    data['waves'] = {name: sheet_rows(L, name) for name in ['YaoGuaiForest', 'YaoGuaiForest2', 'YaoGuaiForest3']}
    weapons = {}
    for w in sheet_rows(W, 'Weapon'):
        wid, tier = str(w['id']).split('.')
        weapons.setdefault(int(wid), {})[int(tier)] = w
    data['weapons'] = weapons
    data['chars'] = {int(c['id']): c for c in sheet_rows(W, 'PlayerCharacter')}
    data['bullets'] = {int(b['id']): b for b in sheet_rows(W, 'Bullet')}
    data['models'] = {int(m['id']): m for m in sheet_rows(W, 'WeaponModel')}
    wb = openpyxl.load_workbook(W, read_only=True)
    data['exp'] = [int(num(r['level_exp'])) for r in sheet_rows(W, wb.sheetnames[-1])]
    data['attr_up'] = sheet_rows(W, wb.sheetnames[-2])
    return data


# ---------- 攻击节奏 ----------
# 2026-12-10 起攻击由计时器驱动: 周期 = weaponModel_data.attackCycle / (武器AttackSpeed * 玩家AtkSpeed)
# 激光类武器在子弹存活期间 enableAttack=false, 周期取 max(周期, 出手时刻 + bullet.life)
LASER_BULLETS = (5, 17)
LASER_TICK = 0.2              # Bullet_Laser.lua 里的伤害跳动间隔

# 单体/群体命中估计: (对单体每次攻击的命中弹数, 对群体的额外倍率)
HIT_MODEL = {
    1: (1.0, 3.0),   # 刀光: 半径2.5 AoE, 群体约 3 只
    2: (1.6, 2.5),   # 封魔针: 扇形多针 + 穿透2, 单体约 1.6 针命中
    3: (1.0, 2.5),   # 激光: 穿透 1000, 直线上多只
    4: (2.0, 2.5),   # 炮弹: 半径3 爆炸, 多发时落点接近, 单体通常吃到 2 发
    5: (1.0, 2.0),   # 荆棘盾: 受击反击 AoE
    6: (2.0, 2.0),   # 飞刀: 15° 扇形, 近身单体约中 2 刀
    7: (1.0, 2.0),   # 巨型飞刀: 穿透 10
}


# ---------- 怪物 ----------
def monster_stats(m, wave, wave_cfg, nwaves):
    over = max(0, wave - nwaves)
    dmod = num(wave_cfg['DifficultyModifyValue']) + over
    hmod = num(wave_cfg['HealthModifier']) + over
    dmg = (num(m['damage']) + num(m['attackLevelModifier']) * (wave - 1)) * (1 + dmod)
    hp = (num(m['health']) + num(m['healthLevelModifier']) * (wave - 1)) * (1 + hmod)
    return dmg, hp


# ---------- 玩家 ----------
def player_damage_reduction(defense):
    r = 10.0 / (10.0 + abs(defense) / 1.5)
    if defense < 0:
        r = (1 - r) + 0.5
    return r


def weapon_hit_damage(w, stats):
    base = num(w['BaseDamage'])
    for k, v in parse_lua_table(w['damageRatios']).items():
        base += stats.get(k, 0.0) * num(v)
    base *= 1 + stats.get('damageBonus', 0.0)
    crit = min(1.0, stats.get('criticalChance', 0.0) + num(w['criticalChance']))
    cf = stats.get('criticalDamageFactor', 0.0) + num(w['criticalDamageFactor'])
    return base * (1 + crit * (cf - 1))


_DATA = {}


def weapon_attack_period(w, stats):
    wid = int(str(w['id']).split('.')[0])
    spd = max(num(w['AttackSpeed']) * stats.get('AtkSpeed', 1.0), 0.01)
    if wid == 5:
        return 0.4 / stats.get('AtkSpeed', 1.0) + 0.6   # 荆棘盾: 受击触发, cd 0.4, 额外等待
    model = _DATA['models'][int(num(w['weaponModelId']))]
    cycle = num(model.get('attackCycle'), 0.6) / spd
    hit = num(model.get('attackHitDelay'), 0.3) / spd
    bullet = int(num(w['BulletID']))
    if bullet in LASER_BULLETS:
        cycle = max(cycle, hit + num(_DATA['bullets'][bullet]['life']))
    return cycle


def laser_hits(w):
    bullet = int(num(w['BulletID']))
    if bullet not in LASER_BULLETS:
        return 1.0
    life = num(_DATA['bullets'][bullet]['life'])
    return 1 + math.floor((life - 0.01) / LASER_TICK)   # 进入命中 + 每 tick 一次


def weapon_dps(w, stats):
    wid = int(str(w['id']).split('.')[0])
    hits_single, aoe = HIT_MODEL[wid]
    per = weapon_attack_period(w, stats)
    dmg = weapon_hit_damage(w, stats)
    cnt = num(w['bulletCount'])
    single = dmg * min(cnt, hits_single) * laser_hits(w) / per
    return single, single * aoe, per, dmg


# ---------- 每波模拟 ----------
def simulate_wave(data, wave_cfg, wave, nwaves, player_dps_aoe, dt=0.25):
    """按刷怪组规则模拟一波: 返回 击杀数, 总经验, 总金币, 平均同屏数, 怪物最高单次伤害"""
    T = num(wave_cfg['LevelTime'])
    gids = parse_lua_table(wave_cfg['MonsterGroup'])
    spawners = []
    for gid in gids:
        for g in data['groups'][int(gid)]:
            spawners.append(dict(cfg=g, alive=0.0, t=0.0, it=0.0, first=False))
    kills = exp = gold = 0.0
    alive_hist = []
    max_dmg = 0.0
    t = 0.0
    while t < T:
        for s in spawners:
            g = s['cfg']
            if t >= num(g['endTime']):
                continue
            if g['isBoss']:
                if not s['first'] and t >= num(g['spawnTime']):
                    s['first'] = True
                    s['alive'] += num(g['spawnCount'])
                continue
            s['t'] += dt
            if s['t'] < num(g['spawnTime']):
                continue
            n = 0
            if not s['first']:
                s['first'] = True
                n = num(g['spawnCount'])
            s['it'] += dt
            if s['it'] >= num(g['spawnInterval']) and g['isKeepSpawn']:
                s['it'] = 0
                n += num(g['spawnCount'])
            n = min(n, num(g['maxCount']) - s['alive'])
            s['alive'] += max(0, n)
        pool = [s for s in spawners if s['alive'] > 0 and not s['cfg']['isBoss']]
        total_alive = sum(s['alive'] for s in pool)
        alive_hist.append(total_alive)
        if pool:
            budget = player_dps_aoe * dt
            for s in pool:
                m = data['monsters'][int(s['cfg']['monsterId'])]
                dmg, hp = monster_stats(m, wave, wave_cfg, nwaves)
                max_dmg = max(max_dmg, dmg)
                share = budget * (s['alive'] / total_alive)
                k = min(s['alive'], share / hp)
                s['alive'] -= k
                kills += k
                exp += k * num(m['exp'])
                gold += k * num(m['dropCoinCount'])
        t += dt
    return kills, exp, gold, (sum(alive_hist) / len(alive_hist) if alive_hist else 0), max_dmg


def levels_from_exp(exp_table, total_exp, start_level=1):
    lvl = start_level
    while lvl - 1 < len(exp_table) and total_exp >= exp_table[lvl - 1]:
        total_exp -= exp_table[lvl - 1]
        lvl += 1
    return lvl, total_exp


def expected_tier(wave):
    """ShopUtils.GetTierFromWave 的期望(luck=0)"""
    p4 = min(0.1, max(0, (wave - 1 - 6) * 0.004))
    p3 = min(0.3, max(0, (wave - 1 - 2) * 0.03))
    p2 = min(0.6, (wave - 1) * 0.08)
    e = 4 * p4 + 3 * (1 - p4) * p3 + 2 * (1 - p4) * (1 - p3) * p2 + 1 * (1 - p4) * (1 - p3) * (1 - p2)
    return e


def apply_levelup(stats, data, tier_f):
    """一次升级选择的期望收益: 40% 主伤害属性, 25% 血量, 15% 攻速, 10% 暴击, 10% 防御"""
    t = max(1, min(4, int(round(tier_f))))
    byname = {a['attrName']: a for a in data['attr_up']}

    def val(name):
        return num(byname[name]['level%dVal' % t])
    main = stats['_mainAttr']
    stats[main] += 0.40 * val(main)
    stats['maxHealth'] += 0.25 * val('maxHealth')
    stats['AtkSpeed'] += 0.15 * val('AtkSpeed')
    stats['criticalChance'] += 0.10 * val('criticalChance')
    stats['defense'] += 0.10 * val('defense')


def run(difficulty=1, show_all_weapons=False, char_id=1, weapon_id=None):
    data = load()
    _DATA.update(data)
    wave_name = {1: 'YaoGuaiForest', 2: 'YaoGuaiForest2', 3: 'YaoGuaiForest3'}[difficulty]
    waves = data['waves'][wave_name]
    nw = len(waves)
    ch = data['chars'][char_id]
    wid = weapon_id or int(str(ch['WeaponID']).split('.')[0])
    stats = dict(maxHealth=num(ch['maxHealth']), defense=num(ch['defense']), physicsDamage=0.0, lingLiDamage=0.0,
                 damageBonus=0.0, criticalChance=0.0, criticalDamageFactor=0.0, AtkSpeed=1.0,
                 _mainAttr='lingLiDamage' if 'lingLi' in str(data['weapons'][wid][1]['damageRatios']) else 'physicsDamage')
    print('=' * 110)
    print('难度 %d  波次表 %s  角色 %s  武器 %s' % (difficulty, wave_name, ch['name'], data['weapons'][wid][1]['name'][:-2]))
    print('=' * 110)

    print('\n[武器] 每级 单体DPS/群体DPS 攻击周期 单发伤害   (裸属性 | 主属性=15 攻速1.2 时的 单体/群体DPS)')
    mid = dict(stats, physicsDamage=15.0, lingLiDamage=15.0, AtkSpeed=1.2)
    for w_id, tiers in sorted(data['weapons'].items()):
        if not show_all_weapons and w_id != wid:
            continue
        row = []
        for t in sorted(tiers):
            w = tiers[t]
            s1, a1, p1, d1 = weapon_dps(w, dict(stats))
            s2, a2, p2, d2 = weapon_dps(w, mid)
            row.append('T%d %5.1f/%5.1f %.2fs %4.1f | %5.1f/%5.1f' % (t, s1, a1, p1, d1, s2, a2))
        print('  %-8s' % tiers[1]['name'][:-2])
        for r in row:
            print('      ' + r)
        costs = [int(num(tiers[t]['cost'])) for t in sorted(tiers)]
        print('      价格 %s  比例 %s' % (costs, ['%.1f' % (c / costs[0]) for c in costs]))

    print('\n[每波推演]  玩家按期望成长(升级选项/商店买武器升级)；HTK=玩家被小兔几下打死')
    hdr = '%-4s %-5s %-5s %-7s %-6s %-7s %-6s %-6s %-5s %-6s %-6s %-6s %-5s %-6s %-6s'
    print(hdr % ('波', '时长', '武器', '玩家DPS', '小兔HP', 'TTK兔', '小兔伤', '玩家HP', 'HTK', '同屏', '击杀', '经验', '升级', '金币', '累计金'))
    level, exp_left, gold, wtier = 1, 0.0, 0.0, 1
    bunny = data['monsters'][1]
    dps_by_wave = {}
    for i, wc in enumerate(waves):
        wave = i + 1
        w = data['weapons'][wid][wtier]
        s_dps, a_dps, per, hit = weapon_dps(w, stats)
        dps_by_wave[wave] = (s_dps, stats['maxHealth'], stats['defense'])
        kills, exp, g, avg_alive, max_dmg = simulate_wave(data, wc, wave, nw, a_dps)
        b_dmg, b_hp = monster_stats(bunny, wave, wc, nw)
        taken = max(1, math.floor(b_dmg * player_damage_reduction(stats['defense'])))
        htk = stats['maxHealth'] / taken
        new_level, exp_left = levels_from_exp(data['exp'], exp_left + exp, level)
        gained = new_level - level
        print(hdr % (wave, int(num(wc['LevelTime'])), 'T%d' % wtier, '%.1f' % s_dps, '%.0f' % b_hp,
                     '%.2fs' % (b_hp / s_dps), '%.1f' % b_dmg, '%.0f' % stats['maxHealth'], '%.1f' % htk,
                     '%.1f' % avg_alive, '%.0f' % kills, '%.0f' % exp, '+%d' % gained, '%.0f' % g, '%.0f' % (gold + g)))
        tier_f = expected_tier(wave)
        for _ in range(gained):
            apply_levelup(stats, data, tier_f)
        level = new_level
        gold += g
        if wtier < 4:
            nxt = data['weapons'][wid][wtier + 1]
            price = (num(nxt['cost']) + wave + num(nxt['cost']) * 0.1 * wave)
            if gold >= price:
                gold -= price
                wtier += 1
        # 商店每波 4 格, 约 2~3 格是道具; 道具按期望品阶定价/收益 (item_data 均值)
        t = max(1, min(4, int(round(tier_f))))
        item_cost = {1: 15, 2: 45, 3: 80, 4: 105}[t]
        item_gain = {1: 2.5, 2: 5.0, 3: 7.0, 4: 12.0}[t]
        price = item_cost + wave + item_cost * 0.1 * wave
        bought = 0
        while bought < 3 and gold >= price:
            gold -= price
            bought += 1
            stats[stats['_mainAttr']] += 0.6 * item_gain
            stats['maxHealth'] += 0.4 * item_gain * 1.6

    print('\n[Boss] 血量/伤害, 以该波玩家单体 DPS 估算击杀耗时, 以及 Boss 一击占玩家血量比例')
    for i, wc in enumerate(waves):
        wave = i + 1
        for gid in parse_lua_table(wc['MonsterGroup']):
            for g in data['groups'][int(gid)]:
                if g['isBoss']:
                    m = data['monsters'][int(g['monsterId'])]
                    dmg, hp = monster_stats(m, wave, wc, nw)
                    pd, php, pdef = dps_by_wave[wave]
                    taken = max(1, math.floor(dmg * player_damage_reduction(pdef)))
                    print('  第%2d波 %-16s x%d  血量 %7.0f  伤害 %5.1f  时长 %3ds  玩家DPS %6.1f  击杀 %5.0fs/只  一击占血 %3.0f%%' % (
                        wave, m['monsterName'], int(num(g['spawnCount'])), hp, dmg, int(num(wc['LevelTime'])),
                        pd, hp / pd, 100.0 * taken / php))
    print('\n[经验表]', data['exp'][:20], '...')


if __name__ == '__main__':
    args = sys.argv[1:]
    d = int(args[0]) if args and args[0].isdigit() else 1
    wid = int(args[args.index('--weapon') + 1]) if '--weapon' in args else None
    run(d, show_all_weapons='--all' in args, weapon_id=wid)
