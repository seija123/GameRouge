using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using System.Threading;

public static class TestAssetBundle
{
    [MenuItem("Assets/Test/BuildSelectedSingleAssetBundle")]
    public static void BuildSelectedSingleAssetBundle() {
        if (Selection.objects == null) {
            Debug.Log("Selection.objects == null ! Selection.objects == null");
            return;
        }

        string assetPath = AssetDatabase.GetAssetPath(Selection.objects[0]);
        AssetImporter assetImporter = AssetImporter.GetAtPath(assetPath);
        assetImporter.assetBundleName = assetPath;

        BuildPipeline.BuildAssetBundles("Assets/StreamingAsset", BuildAssetBundleOptions.None, BuildTarget.StandaloneWindows64);
        //assetImporter.assetBundleName = null;
        AssetDatabase.Refresh();
    }

    [MenuItem("Assets/Test/GetSubSpritePath")]
    public static void GetSubSpritePath()
    {
        if (Selection.objects == null)
        {
            Debug.Log("Selection.objects == null ! Selection.objects == null");
            return;
        }
        Debug.Log(AssetDatabase.GetAssetPath(Selection.objects[0]) + ":" + Selection.objects[0].name);
    }
}
