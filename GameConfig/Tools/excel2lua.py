# -*- coding: utf-8 -*-
"""
Excel -> Lua 导出脚本，行为对齐 ExcelToLuaTool(WinFormsApp.exe)。
用法:
    python excel2lua.py                 # 导出 GameConfig 下所有 xlsx 到 Unity LuaGameConfig
    python excel2lua.py --out <dir>     # 导出到指定目录
    python excel2lua.py --check         # 只对比，不写入（返回码非 0 表示有差异）
表格约定(每个 sheet):
    A1            = 输出文件名(不含 .lua)
    第4行 C列起   = 字段名
    第5行         = 类型 (int/float/str/bool/list/dict)
    第6行         = required/optional
    第8行起       = 数据，id 为空的行跳过
    id 带小数(1.1) 的表按整数部分分组输出为二级表
"""
import os, sys, glob, argparse
import openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
CONFIG_DIR = os.path.dirname(HERE)
DEFAULT_OUT = os.path.normpath(os.path.join(CONFIG_DIR, '..', 'UnityProject', 'Assets', 'GameRes', 'LuaScripts', 'LuaGameConfig'))
NL = '\r\n'


def fmt_number(v):
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, float) and v.is_integer():
        return str(int(v))
    return repr(v) if isinstance(v, float) else str(v)


def fmt_value(v, typ):
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, (int, float)):
        if typ == 'list':
            return '{' + fmt_number(v) + '}'
        return fmt_number(v)
    s = str(v).replace('\r\n', '\n').replace('\n', NL)
    if typ == 'list':
        return '{' + s + '}'
    if typ == 'dict':
        return s
    if typ == 'str' or typ is None:
        return "'" + s + "'"
    # 数值类型列里填了文本(例如 '20' / '0.12')，原样输出
    return s


def read_sheet(ws):
    # 先快照物理存在的单元格(iter_rows 会把空位补成新 cell)
    existing = set(ws._cells.keys()) if hasattr(ws, '_cells') else None
    rows = list(ws.iter_rows(values_only=True))
    if len(rows) < 8 or not rows[0] or not rows[0][0]:
        return None
    out_name = str(rows[0][0]).strip()
    names, types, labels = rows[3], rows[4], rows[5]
    cols = []
    for ci in range(2, len(names)):
        if names[ci] is None:
            continue
        cols.append((ci, str(names[ci]).strip(), (types[ci] or '').strip() if isinstance(types[ci], str) else types[ci],
                     (labels[ci] or '').strip() if isinstance(labels[ci], str) else labels[ci]))
    id_col = cols[0][0]
    records = []
    for ri, r in enumerate(rows[7:], start=8):
        if id_col >= len(r) or r[id_col] is None:
            continue
        rec = []
        for ci, name, typ, label in cols:
            v = r[ci] if ci < len(r) else None
            if v is None:
                # 原工具(NPOI)：list 列空白单元格 -> {}，单元格不存在 -> 跳过
                cell_exists = existing is None or (ri, ci + 1) in existing
                if typ == 'list' and label != 'optional' and cell_exists:
                    rec.append((name, '{}'))
                continue
            rec.append((name, fmt_value(v, typ)))
        records.append((r[id_col], rec))
    return out_name, records


def split_id(idv):
    s = str(idv)
    if '.' in s:
        a, b = s.split('.', 1)
        return int(a), int(b)
    return int(float(s)), None


def render(records):
    nested = any(split_id(i)[1] is not None for i, _ in records)
    lines = ['local data = {']
    if not nested:
        for idv, rec in records:
            lines.append('    [%d] = {' % split_id(idv)[0])
            for k, v in rec:
                lines.append("        ['%s'] = %s," % (k, v))
            lines.append('    },')
        lines.append('}')
    else:
        groups = []
        for idv, rec in records:
            g, sub = split_id(idv)
            if not groups or groups[-1][0] != g:
                groups.append((g, []))
            groups[-1][1].append((sub, rec))
        for gi, (g, subs) in enumerate(groups):
            lines.append('    [%d] = {' % g)
            for sub, rec in subs:
                # 原工具只有整个文件第一个子项写成 "[1] ={"
                lines.append('        [%d] =%s{' % (sub, '' if (gi == 0 and sub == 1) else ' '))
                for k, v in rec:
                    lines.append("                ['%s'] = %s," % (k, v))
                lines.append('        },')
            lines.append('    },' if gi < len(groups) - 1 else '    }')
        lines.append('}')
    lines.append('return data')
    return NL.join(lines)


def export_all(out_dir, check_only=False, files=None):
    files = files or sorted(glob.glob(os.path.join(CONFIG_DIR, '*.xlsx')))
    files = [f for f in files if not os.path.basename(f).startswith('~$') and '一些想法' not in f]
    diffs, written = [], []
    for f in files:
        wb = openpyxl.load_workbook(f, data_only=True)
        for ws in wb.worksheets:
            parsed = read_sheet(ws)
            if parsed is None:
                continue
            out_name, records = parsed
            text = render(records)
            path = os.path.join(out_dir, out_name + '.lua')
            old = open(path, 'rb').read().decode('utf-8') if os.path.exists(path) else None
            if old == text:
                continue
            diffs.append(path)
            if not check_only:
                with open(path, 'wb') as fp:
                    fp.write(text.encode('utf-8'))
                written.append(path)
    return diffs, written


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=DEFAULT_OUT)
    ap.add_argument('--check', action='store_true')
    ap.add_argument('files', nargs='*')
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    diffs, written = export_all(a.out, a.check, a.files or None)
    if a.check:
        print('differs:' if diffs else 'all identical', *[os.path.basename(d) for d in diffs])
        sys.exit(1 if diffs else 0)
    print('written %d file(s):' % len(written), *[os.path.basename(w) for w in written])
