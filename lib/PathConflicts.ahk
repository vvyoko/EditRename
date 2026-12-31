; 传入(目标路径, 是否为文件夹) 返回非重复路径
PathConflicts(path, isDir := false)
{
    if !FileExist(path)
        return path

    ; 2. 拆解路径
    SplitPath(path, &name, &dir, &ext, &nameNoExt)
    nameOnly := isDir ? name : nameNoExt
    extension := isDir ? "" : "." ext

    ; 3. 智能占位符识别
    ; 匹配：[非数字字符] + [1-4位数字] + [结尾可选的一个非数字字符]
    ; pattern := "([^0-9])(\d{1,4})([^0-9]?)$"
    pattern := "([ _\-\(\（\[【])(\d{1,4})([\)）\]】]?)$"

    if RegExMatch(nameOnly, pattern, &match)
    {
        ; 提取被识别出的结构
        headSymbol := match[1]  ; 数字前的那个字符 (可能是 _, (, 空格, 甚至字母)
        ; count      := match[2] ; 这里的数字我们不需要，因为我们要重置从1开始找
        tailSymbol := match[3]  ; 数字后的那个字符 (可能是 ), ], 或者没有)

        ; 截取掉整个匹配到的部分，保留真正的“前缀名”
        baseName := SubStr(nameOnly, 1, match.Pos(0) - 1)
    }
    else
    {
        ; 如果完全没匹配到符合的模式，默认追加 " (1)" 格式
        headSymbol := " ("
        tailSymbol := ")"
        baseName := nameOnly
    }

    ; 4. 填坑逻辑 (从1开始)
    count := 1
    loop
    {
        ; 按照识别出来的结构拼装：[基础名][原前缀符号][新数字][原后缀符号][扩展名]
        newPath := dir "\" baseName headSymbol count tailSymbol extension

        if !FileExist(newPath)
            return newPath
        count++
    }
    return path
}

PathU(Filename)              ;  PathU v0.91 by SKAN for ah2 on D35E/D68M @ autohotkey.com/r?p=535235
{
    Local OutFile := Format("{:260}", "")
    DllCall("Kernel32\GetFullPathNameW", "str", Filename, "uint", 260, "str", OutFile, "ptr", 0)
    DllCall("Shell32\PathYetAnotherMakeUniqueName", "str", OutFile, "str", OutFile, "ptr", 0, "ptr", 0)
    Return OutFile
}