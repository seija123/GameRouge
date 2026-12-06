using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public abstract class GameMainBase : UnitySingleton<GameMainBase>
{
    // Start is called before the first frame update
    public override void Awake()
    {
        base.Awake();
        StartCoroutine(LateInit());
    }

    IEnumerator LateInit()
    {
        //Init ResManager
        yield return ResManager.Instance.InitCoroutine();
        //GameInit
        yield return OnGameInit();
    }

    protected abstract IEnumerator OnGameInit();

    // Update is called once per frame
    void Update()
    {
        ClientNetManager.Update();
        OnGameUpdate();
    }

    protected abstract void OnGameUpdate();
}
