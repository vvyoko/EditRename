; https://www.autohotkey.com/boards/viewtopic.php?f=83&t=123220
class GuiEx extends Gui
{
    ;清除提示
    static TipsClear() => _tips.Clear()
    ;测试模式
    static Debug := false
    ;是否初始化
    static IsInit := false

    static Init()
    {
        ToolTipOptions.Default()
        this.IsInit := true
        this.Debug := RegRead("HKCU\SOFTWARE\ahk", "DeBug", 0) == 1
    }

    __New(opt := unset, title := unset, event := unset, fontOpt := unset, hasIni := true, thin := true)
    {
        super.__New(opt?, title?, event?)
        this.SetFont(fontOpt?, "Segoe UI")
        ; this.SetFont(fontOpt?? "s9 Q5", "Microsoft YaHei UI")
        this.ini := false
        _tips.guiMap[this] := true
        _tips.allHwnd .= "@" this.Hwnd
        this.iniAutoUpate := true
        this.MX := this.MarginX
        this.MY := this.MarginY
        if thin
            this.MarginX := 5

        if !GuiEx.IsInit
            GuiEx.Init()

        if hasIni && IsSet(ini) && IsSet(iniBase) && ini is Class && ini.Base == iniBase
            this.ini := true
    }

    ;恢复MarginY
    RY() => this.MarginY := this.MY

    ;恢复MarginY
    RX() => this.MarginX := this.MX

    Destroy()
    {
        try
        {
            _tips.guiMap.Delete(this)
            super.Destroy()
        }
    }

    __Delete()
    {
        try
        {
            _tips.guiMap.Delete(this)
            this.Destroy()
            super.__Delete()
        }
    }

    AddEdit(opt := "", text := "", var := "", tips := "") => this.__AddCtrl("Edit", opt, text, var, tips)

    AddUpDown(opt := "", text := "", tips := "") => this.__AddCtrl("UpDown", opt, text, , tips)

    AddButton(opt := "", text := "", tips := "") => this.__AddCtrl("Button", opt " -Wrap", text, , tips, true)

    AddCheckbox(opt := "", text := "", var := "", tips := "") => this.__AddCtrl("Checkbox", opt " -Wrap", text, var, tips, true)

    AddRadio(opt := "", text := "", var := "", tips := "") => this.__AddCtrl("Radio", opt " -Wrap", text, var, tips, true)

    AddDropDownList(opt := "", text := "", choose := 1, var := "", tips := "") => this.__AddCtrl("DropDownList", opt " AltSubmit  Choose" (choose && IsNumber(choose) ? choose : 1), text, var, tips)

    AddComboBox(opt := "", text := "", var := "", tips := "") => this.__AddCtrl("ComboBox", opt, text, var, tips)

    AddListBox(opt := "", text := "", var := "", tips := "") => this.__AddCtrl("ListBox", opt, text, var, tips)

    AddLink(opt := "", name := "", link := "", linkName := "", tips := "") => this.__AddCtrl("Link", opt, name ' <a href="' link '">' linkName '</a>', , tips ? tips : linkName ? linkName : name)

    AddHotkey(opt := "", text := "", var := "", tips := "") => this.__AddCtrl("Hotkey", opt, text, var, tips)

    AddSlider(opt := "", text := "", tips := "") => this.__AddCtrl("Slider", opt, text, , tips)

    AddPicture(opt := "", text := "", tips := "") => this.__AddCtrl("Picture", opt, text, , tips)

    AddListView(opt := "", text := "", tips := "") => this.__AddCtrl("ListView", opt, text, , tips)

