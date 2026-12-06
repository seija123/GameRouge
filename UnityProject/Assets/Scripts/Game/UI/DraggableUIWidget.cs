using System;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

public class DraggableUIWidget : MonoBehaviour, IDragHandler,  IPointerDownHandler, IPointerUpHandler
{
    public Action<PointerEventData> onStartDrag;
    public Action<PointerEventData> onDrag;
    public Action<PointerEventData> onDragEnd;

    //如果外部想要完全重写掉ui移动的话，就把这个设置为true！
    [HideInInspector]
    public bool isCustomMove = false;

    //对ugui不是很了解所以。。。先保证ui的锚点为左下角为前提使用这个组件
    public void OnDrag(PointerEventData eventData) {
        MovingUI(eventData);
        onDrag?.Invoke(eventData);
    }

    private void MovingUI(PointerEventData eventData) { 
        if (isCustomMove)
        {
            return;
        }

        transform.position = eventData.position;
    }

    public void OnPointerDown(PointerEventData eventData)
    {
        onStartDrag?.Invoke(eventData);
    }

    //IPointerUpHandler这个接口要被unity调用一定要实现 IPointerDownHandler接口！！！！
    public void OnPointerUp(PointerEventData eventData)
    {
        onDragEnd?.Invoke(eventData);
    }
}
