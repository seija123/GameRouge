using System.Runtime.InteropServices.ComTypes;
using System.Net.Sockets;
using System.Collections.Generic;
using UnityEngine;
using System;
using System.Linq;

public static class ClientNetManager
{
    static Socket socket;
    static ByteArray readBuff;
    static Queue<ByteArray> writeQueue;
    private static Dictionary<NetEvent, EventListener> eventListeners = new Dictionary<NetEvent, EventListener>();
    private static Dictionary<string, MsgBaseListener> msgListeners = new Dictionary<string, MsgBaseListener>();
    private static bool isClosing = false;

    public static void AddEventListener(NetEvent netEvent, EventListener listener){
        if(eventListeners.ContainsKey(netEvent))
        {   
            eventListeners[netEvent] += listener;
        }else
        {
            eventListeners[netEvent] = listener;
        }
    }

    public static void RemoveEventListener(NetEvent netEvent, EventListener listener)
    {
        if(eventListeners.ContainsKey(netEvent))
        {
            eventListeners[netEvent] -= listener;
            if(eventListeners[netEvent] == null)
            {
                eventListeners.Remove(netEvent);
            }
        }
    }

    public static void FireEvent(NetEvent netEvent, string err)
    {
        if(eventListeners.ContainsKey(netEvent))
        {
            eventListeners[netEvent](err);
        }
    }

    public static void AddMsgListener(string msgName, MsgBaseListener listener)
    {   
        if(msgListeners.ContainsKey(msgName))
        {   
            msgListeners[msgName] += listener;
        }else
        {
            msgListeners.Add(msgName, listener);
        }
    }

    public static void RemoveMsgListener(string msgName, MsgBaseListener listener){
        if(msgListeners.ContainsKey(msgName))
        {   
            msgListeners[msgName] -= listener;
            if(msgListeners[msgName] == null)
            {
                msgListeners.Remove(msgName);
            }
        }

    }


    public static void FireMsg(string msgName, MsgBase msgBase){
        if(msgListeners.ContainsKey(msgName))
        {
            msgListeners[msgName](msgBase);
        }
    }


    

    static bool isConnecting = false;

    public static void Connect(string ip, int port){
        if(socket != null && socket.Connected)
        {
            Debug.Log("Connect Fail, Already Connected!");
            return;
        }

        if(isConnecting)
        {
            Debug.Log("Connect Fail, connecting");
            return;
        }
        InitState();
        socket.NoDelay = true;

        isConnecting = true;
        socket.BeginConnect(ip, port, ConnectCallBack, socket);

    }

    static List<MsgBase> msgList = new List<MsgBase>();

    static int msgCount = 0;
    readonly static int MAX_MESSAGE_FIRE = 10;

    public static bool isUsePing = true;

    public static int pingInterval = 30;

    static float lastPingTime = 0;

    static float lastPongTime = 0;

    private static void InitState()
    {
        socket = new Socket(AddressFamily.InterNetwork, SocketType.Stream, ProtocolType.Tcp);
        readBuff = new ByteArray();
        writeQueue = new Queue<ByteArray>();
        isConnecting = false;
        isClosing = false;

        msgList  = new List<MsgBase>();
        msgCount = 0;

        lastPingTime = Time.time;
        lastPongTime = Time.time;

        if(!msgListeners.ContainsKey("MsgPong"))
        {
            AddMsgListener("MsgPong", OnMsgPong);
        }
    }

    private static void OnMsgPong(MsgBase msgBase){
        lastPongTime = Time.time;
    }

    private static void ConnectCallBack(IAsyncResult asyncResult)
    {
        try{    
            Socket socket = asyncResult.AsyncState as Socket;
            socket.EndConnect(asyncResult);
            isConnecting = false;
            Debug.Log("Socket Connect Success");
            FireEvent(NetEvent.ConnectSucc, "");
            
            socket.BeginReceive(readBuff.bytes, readBuff.writeIdx, readBuff.remain, 0, ReceiveCallBack, socket);

        }catch(SocketException ex){
            Debug.Log("Socket Connect Fail:" + ex.ToString());
            FireEvent(NetEvent.ConnectFail, "");
            isConnecting = false;
        }
    }

    private static void ReceiveCallBack(IAsyncResult asyncResult)
    {
        try{
            Socket socket = asyncResult.AsyncState as Socket;
            int count = socket.EndReceive(asyncResult);
            
            if(count == 0)
            {
                Close();
                return;
            }

            readBuff.writeIdx += count;

            OnReceiveData();

            if(readBuff.remain < 8)
            {
                readBuff.MoveBytes();
                readBuff.ReSize(readBuff.Length * 2);
            }

            socket.BeginReceive(readBuff.bytes, readBuff.writeIdx, readBuff.remain, 0, ReceiveCallBack, socket);

        }
        catch(Exception ex)
        {
            Debug.Log(ex.ToString());
        }
    }

