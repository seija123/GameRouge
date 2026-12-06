//#undef UNITY_EDITOR

using System.Collections.Generic;
using System.Collections;
using UnityEngine;
using System.IO;
using System;
using UnityEngine.U2D;
using UnityEditor;

//关于资源打包的问题，后续打算上架steam，具体更新流程未可知，看着网上需要下载一个steamSdk，现在暂时都先用steamingAsset进行打包吧。。。
public class ResManager : UnitySingleton<ResManager>
{
    AssetBundleManifest manifest;

    Dictionary<string, string> assetNameToBundleNameMap = new Dictionary<string, string>();

    Dictionary<string, AssetBundle> allLoadedAB = new Dictionary<string, AssetBundle>();

    Dictionary<string, Action<UnityEngine.Object>> waitLoadAssets = new Dictionary<string, Action<UnityEngine.Object>>();
#if UNITY_EDITOR
    string absolutePath = string.Empty;
#else
    string absolutePath = Application.streamingAssetsPath;//+ "/assets";
#endif
    public IEnumerator InitCoroutine()
    {
#if UNITY_EDITOR
        yield return null;
#else
        Debug.Log("InitCoroutine");
        yield return LoadABManifestCoroutine();
        Debug.Log("LoadABManifestCoroutine");
        yield return LoadABMapCoroutine();
        Debug.Log("LoadABMapCoroutine");
#endif
    }

    private IEnumerator LoadABManifestCoroutine()
    {
        //absolutePath
        AssetBundle manifestAB = AssetBundle.LoadFromFile(Path.Combine(Application.streamingAssetsPath, "AssetBundle"));
        if (manifestAB != null)
        {
            manifest = manifestAB.LoadAsset<AssetBundleManifest>("assetbundlemanifest");
        }
        yield return null;
    }

    private IEnumerator LoadABMapCoroutine()
    {

        AssetBundle abMapAB = AssetBundle.LoadFromFile(Path.Combine(absolutePath, "assets/editor/assetbundletools/config/abmaptable.txt.assetbundle"));
        if (abMapAB != null)
        {
            TextAsset ta = abMapAB.LoadAsset<TextAsset>("Assets/Editor/AssetBundleTools/Config/abMapTable.txt");
            string[] allLine = ta.text.Split('\n');
            assetNameToBundleNameMap.Clear();
            for (int i = 0; i < allLine.Length - 1; i++)
            {
                string[] allStr = allLine[i].Split('￥');
                string assetPath = allStr[0];
                //这后面还留着一个\r。。。这个在unityConsole里面看不出来可以注意一下！
                string abPath = allStr[1];
                abPath = abPath.Replace("\r", "");
                assetNameToBundleNameMap.Add(assetPath, abPath);
            }
        }
        yield return null;
    }

    public T LoadAsset<T>(string path) where T : UnityEngine.Object
    {
#if UNITY_EDITOR
        return AssetDatabase.LoadAssetAtPath<T>(path);
#else
        if(!assetNameToBundleNameMap.ContainsKey(path))
        {
            Debug.LogError("asset " + path + " is not Existed!!!");
            return null;
        }

        AssetBundle abAsset;
        string abPath = assetNameToBundleNameMap[path];
        if (!allLoadedAB.ContainsKey(abPath))
        {
            abAsset = SyncLoadAssetBundle(abPath);
        }
        else 
        {
            abAsset = allLoadedAB[abPath];
        }

        T obj = abAsset.LoadAsset<T>(path);
        return obj;

#endif
    }

    public AssetBundle SyncLoadAssetBundle(string abPath)
    {
        if (allLoadedAB.ContainsKey(abPath))
        {
            return allLoadedAB[abPath];
        }

        string abRealPath = Path.Combine(absolutePath, abPath);
        string[] allDependencies = manifest.GetAllDependencies(abPath);
        for (int i = 0; i < allDependencies.Length; i++)
        {
            if (allLoadedAB.ContainsKey(allDependencies[i]))
            {
                continue;
            }
            SyncLoadAssetBundle(allDependencies[i]);
        }

        AssetBundle ab = AssetBundle.LoadFromFile(abRealPath);
        allLoadedAB[abPath] = ab;
        return ab;
    }

    public void LoadAsset<T>(string path, Action<UnityEngine.Object> onLoaded)where T: UnityEngine.Object{

#if UNITY_EDITOR
        T obj = AssetDatabase.LoadAssetAtPath<T>(path);
        onLoaded(obj);
#else
        string abPath = assetNameToBundleNameMap[path];
        AssetBundle ab;
        if (allLoadedAB.ContainsKey(abPath))
        {
            ab = allLoadedAB[abPath];
        }
        else {
            ab = SyncLoadAssetBundle(abPath);
        }

        T obj = ab.LoadAsset<T>(path);
        onLoaded?.Invoke(obj);
        return;
#endif
    }

    public Sprite LoadSprite(string path) {
#if UNITY_EDITOR
        return AssetDatabase.LoadAssetAtPath<Sprite>(path);
#else
        AssetBundle ab = allLoadedAB[path];
        return ab.LoadAsset<Sprite>(path);
#endif

    }

    public Sprite LoadSpriteFromAtlas(string atlasPath, string spriteName)
    {
#if UNITY_EDITOR
        SpriteAtlas sa = AssetDatabase.LoadAssetAtPath<SpriteAtlas>(atlasPath);
        return sa.GetSprite(spriteName);
#else
        SpriteAtlas sa = allLoadedAB[atlasPath].LoadAsset<SpriteAtlas>(atlasPath);
        return sa.GetSprite(spriteName);
#endif
    }

    public void LoadAssetForXLua(string path, Action<UnityEngine.Object> onLoaded) {
        //LoadAsset<UnityEngine.Object>(path, onLoaded);
        LoadAsset<UnityEngine.Object>(path, (obj)=>{
            onLoaded?.Invoke(Instantiate(obj));
        });
    }

    //同步加载
    public UnityEngine.Object SyncLoadAssetForXLua(string path) { 
        return LoadAsset<UnityEngine.Object>(path);
    }
}
