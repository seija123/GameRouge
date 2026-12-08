using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

/// <summary>
/// UIWidgetTable 的 Inspector 和批量工具。
///
/// 自动收集规则：子节点名形如 「名字_类型后缀」 的（如 health_Slider、Coin_Text、Setting_Button）
/// 会被收进表里，key 就是节点全名。后缀列表见 <see cref="WidgetSuffixes"/>。
/// 同名节点只保留第一个（按层级顺序），其余在 Console 里警告，需要手动改名或手动填一条。
/// </summary>
[CustomEditor(typeof(UIWidgetTable))]
public class UIWidgetTableEditor : Editor
{
    // 节点名后缀 → 认为是需要被引用的控件。按项目里的命名习惯维护。
    static readonly string[] WidgetSuffixes =
    {
        "Text", "Button", "Image", "RawImage", "Slider", "Toggle", "Dropdown",
        "ScrollView", "Scroll View", "InputField", "ScrollRect", "Animator", "Panel", "Widget", "Node",
    };

    static readonly Regex NameRule = new Regex(
        @"^[A-Za-z0-9]+_(" + string.Join("|", System.Array.ConvertAll(WidgetSuffixes, Regex.Escape)) + @")$");

    const string UIPrefabRoot = "Assets/GameRes/UI";

    public override void OnInspectorGUI()
    {
        UIWidgetTable table = (UIWidgetTable)target;

        EditorGUILayout.HelpBox(
            "key 对应 Lua 里 self:GetWidget(key, type) 的 key。\n" +
            "「自动收集」按命名规则 名字_后缀（如 health_Slider / Coin_Text / Setting_Button）扫描子节点，key = 节点名；" +
            "手动添加的条目（auto 未勾选）重新收集时会保留。",
            MessageType.Info);

        EditorGUILayout.BeginHorizontal();
        GUI.backgroundColor = Color.green;
        if (GUILayout.Button("自动收集", GUILayout.Height(24)))
        {
            Undo.RecordObject(table, "Collect UI Widgets");
            int count = Collect(table, out List<string> dupKeys);
            MarkDirty(table);
            Debug.Log("[UIWidgetTable] " + table.name + " 收集完成，共 " + table.entries.Count + " 条（auto 条目 " + count + " 条）。" +
                      (dupKeys.Count > 0 ? "\n重名已跳过: " + string.Join(", ", dupKeys) : ""));
        }
        GUI.backgroundColor = Color.white;
        if (GUILayout.Button("清空 auto 条目", GUILayout.Height(24)))
        {
            Undo.RecordObject(table, "Clear Auto UI Widgets");
            table.entries.RemoveAll(e => e.auto);
            MarkDirty(table);
        }
        EditorGUILayout.EndHorizontal();

        EditorGUILayout.Space();
        ValidateAndDraw(table);

        serializedObject.Update();
        EditorGUILayout.PropertyField(serializedObject.FindProperty("entries"), true);
        if (serializedObject.ApplyModifiedProperties())
        {
            table.InvalidateLookup();
        }
    }

    static void ValidateAndDraw(UIWidgetTable table)
    {
        var seen = new HashSet<string>();
        var problems = new StringBuilder();
        foreach (var e in table.entries)
        {
            if (string.IsNullOrEmpty(e.key))
            {
                problems.AppendLine("有条目 key 为空");
            }
            else if (!seen.Add(e.key))
            {
                problems.AppendLine("key 重复: " + e.key);
            }
            if (e.target == null)
            {
                problems.AppendLine("key \"" + e.key + "\" 的节点丢失");
            }
            else if (e.target.transform != table.transform && !e.target.transform.IsChildOf(table.transform))
            {
                problems.AppendLine("key \"" + e.key + "\" 的节点不在本预制体下");
            }
        }
        if (problems.Length > 0)
        {
            EditorGUILayout.HelpBox(problems.ToString().TrimEnd(), MessageType.Warning);
        }
    }

    static void MarkDirty(UIWidgetTable table)
    {
        table.InvalidateLookup();
        EditorUtility.SetDirty(table);
        var stage = PrefabStageUtility.GetPrefabStage(table.gameObject);
        if (stage != null)
        {
            EditorSceneManager.MarkSceneDirty(stage.scene);
        }
    }

