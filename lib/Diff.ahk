; s1 := "#古风# @圆萌社-花边123狂魔 @狸歌ArcaneGirl 3a9c6e75cc5dc532 0067sy1Bly1hb3h8gt5zdj33sg5ogx6w"
; s2 := "#古风# @圆萌社-花边狂魔 @狸歌ArcaneGirl 3a1119c6e75cc5dc532 0067sy1Bly1hb3hb8ygcaj35og3sgkjs"
; MsgBox(Diff(s1, s2) "`n`n" Diff2(s1, s2))
; loop
; {
;     now := A_TickCount
;     loop 1000
;         Diff(s1, s2)
;     MsgBox("@" A_TickCount - now)
;     now := A_TickCount
;     loop 1000
;         Diff2(s1, s2)
;     MsgBox("#" A_TickCount - now)

;     now := A_TickCount
;     loop 1000
;         Diff3(s1, s2)
;     MsgBox("$" A_TickCount - now)
; }

Diff(a, b, separator := "<->")
{
    a := "   " a
    b := "   " b
    loop
    {
        public := LCS(a, b)
        if !public || public = " "
            return Trim(a) separator Trim(b)
        a := StrReplace(a, public, " ")
        b := StrReplace(b, public, " ")
    }

    ;https://www.autohotkey.com/boards/posting.php?mode=quote&f=76&p=138042
    LCS(a, b)
    {
        x := i := 1
        res := ""
        end := 0

        while StrLen(x)
        {
            ; MsgBox(a "#`n#" x )

            Loop StrLen(a)
            {
                x := SubStr(a, (i := StrLen(x) = 1 ? i + 1 : i) < 1 ? (i := StrLen(x) = 1 ? i + 1 : i) - 1 : (i := StrLen(x) = 1 ? i + 1 : i), n := StrLen(a) + 1 - A_Index)
                if StrLen(x) <= 1
                {
                    break
                }
                if InStr(b, x)
                {
                    if StrLen(res) > StrLen(x)
                        res := res
                    else
                        res := x
                    end := A_Index
                }
            }
        }

        len := StrLen(res)

        ; MsgBox(end "@" len "`n" res)
        return res
    }
}

Diff2(a, b)
{
    a1 := StrSplit(a)
    a2 := StrSplit(b)

    while lcs(a1, a2)
    { }
    str1 := ""
    for i in a1
        str1 .= i
    str2 := ""
    for i in a2
        str2 .= i
    return str1 "`n" str2

    LCS(arrA, arrB)
    {
        dp := []
        Loop arrA.Length + 1
        {
            row := []
            Loop arrB.Length + 1
                row.Push(0)
            dp.Push(row)
        }

        cs := -1
        end1 := -1
        end2 := -2
        Loop arrA.Length
        {
            i := A_Index
            Loop arrB.Length
            {
                j := A_Index
                if (arrA[i] == arrB[j])
                {
                    if i = 1 || j = 1
                        dp[i][j] := 1
                    else
                        dp[i][j] := dp[i - 1][j - 1] + 1
                    if dp[i][j] > cs
                    {
                        cs := dp[i][j]
                        end1 := i
                        end2 := j
                    }
                }
                else
                    dp[i][j] = 0
            }
        }
        if cs <= 1
            return true
        arrA.RemoveAt(end1 - cs + 1, cs)
        if arrA.Length
            arrA.InsertAt(end1 - cs + 1, " ")
        arrb.RemoveAt(end2 - cs + 1, cs)
        if arrb.Length
            arrA.InsertAt(end2 - cs + 1, " ")
        return false
    }
}