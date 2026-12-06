using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Profiling;
using UnityEngine.UI;

public class Test112 : MonoBehaviour
{
    // Start is called before the first frame update
    void Start()
    {
        GetComponent<Dropdown>().AddOptions(new List<String>{ "hdhsad", "dsaadfas" });
    }

    // Update is called once per frame
    void Update()
    {

    }
}
