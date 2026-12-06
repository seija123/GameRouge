//#undef UNITY_EDITOR

using System.Collections.Generic;
using System.Collections;
using UnityEngine;
using System.IO;
using System;
using UnityEngine.Networking;
using UnityEditor;

//关于资源打包的问题，后续打算上架steam，具体更新流程未可知，看着网上需要下载一个steamSdk，现在暂时都先用steamingAsset进行打包吧。。。

public class ResManagerNew : UnitySingleton<ResManagerNew>
{
    AssetBundleManifest manifest;

    Dictionary<string, string> assetNameToBundleNameMap = new Dictionary<string, string>();

    Dictionary<string, AssetBundle> allLoadedAB = new Dictionary<string, AssetBundle>();

    List<string> loadingAssetBundle = new List<string>();

    Dictionary<string, Action<UnityEngine.Object>> waitLoadAssets = new Dictionary<string, Action<UnityEngine.Object>>();

    string absolutePath = Application.streamingAssetsPath;//+ "/assets";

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
        //先直接加载所有的ab包。。。
        yield return LoadAllAssetBundles();
#endif
    }

    private IEnumerator LoadAllAssetBundles()
    {
        string[] allABPath = manifest.GetAllAssetBundles();
        Dictionary<string, AssetBundle> allAB = new Dictionary<string, AssetBundle>();
        foreach (var item in allABPath)
        {
            Debug.Log(item);
            //资产隐射表包去掉，因为已经加载过了。
            if (item == "assets/editor/assetbundletools/config/abmaptable.txt.assetbundle")
            {
                continue;
            }

            AssetBundle ab = AssetBundle.LoadFromFile(Path.Combine(absolutePath, item));
            Debug.Log(item);
            Debug.Log(ab);
            if (ab != null)
            {
                allAB[item] = ab;
            }
        }

        Debug.Log("InitMap!!!!!!!!!!!!!!!!!!!!!");
        foreach (var item in assetNameToBundleNameMap)
        {
            //Debug.Log(item.Key);
            allLoadedAB.Add(item.Key, allAB[item.Value]);
        }

        Debug.Log("End!!!!!!!!!!!!!!!!!");
        yield return null;
    }

    private IEnumerator LoadABManifestCoroutine()
    {
        //absolutePath
        AssetBundle manifestAB = AssetBundle.LoadFromFile(Path.Combine(Application.streamingAssetsPath, "AssetBundle"));
        Debug.Log(manifestAB);
        foreach (var item in manifestAB.GetAllAssetNames())
        {
            Debug.Log(item);
        }
        if (manifestAB != null)
        {
            manifest = manifestAB.LoadAsset<AssetBundleManifest>("assetbundlemanifest");
        }
        Debug.Log(manifest);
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
            Debug.LogError(path + " is not Existed!!!");
            return null;
        }

        string abPath = assetNameToBundleNameMap[path];

        if (!allLoadedAB.ContainsKey(path))
        {
            Debug.LogError(path + "'s AssetBundle is not Loaded!!!");
            return null;
        }

        AssetBundle abAsset = allLoadedAB[path];
        T obj = abAsset.LoadAsset<T>(path);
        return obj;

#endif
    }

    public void LoadAsset<T>(string path, Action<UnityEngine.Object> onLoaded)where T: UnityEngine.Object{

#if UNITY_EDITOR
        T obj = AssetDatabase.LoadAssetAtPath<T>(path);
        onLoaded(obj);
#else
        Debug.Log("load asset " + path);
        string abPath = assetNameToBundleNameMap[path];

        if (IsAssetBundleLoading(abPath)) {
            Debug.Log("Asset is loading!!!");
            waitLoadAssets.Add(path, onLoaded);
            return;
        }

        if (allLoadedAB.ContainsKey(abPath))
        {
            AssetBundle ab = allLoadedAB[abPath];
            T obj = ab.LoadAsset<T>(path);
            onLoaded?.Invoke(obj);
            return;
        }
        else {
            StartCoroutine(LoadABAndAsset<T>(abPath, path, onLoaded));
        }
#endif
    }

    //在多重Sprite中加载单个Sprite
    public Sprite LoadSubSpriteInMultipleSprite(string path, string name) {
#if UNITY_EDITOR
        UnityEngine.Object[] sprites = AssetDatabase.LoadAllAssetsAtPath(path);
        for (int i = 0;i < sprites.Length;i++)
        {
            if (sprites[i].name == name) {
                return sprites[i] as Sprite;
            }
        }
        return null;
#else
        AssetBundle ab = allLoadedAB[path];
        UnityEngine.Object[] sprites = ab.LoadAssetWithSubAssets(path);
        for (int i = 0;i < sprites.Length;i++)
        {
            if (sprites[i].name == name) { 
                return sprites[i] as Sprite;
            }
        }
        return null;
#endif

    }

    //加载精灵的时候一定要制定范型参数为Sprite才可以。。。
    public Sprite LoadSprite(string path) {
#if UNITY_EDITOR
        return AssetDatabase.LoadAssetAtPath<Sprite>(path);
#else
        AssetBundle ab = allLoadedAB[path];
        Debug.Log(path);
        Debug.Log(ab);
        return ab.LoadAsset<Sprite>(path);
#endif

    }

    //异步加载, 这个先都做成同步的了。。。
    public void LoadAssetForXLua(string path, Action<UnityEngine.Object> onLoaded) {
        //LoadAsset<UnityEngine.Object>(path, onLoaded);
        UnityEngine.Object obj = LoadAsset<UnityEngine.Object>(path);
        onLoaded?.Invoke(Instantiate(obj));
    }

    //同步加载
    public UnityEngine.Object SyncLoadAssetForXLua(string path) { 
        return LoadAsset<UnityEngine.Object>(path);
    }

    private string GetAssetBundlePathByAssetPath(string assetPath) {
        if (!assetNameToBundleNameMap.ContainsKey(assetPath)) {
            return string.Empty;
        }
        return assetNameToBundleNameMap[assetPath];
    }

    private void Update() {
        //然后每一帧去加载一个！！！
        foreach (var keyValue in waitLoadAssets)
        {
            Debug.Log("start load what wait to load asset " + keyValue.Key + " !!!!!");
            string abPath = GetAssetBundlePathByAssetPath(keyValue.Key);
            if (allLoadedAB.ContainsKey(abPath))
            {
                AssetBundle ab = allLoadedAB[abPath];
                UnityEngine.Object obj = ab.LoadAsset<UnityEngine.Object>(keyValue.Key);
                keyValue.Value?.Invoke(obj);
                waitLoadAssets.Remove(keyValue.Key);
                Debug.Log("Loaded waitting assets!!!");
                break;
            }
        }
    }

    private bool IsAssetBundleLoading(string assetBundleName) { 
        return loadingAssetBundle.Contains(assetBundleName);
    }

    private IEnumerator LoadABAndAsset<T>(string abPath, string path, Action<T> onLoaded)where T: UnityEngine.Object  {

        Debug.Log(abPath + " is waiting to load!");
        loadingAssetBundle.Add(abPath);

        using (UnityWebRequest abWebRequest = UnityWebRequestAssetBundle.GetAssetBundle(absolutePath + "/" + abPath))
        {
            yield return abWebRequest.SendWebRequest();

            AssetBundle ab = DownloadHandlerAssetBundle.GetContent(abWebRequest);

            if (ab != null)
            {
                //assetobundle is loaded
                allLoadedAB[abPath] = ab; 
                loadingAssetBundle.Remove(abPath);

                T obj = ab.LoadAsset<T>(path);

                onLoaded?.Invoke(obj);
            }
        }

    }
}
