;检查窗口是否被其他窗口覆盖
IsWinCover(hwnd)
{
    if !IsNumber(hwnd)
        hwnd := WinExist(hwnd)
    if !hwnd
        return

    for this_id in WinGetList(, , "Program Manager")
    {
        ;Windows 将按从顶部到底部的顺序检索(根据它们在桌面上的堆叠方式).
        if this_id = hwnd
            break
        if IsCover(this_id, hwnd)
            return this_id
    }
}

; MsgBox(IsCover(49286154, 787496) "@" IsCover(787496, 49286154))
IsCover(hwnd1, hwnd2)
{
    WinGetPos(&X1, &Y1, &W1, &H1, "ahk_id " hwnd1)
    WinGetPos(&X2, &Y2, &W2, &H2, "ahk_id " hwnd2)
    Return X1 <= X2 && Y1 <= Y2 && X1 + W1 >= X2 + W2 && Y1 + H1 >= Y2 + H2
}

;是否在窗口重叠
IsWinOverlap(hwnd1, hwnd2)
{
    WinGetPos(&X1, &Y1, &W1, &H1, "ahk_id " hwnd1)
    WinGetPos(&X2, &Y2, &W2, &H2, "ahk_id " hwnd2)

    ; RectA_Left := X1
    ; RectA_Right := X1 + W1
    ; RectA_Top := Y1
    ; RectA_Bottom := Y1 + H1

    ; RectB_Left := X2
    ; RectB_Right := X2 + W2
    ; RectB_Top := Y2
    ; RectB_Bottom := Y2 + H2

    ; ; https://stackoverflow.com/questions/306316/determine-if-two-rectangles-overlap-each-other
    ; ; 根据第一种方法判断重叠
    ; if (RectA_Left < RectB_Right && RectA_Right > RectB_Left &&
    ;     RectA_Top < RectB_Bottom && RectA_Bottom > RectB_Top)
    ; {
    ;     return true
    ; }
    ; return false


    ; 根据坐标轴转换窗口坐标
    RectA_X1 := X1
    RectA_X2 := X1 + W1
    RectA_Y1 := Y1
    RectA_Y2 := Y1 + H1

    RectB_X1 := X2
    RectB_X2 := X2 + W2
    RectB_Y1 := Y2
    RectB_Y2 := Y2 + H2

    ; 根据第二种方法判断重叠
    if (RectA_X1 < RectB_X2 && RectA_X2 > RectB_X1 &&
        RectA_Y1 < RectB_Y2 && RectA_Y2 > RectB_Y1)
    {
        return true
    }
    return false


    ; https://www.autohotkey.com/boards/viewtopic.php?p=163359#p163359
    ; RECT1 := Buffer(16)
    ; RECT2 := Buffer(16)
    ; RECT3 := Buffer(16)
    ; DllCall("user32\GetWindowRect", "Ptr", hWnd1, "Ptr", RECT1)
    ; DllCall("user32\GetWindowRect", "Ptr", hWnd2, "Ptr", RECT2)
    ; vRet := DllCall("user32\IntersectRect", "Ptr", RECT3, "Ptr", RECT1, "Ptr", RECT2)
    ; return vRet
}

; MsgBox(IsCoverPercentage(12455106,21367090))
IsCoverPercentage(hwnd1, hwnd2)
{
    WinGetPos(&X1, &Y1, &W1, &H1, "ahk_id " hwnd1)
    WinGetPos(&X2, &Y2, &W2, &H2, "ahk_id " hwnd2)

    ; Calculate the overlapping area
    OverlapX := Max(0, Min(X1 + W1, X2 + W2) - Max(X1, X2))
    OverlapY := Max(0, Min(Y1 + H1, Y2 + H2) - Max(Y1, Y2))
    OverlapArea := OverlapX * OverlapY

    ; Calculate the area of the second window
    Area1 := W1 * H1

    ; Calculate the percentage covered
    If (Area1 > 0)
    {
        CoverPercentage := Round(OverlapArea / Area1 * 100)
        Return CoverPercentage
    }
    else
    {
        Return 0 ; Return 0 if the area of window 2 is 0
    }
}

; Max(a, b)
; {
;     return a > b ? a : b
; }

; Min(a, b)
; {
;     return a < b ? a : b
; }