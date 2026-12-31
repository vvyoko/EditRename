; 替换文件路径中的非法字符为替代的全角字符
RenameSafe(s, replace := unset)
{
    local i
    static arr1 := ["/", "\", ":", "*", "?", "<", ">", "|", '"']
    static arr2 := ["／", " ", "：", "＊", "？", "＜", "＞", "｜", '＂']

    ; static rm := Map("/", "／",
    ;     "\", " ",
    ;     ":", "：",
    ;     "*", "＊",
    ;     "?", "？",
    ;     "<", "＜",
    ;     ">", "＞",
    ;     "|", "｜",
    ;     '"', '＂')

    for i in arr1
        s := StrReplace(s, i, replace ?? arr2[A_Index])
    return s
}