using System;
using System.Windows;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using Unity.Mathematics;
using static UnityEngine.Networking.UnityWebRequest;

public class LogContent {
    public string condition;
    public string callStack;
    public LogType logType;

    public int showType = 1;

    public string GetDesc() {
        string result = "[" + logType.ToString() + "]:  " + condition;

        if (logType == LogType.Exception || logType == LogType.Error) {
            result = "<color=#FF0000>" + result + "</color>";
        }

        if (showType == 0)
        {
            result = result + "\n" + callStack;
        }

        return result;
    }
}


public class GameConsole : UnitySingleton<GameConsole>
{
    public bool isVisible = true;
    public bool showLog = true;
    public bool showException = true;
    public bool showWarning = true;

    public int maxLogCount = 100;

    public bool isPauseChangeUI = false;

    private Rect windowRect = new Rect(0, 0, Screen.width, Screen.height);
    GUIStyle logLabelFont = new GUIStyle();

    private List<LogContent> logs = new List<LogContent>();

    List<string> allExcutedCommand = new List<string>();

    private float frameLastTime = 0;
    private float fps = 0;
    private float showFps = 0;

    public Action<string> onInput;

    public bool isShow = true;

    private void Start()
    {
        logLabelFont.fontSize = 24;

        Application.logMessageReceived += OnLogMessageReceived;

        InvokeRepeating("UpdateFps", 0f, 0.5f);
    }

    private void UpdateFps() { 
        showFps = fps;
    }

    private void OnLogMessageReceived(string condition, string callStack, LogType logType)
    {
        if (isPauseChangeUI)
        {
            return;
        }

        if (logType == LogType.Exception && showException == false) {
            return;
        }

        if (logType == LogType.Warning && showWarning == false)
        {
            return;
        }

        if (logType == LogType.Log && showLog == false)
        {
            return;
        }

        LogContent logContent = new LogContent();
        logContent.condition = condition;
        logContent.callStack = callStack;
        logContent.logType = logType;
        //�������������
        logs.Add(logContent);
        if (logs.Count >= maxLogCount)
        {
            logs.RemoveAt(0);
        }

    }

    private void Update()
    {
        if (!isShow)
        {
            return;
        }
        fps = 1 / (Time.realtimeSinceStartup - frameLastTime);
        frameLastTime = Time.realtimeSinceStartup;
    }

    private void OnGUI()
    {
        if (!isShow) {
            return;
        }

        if (isVisible)
        {
            windowRect = new Rect(0, 0, Screen.width, Screen.height);
            GUILayout.Window(0, windowRect, ShowLogWindow, "Console");
        }
        else
        {
            if (GUILayout.Button("OpenConsole", GUILayout.MaxWidth(100), GUILayout.MaxHeight(50)))
            {
                isVisible = true;
            }
        }

        GUIStyle fontSize = new GUIStyle();
        fontSize.fontSize = 36;
        GUILayout.Label("<color=#FF0000>fps:" + showFps.ToString("0.00") + "</color>", fontSize);
    }


    string[] toggles = { "showStack", "hideStack" };
    string inputText = "";
    Vector2 scrollPosition = Vector2.zero;

    private void ShowLogWindow(int windowID)
    {

        GUILayout.BeginHorizontal();
        if (GUILayout.Button("Clear", GUILayout.MaxWidth(100), GUILayout.MaxHeight(50)))
        {
            logs.Clear();
        }
        if (GUILayout.Button("Close", GUILayout.MaxWidth(100), GUILayout.MaxHeight(50)))
        {
            isVisible = false;
        }
        GUILayout.EndHorizontal();

        GUILayout.BeginHorizontal();
        GUIStyle toggleStyle = new GUIStyle(GUI.skin.toggle);
        toggleStyle.fontSize = 18;
        showLog = GUILayout.Toggle(showLog, "showLog", toggleStyle);
        showException = GUILayout.Toggle(showException, "showException", toggleStyle);
        showWarning = GUILayout.Toggle(showWarning, "showWarning", toggleStyle);
        isPauseChangeUI = GUILayout.Toggle(isPauseChangeUI, "isPauseChangeUI", toggleStyle);
        GUILayout.EndHorizontal();

        scrollPosition = GUILayout.BeginScrollView(scrollPosition);
        foreach (var log in logs)
        {
            if (!showLog && log.logType == LogType.Log)
            {
                continue;
            }

            if (!showException && log.logType == LogType.Exception)
                continue;

            if (!showWarning && log.logType == LogType.Warning)
            { continue; }

            GUILayout.Label(log.GetDesc(), logLabelFont);
            GUILayout.BeginHorizontal();
            log.showType = GUILayout.Toolbar(log.showType, toggles, GUILayout.MaxWidth(200), GUILayout.MaxHeight(80));
            if (GUILayout.Button("Copy", GUILayout.MaxWidth(100), GUILayout.MaxHeight(50)))
            {
                GUIUtility.systemCopyBuffer = log.GetDesc();
            }
            GUILayout.EndHorizontal();
        }
        GUILayout.EndScrollView();

        GUILayout.BeginHorizontal();
        GUIStyle textStyle = new GUIStyle(GUI.skin.textField);
        if (inputText.Length > 70)
        {
            textStyle.fontSize = Math.Max(32 - (inputText.Length - 70) / 2, 16);
        }
        else
        {
            textStyle.fontSize = 32;
        }
        
        textStyle.fixedWidth = Screen.width - 100;
        inputText = GUILayout.TextField(inputText, textStyle, GUILayout.MaxHeight(100));
        if (Input.GetKeyDown(KeyCode.KeypadEnter) || GUILayout.Button("Enter", GUILayout.MaxWidth(100), GUILayout.MaxHeight(50)) )
        {
            Debug.Log("Input Command:  " + inputText);
            onInput?.Invoke(inputText);
            allExcutedCommand.Add(inputText);
            inputText = string.Empty;
        }

        if (Input.GetKeyDown(KeyCode.UpArrow))
        {
            if (allExcutedCommand.Count > 0)
            {
                inputText = allExcutedCommand[allExcutedCommand.Count - 1];
                allExcutedCommand.RemoveAt(allExcutedCommand.Count - 1);
            }
        }


        GUILayout.EndHorizontal();

    }
    
}
