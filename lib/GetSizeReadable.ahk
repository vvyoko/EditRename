;传入字节 m2为保存位数 rm00移除小数为00的
GetSizeReadable(i, m2 := 2, rm00 := true)
{
    rd := 0
    if i >= 0x40000000
        value := i >> 20, prefix := 'G', rd := 2
    else if i >= 0x100000
        value := i >> 10, prefix := 'M', rd := m2
    else if i >= 0x400
        value := i, prefix := 'K'
    else
        return i "B"

    value /= 1024

    if rm00 && InStr(value, ".00")
        return Round(value) prefix
    return Round(value, rd) prefix
}

;传入KB m2为保存位数 rm00移除小数为00的
GetSizeReadableKB(i, m2 := 2, rm00 := true) => GetSizeReadable(i * 1024, m2, rm00)