;#Include <TablacusExplorer>

;https://www.autohotkey.com/board/topic/83900-open-folder-and-automatically-select-a-file/#entry534943
OpenAndSelect(path)
{
    if !FileExist(path)
        return

    static timer := TimerFn
    timer.path := path
    SetTimer(timer, -50)

    TimerFn()
    {
        local path := timer.path
        SplitPath(path, , &dir)
        FolderPidl := DllCall("shell32\ILCreateFromPath", "Str", dir)
        DllCall("shell32\SHParseDisplayName"
            , "str", path
            , "Ptr", 0
            , "Ptr*", &ItemPidl := 0
            , "Uint", 0
            , "Uint*", 0)

        hr := DllCall("shell32\SHOpenFolderAndSelectItems"
            , "Ptr", FolderPidl
            , "UInt", 1, "Ptr*"
            , ItemPidl, "Int", 0)

        DllCall("ole32\CoTaskMemFree", "Ptr", FolderPidl)
        DllCall("ole32\CoTaskMemFree", "Ptr", ItemPidl)

        ; itemPidl := DllCall("shell32\ILCreateFromPathW", "Str", path)
        ; hr := DllCall("shell32\SHOpenFolderAndSelectItems", "Ptr", itemPidl, "UInt", 0, "Ptr*", 0, "Int", 0)
        ; DllCall("ole32\CoTaskMemFree", "Ptr", itemPidl)

        ; SplitPath(path, &name, &dir)
        ; hr := OpenFolderAndSelectItems(dir, [name])
        ; return hr
        if hr
        {
            static dopusrt := "D:\Program\DirectoryOpus\dopusrt.exe"
            Run(dopusrt ' /acmd Go "' path '"')
        }
    }
}

OpenFolderAndSelectItems(DirName, Files, Flags := 0) {
    if !InStr(FileGetAttrib(DirName), 'D') ; disallows wildcards, etc
        throw Error('folder not found', -1, DirName)

    DirName := RTrim(DirName, "\")

    if (Files is String)
        Files := [Files]

    Items := []
    For FileName In Files
    {
        If FileExist(DirName "\" FileName)
            Items.Push(FileName)
    }

    If !Items.Length
        throw Error('none of the files specified found in folder', -1, DirName)

    ITEMLIST := Buffer(Items.Length * A_PtrSize)
    For FileName In Items
    {
        DllCall("shell32\SHParseDisplayName", "Str", DirName "\" FileName, "Ptr", 0, "Ptr*", &PIDL := 0, "UInt", 0, "Ptr", 0, 'HRESULT')
        NumPut("Ptr", PIDL, ITEMLIST, (A_Index - 1) * A_PtrSize)
    }

    DllCall("ole32\CoInitializeEx", "Ptr", 0, "UInt", 2, 'HRESULT') ; (0) COINIT_MULTITHREADED, (2) COINIT_APARTMENTTHREADED

    DllCall("shell32\SHParseDisplayName", "Str", DirName, "Ptr", 0, "Ptr*", &PIDL := 0, "UInt", 0, "Ptr", 0, 'HRESULT')
    r := DllCall("shell32\SHOpenFolderAndSelectItems", "Ptr", PIDL, "UInt", Items.Length, "Ptr", ITEMLIST, "UInt", Flags, 'HRESULT')

    DllCall("ole32\CoTaskMemFree", "Ptr", PIDL)
    Loop Items.Length
        DllCall("ole32\CoTaskMemFree", "Ptr", NumGet(ITEMLIST, (A_Index - 1) * A_PtrSize, "Ptr"))

    DllCall("ole32\CoUninitialize")
    return r
} ;https://msdn.microsoft.com/en-us/library/windows/desktop/bb762232(v=vs.85).aspx


; MsgBox(OpenFolderAndSelectItems("D:\BACK\dll\",
;     ["libmpv-2.dll"])) ;0 = OK

if A_LineFile == A_ScriptFullPath && A_Args.Length
    OpenAndSelect(A_Args[1])
