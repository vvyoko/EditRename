;URI解码
URIDecode(Str)
{
    Try
    {
        doc := ComObject("HTMLfile")
        doc.write('<body><script>document.write(decodeURIComponent("' Str '"));</script>')
        Return doc.body.innerText
    }
    return ""
}


; https://www.autohotkey.com/boards/viewtopic.php?f=83&t=116056
UrlDecode(Url, Enc := "UTF-8")
{
    Pos := 1
    Loop {
        Pos := RegExMatch(Url, "i)(?:%[\da-f]{2})+", &code, Pos++)
        If (Pos = 0)
            Break
        code := code[0]
        var := Buffer(StrLen(code) // 3, 0)
        code := SubStr(code, 2)
        loop Parse code, "`%"
            NumPut("UChar", Integer("0x" . A_LoopField), var, A_Index - 1)
        Url := StrReplace(Url, "`%" code, StrGet(var, Enc))
    }
    Return Url
}

; https://www.autoahk.com/archives/38006

; LCMAP_BYTEREV := 0x00000800    ;仅Windows NT：反转字节顺序。例如，通过0x3450和0x4822，结果为0x5034和0x2248。
; LCMAP_FULLWIDTH := 0x00800000    ; 全角字符
; LCMAP_HALFWIDTH := 0x00400000    ; 半角字符
; LCMAP_HIRAGANA := 0x00100000    ; 平假名
; LCMAP_KATAKANA := 0x00200000    ; 片假名。
; LCMAP_LINGUISTIC_CASING := 0x01000000    ; 使用语言规则来区分大小写，而不是文件系统的规则（默认值）。LCMAP_LOWEERCASE或LCMAP仅可与UPERCASE组合使用。
; LCMAP_LOWERCASE := 0x00000100    ; 使用小写字母。
; LCMAP_SIMPLIFIED_CHINESE := 0x02000000    ; 中文简体字转繁体字。
; LCMAP_SORTKEY := 0x00000400    ; 创建正规化的宽文字排序键。
; LCMAP_TRADITIONAL_CHINESE := 0x04000000    ; 繁体字转簡体字
; LCMAP_UPPERCASE := 0x00000200    ; 使用大写字母。
; NORM_IGNORECASE := 0x00000001    ; 不区分大小写。
; NORM_IGNOREKANATYPE := 0x00010000    ; 不区分大小写。不区分平假名和片假名。平假名和片假名是一样的。
; NORM_IGNORENONSPACE := 0x00000002    ; 忽略无发送字符。
; NORM_IGNORESYMBOLS := 0x00000004    ; 忽略符号
; NORM_IGNOREWIDTH := 0x00020000    ; 不区分单字节字符和双字节相同的字符
; SORT_STRINGSORT := 0x00001000    ; 将分隔符视为符号。

;转换字符  1简体,2繁体,3,全角,4半角
LCMapString(str, max := 0, target := 1)
{
    static arr := [LCMAP_SIMPLIFIED_CHINESE := 0x02000000, LCMAP_TRADITIONAL_CHINESE := 0x04000000, LCMAP_FULLWIDTH := 0x00800000, LCMAP_HALFWIDTH := 0x00400000]
    static LCID := DllCall("kernel32\GetUserDefaultLCID")
    if !max
        max := StrLen(str)

    VarSetStrCapacity(&output, max + 10)
    DllCall("kernel32\LCMapStringW", "UInt", LCID, "UInt", arr[target], "Str", str, "Int", -1, "Str", output, "Int", max + 10)
    str := output
    VarSetStrCapacity(&output, -1)
    Return str
}