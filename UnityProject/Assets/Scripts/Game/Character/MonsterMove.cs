using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//[RequireComponent(typeof(CharacterController))]
public class MonsterMove : MonoBehaviour
{
    public Action onMoveEnd;
    public Vector3 targetPosition;
    public Transform targetTrans;

    public float speed = 5f;

    float minDistance = 0.5f;

    CharacterController cc;

    enum MoveState
    {
        Idel,
        Move
    }
    MoveState moveState = MoveState.Idel;

    public void MoveTo(Vector3 position, float minDistance)
    {
        targetTrans = null;
        targetPosition = position;
        this.minDistance = minDistance;
        moveState = MoveState.Move;
    }

    public void MoveToTarget(GameObject gObj, float minDistance) {
        targetTrans = gObj.transform;
        this.minDistance = minDistance;
        moveState = MoveState.Move;
    }

    public void StopMove() { 
        moveState = MoveState.Idel;
        targetTrans = null;
    }

    void Awake()
    {
        cc = GetComponent<CharacterController>();
        if (cc == null) {
            cc = gameObject.AddComponent<CharacterController>();
        }
    }

    // Update is called once per frame
    void Update()
    {
        if (cc == null)
        {
            return;
        }

        if (moveState == MoveState.Idel)
        {
            return;
        }

        Vector3 targetPosition = targetTrans == null ? this.targetPosition : targetTrans.position;

        if (Vector3.Distance(transform.position, targetPosition) <= minDistance)
        {
            moveState = MoveState.Idel;
            onMoveEnd?.Invoke();
            targetTrans = null; 
            return;
        }

        Vector3 dir = (targetPosition - transform.position).normalized;
        dir = new Vector3(dir.x, 0, dir.z);
        cc.Move(dir * speed * Time.deltaTime);
        transform.LookAt(targetPosition);
        transform.eulerAngles = new Vector3(0, transform.eulerAngles.y, 0);
        transform.position = new Vector3(transform.position.x, 0, transform.position.z);
    }
}
