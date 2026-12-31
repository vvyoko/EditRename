; MsgBox(ShellProperty("F:\Documents\Videos\宅舞\115\横屏\", "#44744929 @西恩最棒啦 乖～铃兰带你开工啦 av948447825.mp4", "System.Video.FrameWidth"))
; MsgBox(ShellProperty("F:\Documents\Videos\宅舞\115\横屏\", "#44744929 @西恩最棒啦 乖～铃兰带你开工啦 av948447825.mp4", "帧宽度"))

; https://learn.microsoft.com/zh-cn/windows/win32/properties/music-bumper
; https://learn.microsoft.com/zh-cn/windows/win32/properties/media-bumper
; https://learn.microsoft.com/zh-cn/windows/win32/properties/video-bumper
; https://learn.microsoft.com/zh-cn/windows/win32/properties/image-bumper
; https://learn.microsoft.com/zh-cn/windows/win32/properties/photo-bumper
; https://www.autohotkey.com/boards/viewtopic.php?f=6&t=59882
;p指资源管理器中属性显示的名称

ShellProperty(dir, name, prop)
{
    static propMap := Map(), objShl := ComObject("Shell.Application")
    objDir := objShl.NameSpace(StrReplace(dir, "\\", "\"))

    if InStr(prop, "System.")
        try
            return objDir.ParseName(name).ExtendedProperty(prop)
    if !propMap.Count
    {
        loop 400
            propMap[objDir.GetDetailsOf(0, A_Index)] := A_Index
        propMap.Delete("")
    }
    if propMap.Has(prop)
        try
            return objDir.GetDetailsOf(objDir.ParseName(name), propMap[prop])
    return ""
}