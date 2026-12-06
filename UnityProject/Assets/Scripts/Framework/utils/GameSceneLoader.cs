using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class GameSceneLoader
{

    //编辑器打开场景的接口无法在游戏运行时打开，
    //然后运行时的打开场景，
    //只能通过assetbundle或者在GameSetting里面。

    //基于上述条件，我们在制作时就通过unity场景setting来加载，
    //在发布版本的时候通过assetbundle来进行加载。并且在打包时将场景setting去掉
    //这么看Unity有许多限制了。。。更多的需要自己去实现很多东西。。。
    public static void LoadScene(string sceneName, LoadSceneMode loadSceneMode = LoadSceneMode.Additive) {
#if UNITY_EDITOR
        SceneManager.LoadScene(sceneName, loadSceneMode);
        
#else
        SceneManager.LoadScene(sceneName, loadSceneMode);
#endif
    }

    public static void ExitScene(string sceneName) {
        SceneManager.UnloadScene(SceneManager.GetSceneByName(sceneName));
    }
}
