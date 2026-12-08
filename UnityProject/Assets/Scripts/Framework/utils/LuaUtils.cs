using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using UnityEngine;

public static class LuaUtils
{
    // Lua 无法对 C# 对象判空。
    // 参数类型是 object 时 `obj == null` 只做引用比较，检测不出已销毁的
    // UnityEngine.Object（假 null），所以要先转成 UnityEngine.Object 再比较。
    public static bool IsNull(object obj) {
        if (obj is UnityEngine.Object unityObj) {
            return unityObj == null;
        }
        return obj == null;
    }
}

