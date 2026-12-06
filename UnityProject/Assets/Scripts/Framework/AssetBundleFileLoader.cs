using System;
using System.Collections;
using System.IO;
using UnityEngine;
using UnityEngine.Networking;

public class AssetBundleFileLoader : UnitySingleton<AssetBundleFileLoader>
{

    public void LoadAssetBundle(string path, Action<AssetBundle> onCompleted) {
        StartCoroutine(LoadAssetBundleReturnIEnumerator(path, onCompleted));
    }


    //每个对应的WebRequest都有对应的DownloadHandler。
    public IEnumerator LoadAssetBundleReturnIEnumerator(string path, Action<AssetBundle> onCompleted) {
        Debug.Log(path);
        //Debug.Log(Path.Combine(Application.streamingAssetsPath, path));

        UnityWebRequest request = UnityWebRequestAssetBundle.GetAssetBundle(Application.streamingAssetsPath +"/"+ path);
        yield return request.SendWebRequest();
        
        DownloadHandlerAssetBundle dhab = request.downloadHandler as DownloadHandlerAssetBundle;
        if (!dhab.isDone) {
            Debug.Log(dhab.error);
            Debug.Log("Load Failed !!!!");
        }
        
        onCompleted(dhab.assetBundle);

        Debug.Log("Load Done!!!" + path);
    }

    public void LoadFile(string path, Action<string> onCompleted) {
        StartCoroutine(LoadFileReturnIEnumerator(path, onCompleted));
    }

    public IEnumerator LoadFileReturnIEnumerator(string path, Action<string> onCompleted) {

        UnityWebRequest request = UnityWebRequest.Get(Path.Combine(Application.streamingAssetsPath, path));
        yield return request.SendWebRequest();

        onCompleted?.Invoke(request.downloadHandler.text);
    
    }
}
