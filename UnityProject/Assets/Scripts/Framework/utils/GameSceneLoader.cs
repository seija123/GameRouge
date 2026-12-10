using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class GameSceneLoader
{
    public static void LoadScene(string sceneName, LoadSceneMode loadSceneMode = LoadSceneMode.Additive) {
#if UNITY_EDITOR
        SceneManager.LoadScene(sceneName, loadSceneMode);
        
#else
        SceneManager.LoadScene(sceneName, loadSceneMode);
#endif
    }

    public static void ExitScene(string sceneName) {
        SceneManager.UnloadSceneAsync(SceneManager.GetSceneByName(sceneName));
    }

    public static void ExitScene(string sceneName, Action<AsyncOperation> callback) {
        var handle = SceneManager.UnloadSceneAsync(SceneManager.GetSceneByName(sceneName));
        handle.completed += callback;
    }
}
