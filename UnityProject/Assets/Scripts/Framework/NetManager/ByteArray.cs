using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class ByteArray {

    const int DEFAULT_SIZE = 1024;
    int initSize = 0;

    public byte[] bytes;
    public int readIdx;
    public int writeIdx;

    private int capacity = 0;

    public int remain { get{ return capacity - writeIdx; } }

    public int Length{
        get{return writeIdx - readIdx;}
    }

    public ByteArray(byte[] defaultBytes)
    {
        bytes = defaultBytes;
        readIdx = 0;
        writeIdx = defaultBytes.Length;

        initSize = writeIdx;
        capacity = writeIdx;
    }

    public ByteArray(int size = DEFAULT_SIZE)
    {
        bytes = new byte[size];
        readIdx  = 0;
        writeIdx = 0;
        initSize = size;
        capacity = size;

    }

    public void ReSize(int size)
    {
        if(size <= Length) return;
        if(size <= initSize) return;

        int n = 1;
        while(n < size) n*=2;
        capacity = n;
        byte[] newBytes = new byte[capacity];
        Array.Copy(bytes, readIdx, newBytes, 0, writeIdx - readIdx);
        bytes = newBytes;
        writeIdx = Length;
        readIdx = 0;

    }

    public void CheckAndMoveBytes()
    {
        if(Length < 8)
        {
            MoveBytes();
        }

    }

    public void MoveBytes()
    {
        if(Length > 0)
        {
            Array.Copy(bytes, readIdx, bytes, 0, Length);
        }

        writeIdx = Length;
        readIdx = 0;
    }

    public int Write(byte[] bs, int offset, int count){
        if(remain < count)
        {
            ReSize(Length + count);
        }
        Array.Copy(bs, offset, bytes, writeIdx, count);
        writeIdx += count;

        return count;
    }

    public int Read(byte[] bs, int offset, int count){
        count = Math.Min(count, Length);
        Array.Copy(bytes, readIdx, bs, offset, count);
        readIdx += count;
        CheckAndMoveBytes();
        return count;
    }

    public Int16 ReadInt16(){
        if(Length < 2) return 0;
        Int16 ret = (Int16)((bytes[readIdx + 1] << 8) | bytes[readIdx]);
        readIdx += 2;
        CheckAndMoveBytes();
        return ret;

    }

    public Int32 ReadInt32(){
        if(Length < 4) return 0;
        Int32 ret = (Int32)((bytes[readIdx + 1] << 24) | 
                            (bytes[readIdx + 1] << 16) |
                            (bytes[readIdx + 1] << 8)  |
                            bytes[readIdx]);
        readIdx += 4;
        CheckAndMoveBytes();
        return ret;

    }

    public override string ToString()
    {
        return BitConverter.ToString(bytes, readIdx, Length);
    }

    public string Debug()
    {
        return string.Format("readIdx({0}), writeIdx({1}),bytes({2})", readIdx, writeIdx, BitConverter.ToString(bytes, 0, bytes.Length));
    }

}
    

