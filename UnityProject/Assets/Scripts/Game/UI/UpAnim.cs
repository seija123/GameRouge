using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class UpAnim : MonoBehaviour
{
    public float speed = 10;

    new private Camera camera;

    public Vector3 worldPos;

    private float yAccumulate;
    void Awake()
    {
        camera = Camera.main;
    }

    // Update is called once per frame
    void Update()
    {   
        yAccumulate = yAccumulate + speed * Time.deltaTime;
        //worldPos = worldPos + Vector3.up * speed * Time.deltaTime;
        transform.position = camera.WorldToScreenPoint(worldPos);
        transform.position = transform.position + new Vector3(0, yAccumulate, 0);
    }

    public void Reset()
    {
        yAccumulate = 0;
    }
}
