using System;
using System.Collections.Generic;
using UnityEngine;
using XLua;

/// <summary>
/// UI 控件引用表。挂在 UI 预制体根节点上，把「key → 子节点」序列化保存在预制体里，
/// 运行时直接查表，不再用 transform.Find 按路径查找。
///
/// 填表方式见 Editor 下的 UIWidgetTableEditor：
///   - Inspector 上点「自动收集」，按命名规则（xxx_Text / xxx_Button / xxx_Slider ...）扫描子节点；
///   - 也可以手动往列表里拖节点、填 key，手动条目在重新收集时会保留。
///
/// Lua 侧通过 UIBase:GetWidget(key, componentType) 访问，查不到时会退回到 Find 路径。
/// </summary>
[LuaCallCSharp]
[DisallowMultipleComponent]
public class UIWidgetTable : MonoBehaviour
{
    [Serializable]
    public struct Entry
    {
        public string key;
        public GameObject target;
        // 由自动收集生成的条目。重新收集时只重建 auto 条目，手动条目不动。
        public bool auto;
    }

    public List<Entry> entries = new List<Entry>();

    Dictionary<string, GameObject> lookup;

    void BuildLookup()
    {
        lookup = new Dictionary<string, GameObject>(entries.Count);
        for (int i = 0; i < entries.Count; i++)
        {
            Entry e = entries[i];
            if (string.IsNullOrEmpty(e.key) || e.target == null)
            {
                continue;
            }
            if (lookup.ContainsKey(e.key))
            {
                Debug.LogWarning($"[UIWidgetTable] {name} 中 key 重复: {e.key}，只保留第一个");
                continue;
            }
            lookup.Add(e.key, e.target);
        }
    }

    public bool Contains(string key)
    {
        if (lookup == null)
        {
            BuildLookup();
        }
        return lookup.ContainsKey(key);
    }

    /// <summary>按 key 取节点，没有返回 null（不报错，由调用方决定是否回退）。</summary>
    public GameObject Get(string key)
    {
        if (lookup == null)
        {
            BuildLookup();
        }
        lookup.TryGetValue(key, out GameObject go);
        return go;
    }

    /// <summary>按 key 取节点上的组件，typeName 是组件类型名，如 "Text" / "Button"。</summary>
    public Component GetWidgetComponent(string key, string typeName)
    {
        GameObject go = Get(key);
        if (go == null)
        {
            return null;
        }
        return go.GetComponent(typeName);
    }

    /// <summary>条目在 Inspector 里改动后调用，让运行时字典失效重建。</summary>
    public void InvalidateLookup()
    {
        lookup = null;
    }

#if UNITY_EDITOR
    void OnValidate()
    {
        lookup = null;
    }
#endif
}