    private static void OnReceiveData(){
        if(readBuff.Length <= 2)
        {
            return;
        }

        int readIdx = readBuff.readIdx;
        byte[] bytes = readBuff.bytes;
        Int16 bodyLength = (Int16)((bytes[readIdx + 1] << 8) | (bytes[readIdx]));
        readBuff.readIdx += 2;

        if(bodyLength > readBuff.Length)
            return;

        int nameCount = 0; 
        string protoName = MsgBase.DecodeName(readBuff.bytes, readBuff.readIdx, out nameCount);

        if(string.IsNullOrEmpty(protoName))
        {
            Debug.Log("OnReceiveData MsgBase.DecodeName fail");
            return;
        }

        readBuff.readIdx += nameCount;

        int bodyCount = bodyLength - nameCount;
        MsgBase msgBase = MsgBase.Decode(protoName, readBuff.bytes, readBuff.readIdx, bodyCount);

        readBuff.readIdx += bodyCount;
        readBuff.CheckAndMoveBytes();

        lock(msgList){
            msgList.Add(msgBase);
        }

        msgCount++;

        if(readBuff.Length > 2)
        {
            OnReceiveData();
        }

    }


    public static void Close(){
        if(socket == null || !socket.Connected)
        {
            return;
        }

        if(isClosing)
        {
            return;
        }

        if(writeQueue.Count > 0)
        {
            isClosing = true;
        }else{
            socket.Close();
            FireEvent(NetEvent.Close, "");
        }
    }

    public static void Send(MsgBase msgBase){
        if(socket == null || !socket.Connected)
        {
            return;
        }

        if(isConnecting)
        {
            return;
        }

        if(isClosing)
        {
            return;
        }

        byte[] nameBytes = MsgBase.EncodeName(msgBase);
        byte[] bodyBytes = MsgBase.Encode(msgBase);
        Int16 len = (Int16)(nameBytes.Length + bodyBytes.Length);
        byte[] sendBytes = new byte[len + 2];
        sendBytes[0] = (byte)(len%256);
        sendBytes[1] = (byte)(len/256);

        Array.Copy(nameBytes, 0, sendBytes, 2, nameBytes.Length);
        Array.Copy(bodyBytes, 0, sendBytes, nameBytes.Length + 2, bodyBytes.Length);

        ByteArray byteArray = new ByteArray(sendBytes);

        int count = 0;
        lock(writeQueue){
            writeQueue.Enqueue(byteArray);
            count = writeQueue.Count;
        }
        if(count == 1){
            socket.BeginSend(sendBytes, 0, sendBytes.Length, 0, SendCallBack, socket);
        }

    }

    private static void SendCallBack(IAsyncResult ar){
        Socket s = ar.AsyncState as Socket;
        int count = s.EndSend(ar);

        ByteArray ba;
        lock(writeQueue){
            if (writeQueue.Count == 0) {
                return;
            }
            ba = writeQueue.First();
        }
        ba.readIdx += count;

        if(ba.Length == 0){
            lock(writeQueue){
                writeQueue.Dequeue();
                if(writeQueue.Count > 0) { 
                    ba = writeQueue.First(); 
                }
                
            }
        }

        if(ba != null)
        {
           socket.BeginSend(ba.bytes, ba.readIdx, ba.Length, 0, SendCallBack, socket); 
        }
        else if(isClosing){
            socket.Close();
        }

    }

    public static void Update() {
        MsgUpdate();
        PingUpdate();
    }

    public static void MsgUpdate(){
        if(msgCount == 0)
        {
            return;
        }

        for(int i = 0; i < MAX_MESSAGE_FIRE; i++){
            MsgBase msgBase = null;
            lock(msgList){
                if(msgList.Count > 0)
                {
                    msgBase = msgList[0];
                    msgList.RemoveAt(0);
                    msgCount--;
                }
            }

            if(msgBase != null){
                FireMsg(msgBase.protoName, msgBase);
            }else{

                break;
            }
        }
    }

    private static void PingUpdate()
    {
        if(!isUsePing)
        {
            return;
        }

        if(Time.time > lastPingTime + pingInterval)
        {
            Send(new MsgPing());
            lastPingTime = Time.time;
        }

        if(Time.time > lastPongTime + pingInterval*4)
        {
            Close();
        }

    }

}

public delegate void EventListener(string err);

public delegate void MsgBaseListener(MsgBase msgBase);

public enum NetEvent{
    ConnectSucc = 1,
    ConnectFail = 2,
    Close = 3,
}