; QAPShellHelper.ahk
; Non-elevated helper process launched by QuickAccessPopup.exe when QAP runs as administrator.
; Enumerates the non-elevated user's File Explorer windows/tabs via Shell.Application.Windows
; (which an elevated process cannot see directly) and writes the result to a temp file,
; signaling a named Win32 event for fast, Critical-safe synchronous handoff.

#NoEnv
#NoTrayIcon
#SingleInstance, Force
DetectHiddenWindows, On
SetBatchLines, -1
ListLines, Off

; Args: 1 = Parent QAP A_ScriptHwnd (exact string, e.g. 0x1f609f0), 2 = Output UTF-8 file path
if (A_Args.Length() < 2)
	ExitApp

g_strParentTag := A_Args[1]
g_hParentWnd := A_Args[1] + 0
g_strOutFile := A_Args[2]
if (!g_hParentWnd or !StrLen(g_strOutFile))
	ExitApp

; Create manual-reset event in Local namespace (High-integrity parent can open Medium-integrity objects)
g_hDoneEvent := DllCall("kernel32\CreateEventW", "Ptr", 0, "Int", 1, "Int", 0, "WStr", "Local\QAPShellHelperDone_" . g_strParentTag, "Ptr")
if (!g_hDoneEvent)
	ExitApp

; Title our hidden script window so parent QAP can locate us by HWND
WinSetTitle, ahk_id %A_ScriptHwnd%, , % "QAPShellHelper_" . g_strParentTag

; 0x5555 = query open Explorer windows, 0x5556 = clean shutdown
OnMessage(0x5555, "OnQueryExplorers")
OnMessage(0x5556, "OnShutdownHelper")

; Auto-exit if parent QAP exits or is terminated
SetTimer, CheckParentAlive, 2000
return

CheckParentAlive:
if !DllCall("user32\IsWindow", "Ptr", g_hParentWnd)
{
	try FileDelete, %g_strOutFile%
	if (g_hDoneEvent)
		DllCall("kernel32\CloseHandle", "Ptr", g_hDoneEvent)
	ExitApp
}
return

OnShutdownHelper(wParam, lParam)
{
	global g_strOutFile, g_hDoneEvent
	try FileDelete, %g_strOutFile%
	if (g_hDoneEvent)
	{
		DllCall("kernel32\CloseHandle", "Ptr", g_hDoneEvent)
		g_hDoneEvent := 0
	}
	SetTimer, DoExitHelper, -10
	return 1
}

DoExitHelper:
ExitApp

OnQueryExplorers(wParam, lParam)
{
	global g_strOutFile, g_hDoneEvent
	strSep := Chr(31) ; Unit Separator
	strRec := Chr(30) ; Record Separator
	strOut := ""

	try
	{
		pExplorers := ComObjCreate("Shell.Application").Windows
		For pExplorer in pExplorers
		{
			strType := ""
			try strType := pExplorer.Type
			strWindowID := ""
			try strWindowID := pExplorer.HWND
			if (!StrLen(strType) and StrLen(strWindowID))
			{
				strPos := ""
				try strPos := pExplorer.Left . "|" . pExplorer.Top . "|" . pExplorer.Width . "|" . pExplorer.Height
				strLocURL := ""
				try strLocURL := pExplorer.LocationURL
				strSpecialPath := ""
				strLocName := ""
				if (!StrLen(strLocURL))
				{
					try strSpecialPath := pExplorer.Document.Folder.Self.Path
					try strLocName := pExplorer.LocationName
				}
				strLocURL := StrReplace(StrReplace(strLocURL, strSep, ""), strRec, "")
				strSpecialPath := StrReplace(StrReplace(strSpecialPath, strSep, ""), strRec, "")
				strLocName := StrReplace(StrReplace(strLocName, strSep, ""), strRec, "")
				strOut .= strWindowID . strSep . strPos . strSep . strLocURL . strSep . strSpecialPath . strSep . strLocName . strRec
			}
		}
	}

	try
	{
		oFile := FileOpen(g_strOutFile, "w", "UTF-8-RAW")
		if IsObject(oFile)
		{
			oFile.Write(strOut)
			oFile.Close()
		}
	}

	if (g_hDoneEvent)
		DllCall("kernel32\SetEvent", "Ptr", g_hDoneEvent)
	return 1
}