    __AddCtrl(name, opt := "", text := "", var := "", tips := "", tooltipText := false)
    {
        varOpt := ""
        if var
        {
            ; if (!this.iniAutoUpate && !this.ini) || (IsSet(ini) && !ini.HasProp(var))
            varOpt := " v" var
        }
        ctrl := this.Add(name, opt varOpt, text)

        if tooltipText
            ; ctrl.Tips := StrLen(tips) ? Trim(tips) : Trim(ctrl.Text)
            ctrl.Tips := StrLen(tips) ? Trim(tips) : ""
        else
            ctrl.Tips := Trim(tips)

        if (this.iniAutoUpate && this.ini) && IsSet(ini) && ini.HasProp(var)
        {
            if GuiEx.Debug
                ctrl.Tips .= "`n" var
            try
                ctrl.OnEvent(name == "Checkbox" ? "Click" : "Change", (ctrl, info) => IsSet(ini) ? ini.ChangeKey(ctrl.Value, var) : "")
            catch
                if GuiEx.Debug
                    MsgBox(name "`n" var)
        }
        return ctrl
    }

    ;带名称及编辑框的UpDown
    AddEditUpDown(name, nameOpt := "", editSize := "", upDownOpt := "", default := "", var := "", tips := "", Number := "Number")
    {
        this.Add("Text", nameOpt, name)
        if IsNumber(upDownOpt)
            upDownOpt := "Range1-" upDownOpt
        et := this.AddEdit(editSize " yp ", , var, (StrLen(tips) ? tips : name) . (IsNumber(upDownOpt) ? " /" upDownOpt : ""))
        this.Add("UpDown", "yp " upDownOpt, default)
        if !Number
            et.Value := default
        return et
    }

    ;带名称的Edit
    AddTextEdit(name, nameOpt := "", editSizeOpt := "", default := "", var := "", tips := "")
    {
        this.Add("Text", nameOpt, name)
        ; v := this.AddEdit(editSizeOpt " yp", default, var, StrLen(tips) ? tips : Trim(name, ":"))
        return this.AddEdit(editSizeOpt " yp", default, var, StrLen(tips) ? tips : "")
    }

    ;左侧标题右侧DDL
    AddDropDownListEx(name, arr, nameOpt := "", downListSize := "", choose := 1, var := "", tips := "")
    {
        this.AddText(nameOpt, name)
        return this.AddDropDownList("yp " downListSize, arr, choose, var, tips)
    }

    ;下拉列表并包含名称,+,-,为数组注册增减事件
    AddComboBoxEx(name, arr, nameOpt := "", comboBoxSize := "", choose := 0, var := "", tips := "", addName := "+", addSize := "w30", delname := "-", delsize := "w30")
    {
        if name
            this.AddText(nameOpt, name)
        v := this.AddComboBox("AltSubmit yp " comboBoxSize " Choose" choose, arr, var, StrLen(tips) ? tips : name)
        MarginY := this.MarginY
        this.MarginY := 1
        this.AddButton("yp " addSize, addName).OnEvent("Click", ArrAdd)
        this.AddButton("yp " delsize, delname).OnEvent("Click", ArrDel)
        this.MarginY := MarginY
        return v

        ArrAdd(*)
        {
            If !v.Text
                return
            for i in arr
                if i = v.Text
                    return
            arr.change := true
            arr.push(v.Text), v.Delete(), v.Add(arr)
        }

        ArrDel(*)
        {
            if v.Value
                arr.RemoveAt(v.Value), v.Delete(v.Value), v.Text := "", arr.change := true
            else
                v.Text := ""
        }
    }

    ;文件选择框,禁用提示并设置顶层窗口
    FileSelect(Options := 0, RootDir_Filename := '', Title := '', Filter := unset)
    {
        _tips.Clear()
        this.Opt("+OwnDialogs")
        return FileSelect(Options, RootDir_Filename, Title, Filter?)
    }

    ;为界面添加 Escape Close 关闭事件
    OnClose(Callback)
    {
        this.OnEvent("Escape", Callback)
        this.OnEvent("Close", Callback)
    }

    ;开启ToolTip监控,stop为0则关闭
    static OnMouseMove(stop := false, userFunc := unset) => _tips.OnMouseMove(stop, userFunc?)
}

