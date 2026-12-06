using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class UI_SceneObjFollower : MonoBehaviour
{
    private Transform target;
    new private Camera camera = null;
    private Vector3 offset = Vector3.zero;

    public void SetTarget(GameObject obj, float offsetY = 0) {
        if (obj == null)
        {
            enabled = false;
            target = null;
            return;
        }
        target = obj.transform;
        enabled = true;
        offset = new Vector3(0, offsetY);
    }

    private void Awake()
    {
        camera = Camera.main;
    }

    private void FollowTarget() { 
        if (target == null)
        {
            return;
        }

        transform.position = camera.WorldToScreenPoint(target.position + offset);
    }

    // Update is called once per frame
    void Update()
    {
        FollowTarget();
    }
}
