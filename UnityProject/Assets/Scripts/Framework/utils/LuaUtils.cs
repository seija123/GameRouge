using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using UnityEngine;

public static class LuaUtils
{
    //lua无法对c#对象判空
    public static bool IsNull(object obj) {
        return obj == null;
    }
}

