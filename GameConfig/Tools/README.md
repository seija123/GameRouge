# GameConfig 数值工具

Excel 是数值的唯一源头，Unity 里的 `LuaGameConfig/*.lua` 全部由 Excel 导出。
（GameConfig 根目录下散落的几个 `.lua` 是很早的旧导出，已经和现在对不上，可以忽略。）

需要 Python 3 和 `pip install openpyxl`。

## 日常流程

```bash
cd E:\Learn\GameRouge\GameConfig
python Tools/balance_report.py 1          # 看难度一的曲线 (2/3 是难度二/三, --all 看全部武器, --weapon 3 指定武器)
#   ... 在 Excel 里改数 ...
python Tools/excel2lua.py --check         # 只对比，不写
python Tools/excel2lua.py                 # 导出到 UnityProject/Assets/GameRes/LuaScripts/LuaGameConfig
```

`excel2lua.py` 的输出和原来的 `ExcelToLuaTool/WinFormsApp.exe` 逐字节一致（含 CRLF、`{}` 空列表、嵌套 id 分组），两者可以混用。
原工具的 `PathData` 已改成本机路径，双击 exe 也能导。

## 表格约定（每个 sheet）

| 行 | 含义 |
|---|---|
| A1 | 输出的 lua 文件名 |
| 第 4 行 C 列起 | 字段名 |
| 第 5 行 | 类型 `int / float / str / bool / list / dict` |
| 第 6 行 | `required / optional`（list 列为空且 required 时输出 `{}`） |
| 第 8 行起 | 数据，id 为空的行跳过；`1.1` 这类 id 按整数部分分组成二级表 |

`list` / `dict` 列的内容原样写进 lua，所以单元格里直接写 `physicsDamage = 1, lingLiDamage = 0.5` 或 `{2, 20}`。

## 平衡分析脚本在算什么

`balance_report.py` 按游戏代码里的公式推演每一波：

- 怪物血量/伤害：`Monster:SetData` 的两层成长（每波线性 + 关卡倍率）
- 玩家 DPS：`DamageUtils.CalculateDamage` + 动画 `AttackEnd` 事件时刻推出的真实攻击周期（见脚本顶部 `ANIM_CYCLE`）
- 每波击杀数/经验/金币：按 `MonsterSpawnerMgr` 的刷怪规则模拟
- 玩家成长：升级选项按期望分配，金币优先买本武器下一级，剩余买道具
- `HTK` = 玩家被小兔几下打死，`TTK` = 杀一只小兔要几秒

它是估算，不是真机数据。调完数后请实际跑一局对照。

## 2026-12-10 数值重做 (apply_balance_v1.py)

改动前的 Excel 备份在 `Backup_2026-12-10/`，把里面两个文件拷回来就能回滚。

- 怪物成长改为单公式：每只怪线性成长 × 每个难度一条平滑的波次倍率（难度一血量每波 +5%，伤害每波 +7%；难度二、三起点更高）。不再逐波手填倍率。
- 武器：基础伤害每级约 ×1.28，属性系数逐级上升；非暴击武器基础暴击 5%；价格统一 28/56/98/182（盾 20/40/70/130）；炼丹炉激光持续时间缩短为 0.5/0.6 秒（玩家被定身时间），伤害跳动间隔 0.8 秒改 0.2 秒（`Bullet_Laser.lua`）。
- 升级选项：灵力和物理拉平；移速/攻速/伤害加成/吸血提到有感知的幅度；血量加大。
- 经验表：`20 + 10L + 0.5L²`，每波约升 2 级。
- 道具价格：按属性单价表自动定价（`ATTR_VALUE`），负面属性抵扣六折，各品阶有保底价。
- 无尽模式：每超出一波血量 +10%、伤害 +8%（原来是 +100%，见 `Gameing.lua`）。
- 刺客初始血量 10 → 14。

## 2026-12-10 攻击节奏改为计时器驱动

玩家武器不再依赖动画事件 `AttackCheck` / `AttackEnd`。节奏由 `WeaponBase:Update`（`Player:Update` 每帧调用）按计时器推进：

- `weaponModel_data` 新增两列：`attackCycle`（攻速 1 时两次出手的间隔，秒）、`attackHitDelay`（攻击开始后多久生成子弹，秒）。初始值取自各攻击动画里原事件的时刻，所以手感和原来一致。
- 实际周期 = `attackCycle / (武器 AttackSpeed × 玩家 AtkSpeed)`，出手时刻同理缩放。动画播放速度仍用 `AttackSpeed` 参数，和周期保持同步，只做表现。
- 荆棘盾设 `autoAttack = false`，仍由受击触发；炼丹炉在激光存活期间 `enableAttack = false`，计时器到点后自动补一次攻击。
- 调攻速现在只改表：想让某把武器更快，改 `Weapon` 表的 `AttackSpeed` 或 `WeaponModel` 表的 `attackCycle` 都行，`balance_report.py` 会按同一公式算 DPS。
- 怪物（独眼巨人、三头鸡）的攻击仍然走动画事件，这次没动。
