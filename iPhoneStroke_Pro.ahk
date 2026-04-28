; iPhone Stroke Pro v23 - Windows 11 Native Edition
#NoEnv
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
FileEncoding, UTF-8

; --- 初始化變數 ---
Global CurrentCode := ""
Global Db := []
Global Phrases := {}
Global Candidates := []
Global StrokeMap := {"7": "一", "8": "丨", "9": "丿", "4": "丶", "5": "乙"}
Global TransMap := {"7": "7", "8": "8", "9": "9", "4": "5", "5": "4"}
Global CoreWords := ["快", "我", "真", "的", "一", "是", "有", "在", "日", "也", "懂", "忙"]

; --- 載入詞庫與詞組 ---
SplashTextOn, 300, 100, 啟動中, 正在讀取最齊全字數詞庫...
IfExist, Zi-Ma-Biao2.txt
{
    Loop, Read, Zi-Ma-Biao2.txt
    {
        Line := StrSplit(A_LoopReadLine, A_Tab)
        if (Line.MaxIndex() >= 2)
            Db.Push({c: Trim(Line[1]), k: Trim(Line[2])})
    }
}
IfExist, word_phrases.txt
{
    Loop, Read, word_phrases.txt
    {
        Line := Trim(A_LoopReadLine)
        if (Line != "") {
            FirstChar := SubStr(Line, 1, 1)
            Rest := SubStr(Line, 2)
            if !Phrases.HasKey(FirstChar)
                Phrases[FirstChar] := []
            Phrases[FirstChar].Push(Rest)
        }
    }
}
SplashTextOff

; --- UI 介面設計 (仿 iPhone 佈局) ---
Gui, +AlwaysOnTop -Caption +ToolWindow +LastFound
Gui, Color, D1D4D9
Gui, Font, S15, Segoe UI

; 顯示當前輸入筆畫
Gui, Add, Text, x10 y10 w280 h35 vStrokeDisp Center +BackgroundWhite +0x200, 
; 候選字區 (前5個)
Gui, Font, S18
Gui, Add, Text, x10 y50 w280 h50 vCandDisp Center +BackgroundWhite +0x200, 

; 模擬鍵盤
Gui, Font, S20 Bold
Gui, Add, Button, x10 y110 w90 h60 gPress7, 一`n7
Gui, Add, Button, x105 y110 w90 h60 gPress8, 丨`n8
Gui, Add, Button, x200 y110 w90 h60 gPress9, 丿`n9
Gui, Add, Button, x10 y175 w90 h60 gPress4, 丶`n4
Gui, Add, Button, x105 y175 w90 h60 gPress5, 乙`n5
Gui, Add, Button, x200 y175 w90 h60 gDelete, ⌫

; 功能列
Gui, Font, S12
Gui, Add, Button, x10 y245 w60 h45 gShowEmoji, 😊
Gui, Add, Button, x75 y245 w150 h45 gSpaceKey, 空格
Gui, Add, Button, x230 y245 w60 h45 gReset, 重設

Gui, Show, xCenter y0 w300 h300, iPhone IME Pro
return

; --- 輸入邏輯 ---
UpdateUI:
    Visual := ""
    Loop, Parse, CurrentCode
    {
        for k, v in StrokeMap {
            if (TransMap[k] == A_LoopField) {
                Visual .= v
                break
            }
        }
    }
    GuiControl,, StrokeDisp, %Visual%
    
    ; 搜尋候選字
    Candidates := []
    if (CurrentCode != "") {
        TempList := []
        ; 處理 484/585 容錯邏輯
        SearchCode := CurrentCode
        For Each, Item in Db {
            Match := false
            if (SearchCode == "585" && (SubStr(Item.k, 1, 3) == "558" || SubStr(Item.k, 1, 3) == "585"))
                Match := true
            else if (SubStr(Item.k, 1, StrLen(SearchCode)) == SearchCode)
                Match := true
            
            if (Match)
                TempList.Push(Item)
        }
        
        ; 排序：核心字優先 -> 長度精確匹配
        ; (簡化版排序邏輯)
        for Each, Item in TempList {
            Candidates.Push(Item.c)
            if (Candidates.MaxIndex() >= 30)
                break
        }
    }
    
    DisplayStr := ""
    Loop, % (Candidates.MaxIndex() > 5 ? 5 : Candidates.MaxIndex())
        DisplayStr .= A_Index . ":" . Candidates[A_Index] . " "
    GuiControl,, CandDisp, %DisplayStr%
return

Press7:
    CurrentCode .= TransMap["7"]
    Gosub UpdateUI
return
Press8:
    CurrentCode .= TransMap["8"]
    Gosub UpdateUI
return
Press9:
    CurrentCode .= TransMap["9"]
    Gosub UpdateUI
return
Press4:
    CurrentCode .= TransMap["4"]
    Gosub UpdateUI
return
Press5:
    CurrentCode .= TransMap["5"]
    Gosub UpdateUI
return

Delete:
    if (CurrentCode == "")
        Send, {Backspace}
    else {
        CurrentCode := SubStr(CurrentCode, 1, -1)
        Gosub UpdateUI
    }
return

Reset:
    CurrentCode := ""
    Candidates := []
    Gosub UpdateUI
return

SpaceKey:
    if (Candidates.MaxIndex() >= 1)
        SelectChar(1)
    else
        Send, {Space}
return

SelectChar(idx) {
    if (Candidates.MaxIndex() >= idx) {
        Char := Candidates[idx]
        Send, %Char%
        CurrentCode := ""
        ; 聯想詞邏輯
        if (Phrases.HasKey(Char)) {
            Candidates := Phrases[Char]
            DisplayStr := ""
            Loop, % (Candidates.MaxIndex() > 5 ? 5 : Candidates.MaxIndex())
                DisplayStr .= A_Index . ":" . Candidates[A_Index] . " "
            GuiControl,, CandDisp, % "聯想: " . DisplayStr
            GuiControl,, StrokeDisp, 
        } else {
            Gosub Reset
        }
    }
}

ShowEmoji:
    Candidates := ["，", "。", "？", "！", "、", "😂", "👍", "❤️", "😊"]
    DisplayStr := ""
    Loop, 5
        DisplayStr .= A_Index . ":" . Candidates[A_Index] . " "
    GuiControl,, CandDisp, %DisplayStr%
return

; --- 實體小鍵盤 (Numpad) 映射 ---
Numpad7::Gosub Press7
Numpad8::Gosub Press8
Numpad9::Gosub Press9
Numpad4::Gosub Press4
Numpad5::Gosub Press5
NumpadDiv::Gosub Delete
NumpadSub::Gosub Reset
NumpadEnter::Gosub SpaceKey
Numpad0::Gosub ShowEmoji

; 數字鍵 1-5 直接選字
Numpad1::SelectChar(1)
Numpad2::SelectChar(2)
Numpad3::SelectChar(3)
Numpad4::SelectChar(4)
Numpad5::SelectChar(5)

GuiClose:
ExitApp