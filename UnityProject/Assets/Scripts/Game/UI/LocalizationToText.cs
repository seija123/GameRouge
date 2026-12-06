using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

[RequireComponent(typeof(Text))]
public class LocalizationToText : MonoBehaviour
{
    public static List<LocalizationToText> localizationToTexts = new List<LocalizationToText>();
    public static Action<LocalizationToText> onLocalizationToTextAwake;

    public int id = 0;

    private void Awake()
    {
        localizationToTexts.Add(this);
        onLocalizationToTextAwake?.Invoke(this);
    }

    public void SetText(string text)
    {
        GetComponent<Text>().text = text;
    }

    private void OnDestroy()
    {
        localizationToTexts.Remove(this);
    }
}