    /// <summary>
    /// 重建 auto 条目：保留手动条目，按规则扫描子树。返回 auto 条目数。
    /// </summary>
    public static int Collect(UIWidgetTable table, out List<string> dupKeys)
    {
        dupKeys = new List<string>();
        var manual = table.entries.FindAll(e => !e.auto);
        var used = new HashSet<string>();
        foreach (var e in manual)
        {
            if (!string.IsNullOrEmpty(e.key))
            {
                used.Add(e.key);
            }
        }

        var autoEntries = new List<UIWidgetTable.Entry>();
        Scan(table.transform, table.transform, used, autoEntries, dupKeys);

        table.entries.Clear();
        table.entries.AddRange(manual);
        table.entries.AddRange(autoEntries);
        return autoEntries.Count;
    }

    static void Scan(Transform root, Transform node, HashSet<string> used,
        List<UIWidgetTable.Entry> result, List<string> dupKeys)
    {
        for (int i = 0; i < node.childCount; i++)
        {
            Transform child = node.GetChild(i);
            // 子节点自己挂了控件表，说明它是一个独立的子预制/子组件，它的子树由它自己管
            bool ownTable = child.GetComponent<UIWidgetTable>() != null;

            if (NameRule.IsMatch(child.name))
            {
                if (used.Add(child.name))
                {
                    result.Add(new UIWidgetTable.Entry { key = child.name, target = child.gameObject, auto = true });
                }
                else
                {
                    dupKeys.Add(GetPath(root, child));
                }
            }

            if (!ownTable)
            {
                Scan(root, child, used, result, dupKeys);
            }
        }
    }

    static string GetPath(Transform root, Transform t)
    {
        var sb = new StringBuilder(t.name);
        while (t.parent != null && t.parent != root)
        {
            t = t.parent;
            sb.Insert(0, t.name + "/");
        }
        return sb.ToString();
    }

    // ---------------- 批量 ----------------

    [MenuItem("Tools/UI/为所有 UI 预制体收集控件表")]
    static void CollectAllUIPrefabs()
    {
        string[] guids = AssetDatabase.FindAssets("t:Prefab", new[] { UIPrefabRoot });
        var report = new StringBuilder();
        int processed = 0;
        foreach (string guid in guids)
        {
            string path = AssetDatabase.GUIDToAssetPath(guid);
            report.AppendLine(CollectPrefabAsset(path));
            processed++;
        }
        AssetDatabase.SaveAssets();
        Debug.Log("[UIWidgetTable] 批量收集完成，处理 " + processed + " 个预制体：\n" + report);
    }

    [MenuItem("Assets/UI/收集控件表", true)]
    static bool CollectSelectedValidate()
    {
        return Selection.activeObject is GameObject go && PrefabUtility.IsPartOfPrefabAsset(go);
    }

    [MenuItem("Assets/UI/收集控件表")]
    static void CollectSelected()
    {
        foreach (Object obj in Selection.objects)
        {
            string path = AssetDatabase.GetAssetPath(obj);
            if (string.IsNullOrEmpty(path) || !path.EndsWith(".prefab"))
            {
                continue;
            }
            Debug.Log("[UIWidgetTable] " + CollectPrefabAsset(path));
        }
        AssetDatabase.SaveAssets();
    }

    // 对磁盘上的预制体做收集并保存，返回一行报告
    static string CollectPrefabAsset(string path)
    {
        GameObject root = PrefabUtility.LoadPrefabContents(path);
        try
        {
            UIWidgetTable table = root.GetComponent<UIWidgetTable>();
            if (table == null)
            {
                table = root.AddComponent<UIWidgetTable>();
            }
            int count = Collect(table, out List<string> dupKeys);
            PrefabUtility.SaveAsPrefabAsset(root, path);
            return Path.GetFileName(path) + ": " + count + " 条" +
                   (dupKeys.Count > 0 ? "  重名跳过: " + string.Join(", ", dupKeys) : "");
        }
        finally
        {
            PrefabUtility.UnloadPrefabContents(root);
        }
    }
}
