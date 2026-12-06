using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;


public class TestAnimation : MonoBehaviour
{
    public void Awake()
    {
        Debug.Log("AwakeAwakeAwakeAwake"); //GetComponent<Animation>().Play();
    }

    private void Start()
    {
        Sprite s = ResManager.Instance.LoadSprite("Assets/GameRes/UI/Common/image/itemQualityFrame1.png");
        Debug.Log(s);
        //this.GetComponent<Image>().sprite = s; 
        transform.GetChild(0).GetComponent<Text>().text = "hehehe1";
        GetComponent<Animation>().Play();
        Button b = GetComponent<Button>();

    }
}
