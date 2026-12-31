class iniBase
{
    ;ini的路径
    static ini := A_ScriptDir "\set.ini"
    ;所有的key用于排序
    static arr := []
    ;所有的key用于检测并保存key的内容
    static map := Map()
    ;更新过的key用于保存
    static changeMap := Map()
    ;未存在ini刚新建
    static new := false
    ;是否有主要参数发生更改
    static isIniChange := false

    ;初始化,不存在时新建,读取所有ini,按需更新
    static Init(path := "", version := unset)
    {
        this.Default()
        this.Add("version", "version", 0)

        if path
            this.ini := path

        if !FileExist(this.ini)
            this.Create(), this.new := true

        this.ReRead()

        if IsSet(version)
            this.Update(version)
    }

    ;单纯读取
    static ReRead()
    {
        this.changeMap := Map()
        for i in this.arr
        {
            this.%i% := this.Get(i)
            if this.map[i][4]
            {
                num := 1
                if RegExMatch(this.map[i][3], "(\d+)", &m)
                    num := m[1]
                if InStr(this.map[i][3], "m")
                    this.ReadLoopArrMap(i, this.%i%Map := Map(), num)
                else if InStr(this.map[i][3], "a")
                    this.ReadLoopArrMap(i, this.%i%Arr := [], num)
            }
            else if InStr(this.map[i][3], "n") && !IsNumber(this.%i%)
                this.ChangeKey(this.map[i][2], i)
        }
    }

    ;导入旧版本ini
    static Import(path)
    {
        pathSave := this.ini
        local version := this.version
        this.ini := path
        this.ReRead()
        this.version := -1

        this.ini := pathSave
        this.Update(version)
        this.ReRead()
    }

    ;保存GuiEx中所有的vVar值
    static SaveGui(ctrl)
    {
        if ctrl is Gui
        {
            for key, var in ctrl.Submit(0).OwnProps()
            {
                if this.map.Has(key)
                    this.WriteUpdate(var, key)
            }
        }
    }

    ;保存当前更新过的内容
    static SaveThis()
    {
        for key, var in this.map
            if InStr(var[3], "s")
                this.WriteLoop(key)

        for i in this.changeMap
            this.WriteUpdate(this.%i%, i)
    }

    ;从GuiEx调用保存gui的设置及ini本体的设置
    static Save(ctrl)
    {
        this.SaveGui(ctrl)
        this.SaveThis()
    }

    ;用于添加新值,需要被覆盖
    static Default() => ""

    ;获取已存在值
    static Get(key)
    {
        if this.map.Has(key)
        {
            if this.map[key][4]
                return this.ReadLoop(key, , InStr(this.map[key][3], "l"))
            else
                return this.Read(key, this.map[key][1], this.map[key][2])
        }
    }

    ;读取
    static Read(key, section := "", default := "") => IniRead(this.ini, section, key, default)

    ;写入
    static Write(value := "", section := "", key := "")
    {
        if value ~= "(^\s|\s$)"
            value := '"' value '"'
        IniWrite(value, this.ini, section, key)
        return value
    }

    ;删除
    static Delete(key, section := unset)
    {
        if IsSet(section)
        {
            if this.map.Has(section)
                IniDelete(this.ini, section, key)
        }
        else if this.map.Has(key)
            IniDelete(this.ini, this.map[key][1], key)
    }

    ;写入前确定是否更改 返回true则表示未修改
    static WriteAfterRead(value, key, section := unset)
    {
        if IsSet(section)
        {
            if this.map.Has(section) && this.Read(key, section, "") != value
                return this.Write(value, section, key)
        }
        else if this.map.Has(key) && this.Read(key, this.map[key][1], "") != value
            return this.Write(value, this.map[key][1], key)

        return true
    }

    ;写入新值并更新
    static WriteUpdate(value, key) => this.WriteAfterRead(this.%key% := value, key)

    ;单纯写入新值
    static WriteOnly(value, key) => this.WriteAfterRead(value, key)

    ;更改值,并将在调用Save时保存
    static ChangeKey(value, key)
    {
        if this.%key% != value
        {
            this.%key% := value, this.changeMap[key] := true
            if InStr(this.map[key][3], "c")
                this.isIniChange := true
        }
    }

    ;读取section为array或map, length为1时map key值为1用于Has检测
    static ReadLoopArrMap(section, arrMap, length := 2)
    {
        if !this.IsSection(section)
            return

        isMap := arrMap is Map
        if !isMap && !(arrMap is Array)
            return

        ; count := this.%section%.Length
        ; if isMap
        ;     ruleMap := Map()
        ; if InStr(this.map[section][3], "d")
        ;     ruleArr := []
        loop
        {
            if this.%section%.Length < A_Index
                break

            var := this.%section%[A_Index]
            arr := StrSplit(var, ";")
            if arr.Length != length
                continue

            if isMap
            {
                ; if arrMap.Has(arr[1])
                ;     continue
                arrMap[arr[1]] := length == 1 ? true : arr[2]
                ; ruleMap[arr[1]] := true
            }
            else
            {
                arrMap.Push(arr)
                ; if IsSet(ruleArr)
                ;     rulearr.Push("")
            }
        }

        ; ;移除在自带规则中已经存在的
        ; if !isMap && !IsSet(ruleArr)
        ;     return

        ; count := isMap ? ruleMap.Count : ruleArr.Length
        ; if count != this.%section%.Length
        ; {
        ;     tmp := this.%section%.Clone()
        ;     this.%section% := []
        ;     for i in tmp
        ;         if StrSplit(i, ";").Length == length
        ;             this.%section%.Push(i)
        ;     this.WriteLoop(section)
        ; }
    }

    ;读取数组
    static ReadLoop(section, arr := unset, lower := false)
    {
        if !this.IsSection(section)
            return

        list := []
        isSetArr := IsSet(arr)

        if InStr(this.map[section][3], "d")
            varMap := Map()

        loop
        {
            if !StrLen(var := this.Read(A_Index, section))
                break

            if IsSet(varMap)
            {
                if varMap.Has(var)
                    continue
                varMap[var] := true
            }

            if lower
                var := StrLower(var)

            if isSetArr
                arr.Push(var)
            else
                list.Push(var)
        }

        if isSetArr
            list := arr

        return list
    }

    ;写入数组
    static WriteLoop(section, arr := unset)
    {
        if !this.IsSection(section)
            return

        if !IsSet(arr)
            arr := this.%section%

        ;移除重复项
        if InStr(this.map[section][3], "d")
        {
            m := Map()
            l := []
            for i in arr
            {
                if m.Has(i)
                    continue
                m[i] := true
                l.Push(i)
            }
        }
        else
            l := arr

        this.ClearLoop(section, l.Length)

        for i in l
            this.WriteAfterRead(i, A_Index, section)
    }

    ;删除多余项
    static ClearLoop(section, arrLength := unset)
    {
        if !this.IsSection(section)
            return

        if !IsSet(arrLength)
            arrLength := this.%section%.Length

        loop
        {
            if (var := this.Read(arrLength + A_Index, section))
                this.Delete(arrLength + A_Index, section)
            else
                break
        }

    }

    ;当ini不存在时新建默认的
    static Create(str := "")
    {
        if str
        {
            f := FileOpen(this.ini, "w", "UTF-16")
            f.Write(str)
            f.Close()
        }
        else if FileExist(this.ini)
            try FileDelete(this.ini)

        for i in this.arr
        {
            if this.map[i][4]
                this.WriteLoop(i, this.map[i][2])
            else
                this.Write(this.map[i][2], this.map[i][1], i)
        }
    }

    ;导出旧版ini到map以供迁移
    static Export2Object()
    {
        local mp := Map()
        for i in this.arr
            mp.Set(i, this.%i%)
        return mp
    }

    ;传入版本更新
    static Update(version)
    {
        if version == this.version
            return

        if this.new
            return this.WriteUpdate(version, "version")

        oldStr := FileRead(this.ini, "UTF-16")
        this.Create()

        for i in this.arr
        {
            if this.map[i][4]
            {
                if this.map[i][2].Length && !RegExMatch(oldStr, "m}^\[" i "\]^")
                    this.WriteLoop(i, this.map[i][2])
                else
                    this.WriteLoop(i)
            }
            else
                this.Write(this.%i%, this.map[i][1], i)
        }

        this.WriteUpdate(version, "version")
        this.ReRead()
    }

    ;添加指定项
    ; 添加数组 default:[],opt: d非重复 ,l小写 ,s保存,m保存为map,a保存为arr, 数字为项目数
    ; 添加普通  opt n数字,c ChangeKey更改时isIniChange为真
    static Add(key := unset, section := "", default := "", opt := "d")
    {
        static sectionSave := ""
        if !section
            section := sectionSave

        if IsSet(key)
            this.map[key] := [section, default, opt := IsNumber(default) ? StrReplace(opt, "d") "n" : StrReplace(opt, "d"), false], this.arr.Push(key)
        else
            this.map[section] := [section, default ? default : [], "~" opt, true], this.arr.Push(section)

        sectionSave := section
    }

    ;是否包含section
    static IsSection(section) => this.map.Has(section) && this.map[section][4]
}