Class _tips
{
    ;当前提示
    static Tips := ""
    ;ToolTip的HWND
    static TipsHwnd := 0
    ;当前控件的hwnd
    static hwnd := 0
    ;上个控件的hwnd
    static PrevHwnd := 0
    ;是否正在执行提示函数
    static isOnToolTip := false
    ;保存所有gui的hwdn
    static guiMap := Map()
    ;保存所有gui的hwdn
    static allHwnd := ""
    ;鼠标移动时的用户函数
    static userFN := ""
    ;是否允许在其他界面显示提示
    static allowNotActive := true
    ;是否启用悬浮提示
    static disable := false

    static Clear() => (ToolTip(, , , 20), this.TipsHwnd := this.PrevHwnd := 0)

    static OnMouseMove(stop := false, userFunc := unset)
    {
        static MouseMoveFN := WM_MOUSEMOVE

        if !this.userFN && IsSet(userFunc) && UserFunc = Func && userFunc.MaxParams == 4
            this.userFN := userFunc

        if stop
        {
            this.Clear()
            OnMessage(0x200, MouseMoveFN, 0)
            this.isOnToolTip := false
        }
        else
        {
            if !this.isOnToolTip
            {
                OnMessage(0x200, MouseMoveFN)
                this.isOnToolTip := true
            }

            SetTimer(CheckHwnd, 100)
            CheckHwnd()
            {
                static isActive := true

                if !this.guiMap.Count
                {
                    SetTimer(CheckHwnd, 0)
                    this.Clear()
                    return
                }

                if this.TipsHwnd && WinExist(this.TipsHwnd) && !CheckWinActive()
                {
                    if isActive || this.PrevHwnd
                    {
                        this.Clear()
                        isActive := false
                    }
                }
                else
                    isActive := true
                ; ToolTip(this.allHwnd "allHwnd `n" A_TickCount "`nisActive " isActive "`nPrevHwnd " this.PrevHwnd "`nguiMap " this.guiMap.Count "`n界面激活 " CheckWinActive() "`nTipsHwnd " this.TipsHwnd "`nWinExistTips " WinExist(this.TipsHwnd))
            }
        }

        WM_MOUSEMOVE(wParam, lParam, msg, Hwnd)
        {
            static CheckHoverFN := CheckHoverControl
            static DisplayFN := DisplayToolTip

            ; ListLines(0)
            if this.userFN
                this.userFN.Call(wParam, lParam, msg, Hwnd)

            if !this.disable && Hwnd != this.PrevHwnd
            {
                currControl := GuiCtrlFromHwnd(Hwnd)
                if Hwnd != this.PrevHwnd
                {
                    Text := "", this.Clear()
                    if CurrControl
                    {
                        if !CurrControl.HasProp("Tips")
                            return
                        this.Hwnd := Hwnd
                        this.Tips := CurrControl.Tips
                        SetTimer(CheckHoverFN, 50)
                        SetTimer(DisplayFN, -500)
                    }
                    this.PrevHwnd := Hwnd
                }
            }
            ; ListLines(1)

            CheckHoverControl()
            {
                if this.hwnd != this.prevHwnd
                    SetTimer(DisplayFN, 0), SetTimer(CheckHoverFN, 0)
            }

            DisplayToolTip()
            {
                if CheckWinActive()
                    try
                        this.TipsHwnd := ToolTip(this.Tips, , , 20)
                SetTimer(CheckHoverFN, 0)
            }
        }

        CheckWinActive()
        {
            if this.allowNotActive
                MouseGetPos(, , &hwnd)
            for i in this.guiMap
            {
                try
                {
                    if this.allowNotActive
                    {
                        if hwnd == i.Hwnd
                            return true
                    }
                    else if WinActive(i.Hwnd)
                        return true
                }
                catch Error as e
                {
                    if e.What == "Gui.Prototype.Hwnd.Get"
                        this.guiMap.Delete(i)
                    else if GuiEx.Debug
                        MsgBox("@ " e.What "`n@ " e.Extra)
                }
            }
            return false
        }
    }
}

#Include <ToolTipOptions>
#Include <iniBase>