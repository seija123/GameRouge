using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;


public class TestAnimation : MonoBehaviour
{
    private AssetLoader<Sprite> spriteLoader;

    private void OnDestroy()
    {
        if (spriteLoader != null)
        {
            spriteLoader.Release();
        }
    }

    public void Awake()
    {
        Debug.Log("AwakeAwakeAwakeAwake"); //GetComponent<Animation>().Play();
    }

    private void Start()
    {
        spriteLoader = ResManager.Instance.LoadSprite("Assets/GameRes/UI/Common/image/itemQualityFrame1.png");
        Debug.Log(spriteLoader.TAsset);
        //this.GetComponent<Image>().sprite = s; 
        transform.GetChild(0).GetComponent<Text>().text = "hehehe1";
        GetComponent<Animation>().Play();
        Button b = GetComponent<Button>();

    }
}
