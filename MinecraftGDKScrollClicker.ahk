#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

#Include Lib\AutoHotInterception.ahk

global AHI := AutoHotInterception()
global ConfigFile := A_ScriptDir "\MinecraftGDKScrollClicker.ini"

global appName := "Minecraft GDK Scroll Clicker"
global targetExe := "Minecraft.Windows.exe"

global mouseId := 12
global clickButton := 1
global wheelMode := "Both"

global cps := 40
global pulseMs := 3
global clickMode := "Single"
global burstDuration := 1000

global placementClicks := 3
global placementInterval := 12

global enabled := false
global minecraftOnly := true
global blockWheel := true
global soundEnabled := true
global alwaysOnTop := true
global startMinimized := false
global transparency := 245

global macroHotkey := "F6"
global uiHotkey := "F8"
global exitHotkey := "F12"

global animationEnabled := true

global wheelSubscribed := false

global clicking := false
global continuousNextPress := 0.0
global continuousEndTime := 0.0
global continuousPressed := false
global continuousReleaseTime := 0.0

global placementQueue := 0
global placementActive := false
global placementPressed := false
global placementReleaseTime := 0.0
global placementNextTime := 0.0

global uiVisible := true
global activePage := "Clicker"
global guiReady := false

global lastMacroState := -1
global lastTargetState := -1
global lastFooter := ""

global MainGui
global HeaderTitle
global HeaderSubtitle
global MacroStatus
global TargetStatus
global FooterText
global ToggleButton

global PageControls := Map()
global TabButtons := Map()

global CPSValue
global PulseValue
global PlacementClicksValue
global PlacementIntervalValue

global CPSControl
global PulseControl
global PlacementClicksControl
global PlacementIntervalControl

global ClickButtonControl
global WheelControl
global ModeControl

global MacroHotkeyControl
global UIHotkeyControl
global ExitHotkeyControl

global MinecraftOnlyControl
global BlockWheelControl
global SoundControl
global TopControl
global StartupControl
global AnimationControl

global TransparencyControl
global TransparencyValue

global AppNameControl
global TargetExeControl


LoadSettings()
CreateGUI()
RegisterHotkeys()

if enabled
    EnableMacro()

SetTimer(UpdateStatus, 250)
SetTimer(PlacementScheduler, 1)
SetTimer(ContinuousScheduler, 1)
SetTimer(ContinuousReleaseScheduler, 1)

if startMinimized
    HideUI()


CreateGUI()
{
    global MainGui
    global HeaderTitle
    global HeaderSubtitle
    global MacroStatus
    global TargetStatus
    global FooterText
    global ToggleButton
    global TabButtons
    global PageControls
    global guiReady
    global appName

    for page in ["Clicker", "Hotkeys", "Behavior", "Appearance", "Program"]
        PageControls[page] := []

    MainGui := Gui("-Caption +Border", appName)
    MainGui.BackColor := "10131A"
    MainGui.SetFont("s9 cE5E7EB", "Segoe UI")

    HeaderTitle := MainGui.AddText(
        "x24 y18 w350 h28",
        appName
    )

    HeaderTitle.SetFont(
        "s15 Bold cFFFFFF",
        "Segoe UI"
    )

    HeaderTitle.OnEvent(
        "Click",
        (*) => DragWindow()
    )

    HeaderSubtitle := MainGui.AddText(
        "x25 y47 w350 h18",
        "Created by @xRodzMC"
    )

    HeaderSubtitle.SetFont(
        "s8 c7F8797",
        "Segoe UI"
    )

    HeaderSubtitle.OnEvent(
        "Click",
        (*) => DragWindow()
    )

    MacroStatus := MainGui.AddText(
        "x24 y75 w250 h28",
        "●  MACRO OFF"
    )

    MacroStatus.SetFont(
        "s9 Bold cF16A6A",
        "Segoe UI"
    )

    TargetStatus := MainGui.AddText(
        "x300 y75 w275 h28 Right",
        "●  TARGET INACTIVE"
    )

    TargetStatus.SetFont(
        "s9 Bold cF16A6A",
        "Segoe UI"
    )

    TabButtons["Clicker"] := MainGui.AddButton(
        "x24 y112 w104 h34",
        "CLICKER"
    )

    TabButtons["Hotkeys"] := MainGui.AddButton(
        "x134 y112 w104 h34",
        "HOTKEYS"
    )

    TabButtons["Behavior"] := MainGui.AddButton(
        "x244 y112 w104 h34",
        "BEHAVIOR"
    )

    TabButtons["Appearance"] := MainGui.AddButton(
        "x354 y112 w104 h34",
        "UI"
    )

    TabButtons["Program"] := MainGui.AddButton(
        "x464 y112 w116 h34",
        "PROGRAM"
    )

    for page, button in TabButtons
        button.OnEvent(
            "Click",
            SwitchPage.Bind(page)
        )

    BuildClickerPage()
    BuildHotkeysPage()
    BuildBehaviorPage()
    BuildAppearancePage()
    BuildProgramPage()

    ToggleButton := MainGui.AddButton(
        "x24 y495 w365 h48",
        "ENABLE MACRO"
    )

    ToggleButton.SetFont(
        "s10 Bold cFFFFFF",
        "Segoe UI"
    )

    ToggleButton.OnEvent(
        "Click",
        ToggleMacro
    )

    TestButton := MainGui.AddButton(
        "x405 y495 w175 h48",
        "TEST CLICK"
    )

    TestButton.OnEvent(
        "Click",
        TestClick
    )

    FooterText := MainGui.AddText(
        "x25 y555 w555 h20",
        ""
    )

    FooterText.SetFont(
        "s8 c7F8797",
        "Segoe UI"
    )

    MainGui.OnEvent(
        "Close",
        (*) => HideUI()
    )

    MainGui.OnEvent(
        "Escape",
        (*) => HideUI()
    )

    guiReady := true

    ApplyTransparency()
    ApplyAlwaysOnTop()

    UpdateStaticControls()
    ShowPage("Clicker")

    MainGui.Show(
        "w604 h590"
    )
}


BuildClickerPage()
{
    global MainGui

    global cps
    global pulseMs
    global placementClicks
    global placementInterval

    global clickButton
    global wheelMode
    global clickMode

    global CPSValue
    global PulseValue
    global PlacementClicksValue
    global PlacementIntervalValue

    global CPSControl
    global PulseControl
    global PlacementClicksControl
    global PlacementIntervalControl

    global ClickButtonControl
    global WheelControl
    global ModeControl

    page := "Clicker"

    AddPageControl(
        page,
        MainGui.AddGroupBox(
            "x24 y160 w556 h320",
            "CLICK / BLOCK PLACEMENT"
        )
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y190 w180 h20",
            "Continuous CPS"
        )
    )

    CPSValue := AddPageControl(
        page,
        MainGui.AddText(
            "x475 y190 w80 h20 Right",
            cps " CPS"
        )
    )

    CPSControl := AddPageControl(
        page,
        MainGui.AddSlider(
            "x48 y215 w507 h25 Range1-100 ToolTip",
            cps
        )
    )

    CPSControl.OnEvent(
        "Change",
        UpdateCPS
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y250 w180 h20",
            "Mouse Pulse"
        )
    )

    PulseValue := AddPageControl(
        page,
        MainGui.AddText(
            "x475 y250 w80 h20 Right",
            pulseMs " ms"
        )
    )

    PulseControl := AddPageControl(
        page,
        MainGui.AddSlider(
            "x48 y275 w507 h25 Range1-10 ToolTip",
            pulseMs
        )
    )

    PulseControl.OnEvent(
        "Change",
        UpdatePulse
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y310 w180 h20",
            "Clicks per Scroll"
        )
    )

    PlacementClicksValue := AddPageControl(
        page,
        MainGui.AddText(
            "x475 y310 w80 h20 Right",
            placementClicks
        )
    )

    PlacementClicksControl := AddPageControl(
        page,
        MainGui.AddSlider(
            "x48 y335 w507 h25 Range1-10 ToolTip",
            placementClicks
        )
    )

    PlacementClicksControl.OnEvent(
        "Change",
        UpdatePlacementClicks
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y370 w180 h20",
            "Placement Interval"
        )
    )

    PlacementIntervalValue := AddPageControl(
        page,
        MainGui.AddText(
            "x475 y370 w80 h20 Right",
            placementInterval " ms"
        )
    )

    PlacementIntervalControl := AddPageControl(
        page,
        MainGui.AddSlider(
            "x48 y395 w507 h25 Range4-50 ToolTip",
            placementInterval
        )
    )

    PlacementIntervalControl.OnEvent(
        "Change",
        UpdatePlacementInterval
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y435 w65 h20",
            "Button"
        )
    )

    ClickButtonControl := AddPageControl(
        page,
        MainGui.AddDropDownList(
            "x115 y432 w110",
            ["Left", "Right", "Middle"]
        )
    )

    ClickButtonControl.Choose(
        clickButton + 1
    )

    ClickButtonControl.OnEvent(
        "Change",
        UpdateClickButton
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x240 y435 w50 h20",
            "Wheel"
        )
    )

    WheelControl := AddPageControl(
        page,
        MainGui.AddDropDownList(
            "x292 y432 w105",
            ["Up", "Down", "Both"]
        )
    )

    WheelControl.Choose(
        wheelMode = "Up"
            ? 1
            : wheelMode = "Down"
                ? 2
                : 3
    )

    WheelControl.OnEvent(
        "Change",
        UpdateWheel
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x412 y435 w40 h20",
            "Mode"
        )
    )

    ModeControl := AddPageControl(
        page,
        MainGui.AddDropDownList(
            "x450 y432 w105",
            ["Single", "Continuous"]
        )
    )

    ModeControl.Choose(
        clickMode = "Single"
            ? 1
            : 2
    )

    ModeControl.OnEvent(
        "Change",
        UpdateMode
    )
}


BuildHotkeysPage()
{
    global MainGui
    global MacroHotkeyControl
    global UIHotkeyControl
    global ExitHotkeyControl

    page := "Hotkeys"

    AddPageControl(
        page,
        MainGui.AddGroupBox(
            "x24 y160 w556 h320",
            "HOTKEY SETTINGS"
        )
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y195 w160 h20",
            "Macro Toggle"
        )
    )

    MacroHotkeyControl := AddPageControl(
        page,
        MainGui.AddEdit(
            "x225 y191 w180 h30",
            ""
        )
    )

    MacroHotkeyControl.SetFont(
        "s9 c20242C",
        "Segoe UI"
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y245 w160 h20",
            "Show / Hide UI"
        )
    )

    UIHotkeyControl := AddPageControl(
        page,
        MainGui.AddEdit(
            "x225 y241 w180 h30",
            ""
        )
    )

    UIHotkeyControl.SetFont(
        "s9 c20242C",
        "Segoe UI"
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y295 w160 h20",
            "Emergency Exit"
        )
    )

    ExitHotkeyControl := AddPageControl(
        page,
        MainGui.AddEdit(
            "x225 y291 w180 h30",
            ""
        )
    )

    ExitHotkeyControl.SetFont(
        "s9 c20242C",
        "Segoe UI"
    )

    HotkeyButton := AddPageControl(
        page,
        MainGui.AddButton(
            "x48 y345 w357 h38",
            "APPLY HOTKEYS"
        )
    )

    HotkeyButton.OnEvent(
        "Click",
        ApplyHotkeys
    )

    ExampleText := AddPageControl(
        page,
        MainGui.AddText(
            "x48 y405 w490 h35",
            "Examples: F6, F8, F12, XButton1, ^F6, +F6"
        )
    )

    ExampleText.SetFont(
        "s8 c7F8797",
        "Segoe UI"
    )
}


BuildBehaviorPage()
{
    global MainGui

    global MinecraftOnlyControl
    global BlockWheelControl
    global SoundControl
    global TopControl
    global StartupControl
    global AnimationControl
    global MouseIDControl

    global mouseId
    global minecraftOnly
    global blockWheel
    global soundEnabled
    global alwaysOnTop
    global startMinimized
    global animationEnabled

    page := "Behavior"

    AddPageControl(
        page,
        MainGui.AddGroupBox(
            "x24 y160 w556 h320",
            "BEHAVIOR"
        )
    )

    MinecraftOnlyControl := AddPageControl(
        page,
        MainGui.AddCheckBox(
            "x48 y195 w220 h30",
            "Target-only mode"
        )
    )

    MinecraftOnlyControl.Value := minecraftOnly

    BlockWheelControl := AddPageControl(
        page,
        MainGui.AddCheckBox(
            "x48 y240 w220 h30",
            "Block original wheel"
        )
    )

    BlockWheelControl.Value := blockWheel

    SoundControl := AddPageControl(
        page,
        MainGui.AddCheckBox(
            "x48 y285 w220 h30",
            "Sound feedback"
        )
    )

    SoundControl.Value := soundEnabled

    TopControl := AddPageControl(
        page,
        MainGui.AddCheckBox(
            "x310 y195 w220 h30",
            "Always on top"
        )
    )

    TopControl.Value := alwaysOnTop

    StartupControl := AddPageControl(
        page,
        MainGui.AddCheckBox(
            "x310 y240 w220 h30",
            "Start minimized"
        )
    )

    StartupControl.Value := startMinimized

    AnimationControl := AddPageControl(
        page,
        MainGui.AddCheckBox(
            "x310 y285 w220 h30",
            "Status animation"
        )
    )

    AnimationControl.Value := animationEnabled

    for ctrl in [
        MinecraftOnlyControl,
        BlockWheelControl,
        SoundControl,
        TopControl,
        StartupControl,
        AnimationControl
    ]
    {
        ctrl.OnEvent(
            "Click",
            SaveBehavior
        )
    }

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y340 w180 h20",
            "Interception Mouse ID"
        )
    )

    MouseIDControl := AddPageControl(
        page,
        MainGui.AddEdit(
            "x225 y336 w120 h30",
            mouseId
        )
    )

    MouseIDControl.SetFont(
        "s9 c20242C",
        "Segoe UI"
    )

    MouseIDButton := AddPageControl(
        page,
        MainGui.AddButton(
            "x360 y336 w185 h30",
            "APPLY MOUSE ID"
        )
    )

    MouseIDButton.OnEvent(
        "Click",
        ApplyMouseID
    )

    InfoText := AddPageControl(
        page,
        MainGui.AddText(
            "x48 y395 w490 h40",
            "Each wheel event queues placement clicks.`n"
            "Use a low interval for faster placement."
        )
    )

    InfoText.SetFont(
        "s8 c7F8797",
        "Segoe UI"
    )
}


BuildAppearancePage()
{
    global MainGui
    global transparency
    global TransparencyControl
    global TransparencyValue

    page := "Appearance"

    AddPageControl(
        page,
        MainGui.AddGroupBox(
            "x24 y160 w556 h320",
            "INTERFACE"
        )
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y195 w190 h20",
            "Window Transparency"
        )
    )

    TransparencyValue := AddPageControl(
        page,
        MainGui.AddText(
            "x475 y195 w80 h20 Right",
            transparency
        )
    )

    TransparencyControl := AddPageControl(
        page,
        MainGui.AddSlider(
            "x48 y220 w507 h28 Range120-255 ToolTip",
            transparency
        )
    )

    TransparencyControl.OnEvent(
        "Change",
        UpdateTransparency
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y275 w190 h20",
            "Status animation"
        )
    )

    AnimationButton := AddPageControl(
        page,
        MainGui.AddButton(
            "x225 y267 w180 h30",
            "TOGGLE ANIMATION"
        )
    )

    AnimationButton.OnEvent(
        "Click",
        ToggleAnimation
    )

    AnimationText := AddPageControl(
        page,
        MainGui.AddText(
            "x48 y330 w490 h30",
            "GUI status updates are kept outside the click scheduler."
        )
    )

    AnimationText.SetFont(
        "s8 c7F8797",
        "Segoe UI"
    )
}


BuildProgramPage()
{
    global MainGui
    global appName
    global targetExe
    global AppNameControl
    global TargetExeControl

    page := "Program"

    AddPageControl(
        page,
        MainGui.AddGroupBox(
            "x24 y160 w556 h320",
            "PROGRAM TARGET"
        )
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y195 w150 h20",
            "Program Name"
        )
    )

    AppNameControl := AddPageControl(
        page,
        MainGui.AddEdit(
            "x210 y191 w335 h30",
            appName
        )
    )

    AppNameControl.SetFont(
        "s9 c20242C",
        "Segoe UI"
    )

    AddPageControl(
        page,
        MainGui.AddText(
            "x48 y250 w150 h20",
            "Executable Name"
        )
    )

    TargetExeControl := AddPageControl(
        page,
        MainGui.AddEdit(
            "x210 y246 w335 h30",
            targetExe
        )
    )

    TargetExeControl.SetFont(
        "s9 c20242C",
        "Segoe UI"
    )

    ProgramButton := AddPageControl(
        page,
        MainGui.AddButton(
            "x48 y300 w497 h40",
            "APPLY PROGRAM"
        )
    )

    ProgramButton.OnEvent(
        "Click",
        ApplyProgram
    )

    ProgramText := AddPageControl(
        page,
        MainGui.AddText(
            "x48 y360 w490 h45",
            "Example: Minecraft.Windows.exe`n"
            "Use Task Manager to verify the executable name."
        )
    )

    ProgramText.SetFont(
        "s8 c7F8797",
        "Segoe UI"
    )
}


AddPageControl(page, control)
{
    global PageControls

    if !PageControls.Has(page)
        PageControls[page] := []

    PageControls[page].Push(control)

    control.Visible := false

    return control
}


SwitchPage(page, *)
{
    ShowPage(page)
}


ShowPage(page)
{
    global activePage
    global PageControls
    global TabButtons

    if !PageControls.Has(page)
        return

    for name, controls in PageControls
    {
        visible := name = page

        for ctrl in controls
            ctrl.Visible := visible
    }

    activePage := page

    for name, button in TabButtons
        button.SetFont(
            "s9 c20242C",
            "Segoe UI"
        )
}


UpdateStaticControls()
{
    global MacroHotkeyControl
    global UIHotkeyControl
    global ExitHotkeyControl
    global MouseIDControl

    global TransparencyControl
    global TransparencyValue

    global AppNameControl
    global TargetExeControl

    global macroHotkey
    global uiHotkey
    global exitHotkey

    global mouseId
    global transparency

    global appName
    global targetExe

    MacroHotkeyControl.Value := macroHotkey
    UIHotkeyControl.Value := uiHotkey
    ExitHotkeyControl.Value := exitHotkey

    MouseIDControl.Value := mouseId

    TransparencyControl.Value := transparency
    TransparencyValue.Text := transparency

    AppNameControl.Value := appName
    TargetExeControl.Value := targetExe

    UpdateClickerDisplays()
    UpdateToggleButton()
}


UpdateClickerDisplays()
{
    global CPSValue
    global PulseValue
    global PlacementClicksValue
    global PlacementIntervalValue

    global CPSControl
    global PulseControl
    global PlacementClicksControl
    global PlacementIntervalControl

    global cps
    global pulseMs
    global placementClicks
    global placementInterval

    CPSValue.Text := cps " CPS"
    PulseValue.Text := pulseMs " ms"
    PlacementClicksValue.Text := placementClicks
    PlacementIntervalValue.Text := placementInterval " ms"

    CPSControl.Value := cps
    PulseControl.Value := pulseMs
    PlacementClicksControl.Value := placementClicks
    PlacementIntervalControl.Value := placementInterval
}


UpdateToggleButton()
{
    global ToggleButton
    global enabled

    if enabled
        ToggleButton.Text := "DISABLE MACRO"
    else
        ToggleButton.Text := "ENABLE MACRO"
}


UpdateCPS(ctrl, *)
{
    global cps
    global CPSValue

    cps := Integer(ctrl.Value)

    CPSValue.Text := cps " CPS"

    SaveSettings()
}


UpdatePulse(ctrl, *)
{
    global pulseMs
    global PulseValue

    pulseMs := Integer(ctrl.Value)

    PulseValue.Text := pulseMs " ms"

    SaveSettings()
}


UpdatePlacementClicks(ctrl, *)
{
    global placementClicks
    global PlacementClicksValue

    placementClicks := Integer(ctrl.Value)

    PlacementClicksValue.Text := placementClicks

    SaveSettings()
}


UpdatePlacementInterval(ctrl, *)
{
    global placementInterval
    global PlacementIntervalValue

    placementInterval := Integer(ctrl.Value)

    PlacementIntervalValue.Text := placementInterval " ms"

    SaveSettings()
}


UpdateClickButton(ctrl, *)
{
    global clickButton

    clickButton := ctrl.Value - 1

    SaveSettings()
}


UpdateWheel(ctrl, *)
{
    global wheelMode

    if ctrl.Value = 1
        wheelMode := "Up"
    else if ctrl.Value = 2
        wheelMode := "Down"
    else
        wheelMode := "Both"

    SaveSettings()
}


UpdateMode(ctrl, *)
{
    global clickMode

    if ctrl.Value = 1
        clickMode := "Single"
    else
        clickMode := "Continuous"

    StopAllClicking()

    SaveSettings()
}


ApplyMouseID(*)
{
    global MouseIDControl
    global mouseId
    global enabled

    value := Trim(MouseIDControl.Value)

    if !RegExMatch(value, "^\d+$")
    {
        MsgBox(
            "Mouse ID must be a number.",
            "Invalid Mouse ID",
            "Icon!"
        )

        return
    }

    newID := Integer(value)

    if newID < 1
    {
        MsgBox(
            "Invalid Mouse ID.",
            "Error",
            "Icon!"
        )

        return
    }

    wasEnabled := enabled

    if wasEnabled
        DisableWheel()

    mouseId := newID

    if wasEnabled
        EnableWheel()

    SaveSettings()

    SoundFeedback(850)
}


RegisterHotkeys()
{
    global macroHotkey
    global uiHotkey
    global exitHotkey

    try
        Hotkey(
            macroHotkey,
            ToggleMacro,
            "On"
        )
    catch
    {
        macroHotkey := "F6"

        try
            Hotkey(
                macroHotkey,
                ToggleMacro,
                "On"
            )
    }

    try
        Hotkey(
            uiHotkey,
            ToggleUI,
            "On"
        )
    catch
    {
        uiHotkey := "F8"

        try
            Hotkey(
                uiHotkey,
                ToggleUI,
                "On"
            )
    }

    try
        Hotkey(
            exitHotkey,
            EmergencyExit,
            "On"
        )
    catch
    {
        exitHotkey := "F12"

        try
            Hotkey(
                exitHotkey,
                EmergencyExit,
                "On"
            )
    }

    SaveSettings()
}


ApplyHotkeys(*)
{
    global MacroHotkeyControl
    global UIHotkeyControl
    global ExitHotkeyControl

    global macroHotkey
    global uiHotkey
    global exitHotkey

    newMacro := Trim(
        MacroHotkeyControl.Value
    )

    newUI := Trim(
        UIHotkeyControl.Value
    )

    newExit := Trim(
        ExitHotkeyControl.Value
    )

    if !newMacro
        newMacro := macroHotkey

    if !newUI
        newUI := uiHotkey

    if !newExit
        newExit := exitHotkey

    try Hotkey(
        macroHotkey,
        "Off"
    )

    try Hotkey(
        uiHotkey,
        "Off"
    )

    try Hotkey(
        exitHotkey,
        "Off"
    )

    try
    {
        Hotkey(
            newMacro,
            ToggleMacro,
            "On"
        )

        Hotkey(
            newUI,
            ToggleUI,
            "On"
        )

        Hotkey(
            newExit,
            EmergencyExit,
            "On"
        )
    }
    catch Error as err
    {
        RegisterHotkeys()

        MsgBox(
            "Unable to register the selected hotkeys.`n`n"
            err.Message,
            "Hotkey Error",
            "Icon!"
        )

        return
    }

    macroHotkey := newMacro
    uiHotkey := newUI
    exitHotkey := newExit

    SaveSettings()

    SoundFeedback(900)
}


SaveBehavior(*)
{
    global MinecraftOnlyControl
    global BlockWheelControl
    global SoundControl
    global TopControl
    global StartupControl
    global AnimationControl

    global minecraftOnly
    global blockWheel
    global soundEnabled
    global alwaysOnTop
    global startMinimized
    global animationEnabled

    global enabled

    minecraftOnly := (
        MinecraftOnlyControl.Value = 1
    )

    blockWheel := (
        BlockWheelControl.Value = 1
    )

    soundEnabled := (
        SoundControl.Value = 1
    )

    alwaysOnTop := (
        TopControl.Value = 1
    )

    startMinimized := (
        StartupControl.Value = 1
    )

    animationEnabled := (
        AnimationControl.Value = 1
    )

    if enabled
    {
        DisableWheel()
        EnableWheel()
    }

    ApplyAlwaysOnTop()
    SaveSettings()
}


UpdateTransparency(ctrl, *)
{
    global transparency
    global TransparencyValue

    transparency := Integer(
        ctrl.Value
    )

    TransparencyValue.Text := transparency

    ApplyTransparency()
    SaveSettings()
}


ApplyTransparency()
{
    global MainGui
    global transparency

    try
        WinSetTransparent(
            transparency,
            MainGui
        )
}


ApplyAlwaysOnTop()
{
    global MainGui
    global alwaysOnTop

    try
        WinSetAlwaysOnTop(
            alwaysOnTop,
            MainGui
        )
}


ToggleAnimation(*)
{
    global animationEnabled
    global AnimationControl

    animationEnabled := !animationEnabled

    AnimationControl.Value := animationEnabled

    SaveSettings()
}


ApplyProgram(*)
{
    global AppNameControl
    global TargetExeControl

    global appName
    global targetExe

    global HeaderTitle
    global MainGui

    newName := Trim(
        AppNameControl.Value
    )

    newExe := Trim(
        TargetExeControl.Value
    )

    if !newName
        newName := "Minecraft GDK Scroll Clicker"

    if !newExe
    {
        MsgBox(
            "Executable name cannot be empty.",
            "Invalid Program",
            "Icon!"
        )

        return
    }

    appName := newName
    targetExe := newExe

    MainGui.Title := appName
    HeaderTitle.Text := appName

    SaveSettings()

    SoundFeedback(900)
}


ToggleMacro(*)
{
    global enabled

    if enabled
        DisableMacro()
    else
        EnableMacro()
}


EnableMacro()
{
    global enabled

    enabled := true

    ClearPlacementState()

    EnableWheel()

    UpdateToggleButton()

    SaveSettings()

    SoundFeedback(900)
}


DisableMacro()
{
    global enabled

    enabled := false

    DisableWheel()

    StopAllClicking()

    UpdateToggleButton()

    SaveSettings()

    SoundFeedback(450)
}


EnableWheel()
{
    global AHI
    global mouseId
    global wheelSubscribed
    global blockWheel

    if wheelSubscribed
        return

    try
    {
        AHI.SubscribeMouseButton(
            mouseId,
            5,
            blockWheel,
            WheelHandler
        )

        wheelSubscribed := true
    }
    catch Error as err
    {
        wheelSubscribed := false

        MsgBox(
            "Unable to subscribe to Mouse ID "
            mouseId
            ".`n`n"
            err.Message,
            "AutoHotInterception",
            "Icon!"
        )
    }
}


DisableWheel()
{
    global AHI
    global mouseId
    global wheelSubscribed

    if !wheelSubscribed
        return

    try
    {
        AHI.UnsubscribeMouseButton(
            mouseId,
            5
        )
    }
    catch
    {
    }

    wheelSubscribed := false
}


WheelHandler(state)
{
    global enabled
    global minecraftOnly
    global wheelMode
    global clickMode
    global placementClicks

    if !enabled
        return

    if minecraftOnly && !IsTargetActive()
        return

    if wheelMode = "Up" && state != 1
        return

    if wheelMode = "Down" && state != -1
        return

    if clickMode = "Single"
    {
        QueuePlacementClicks(
            placementClicks
        )
    }
    else
    {
        StartContinuousClicking()
    }
}


QueuePlacementClicks(amount)
{
    global placementQueue
    global placementActive
    global placementNextTime

    if amount < 1
        return

    placementQueue += amount

    if placementQueue > 1000
        placementQueue := 1000

    if !placementActive
    {
        placementActive := true
        placementNextTime := QPCMilliseconds()
    }
}


PlacementScheduler()
{
    global enabled
    global placementQueue
    global placementActive
    global placementPressed
    global placementReleaseTime
    global placementNextTime
    global placementInterval
    global pulseMs

    if !placementActive
        return

    if !enabled
    {
        ClearPlacementState()
        return
    }

    if !IsTargetActive()
    {
        ClearPlacementState()
        return
    }

    now := QPCMilliseconds()

    if placementPressed
    {
        if now >= placementReleaseTime
        {
            ReleasePlacementButton()

            placementPressed := false

            if placementQueue <= 0
            {
                ClearPlacementState()
                return
            }

            placementNextTime := now + placementInterval
        }

        return
    }

    if placementQueue <= 0
    {
        ClearPlacementState()
        return
    }

    if now < placementNextTime
        return

    if PressPlacementButton()
    {
        placementQueue -= 1
        placementPressed := true

        releaseDelay := pulseMs * 1.0

        if releaseDelay < 1
            releaseDelay := 1

        placementReleaseTime := now + releaseDelay
    }
}


PressPlacementButton()
{
    global AHI
    global mouseId
    global clickButton

    try
    {
        AHI.SendMouseButtonEvent(
            mouseId,
            clickButton,
            1
        )

        return true
    }
    catch
    {
        return false
    }
}


ReleasePlacementButton()
{
    global AHI
    global mouseId
    global clickButton

    try
    {
        AHI.SendMouseButtonEvent(
            mouseId,
            clickButton,
            0
        )
    }
    catch
    {
    }
}


ClearPlacementState()
{
    global placementQueue
    global placementActive
    global placementPressed
    global placementReleaseTime
    global placementNextTime

    if placementPressed
        ReleasePlacementButton()

    placementQueue := 0
    placementActive := false
    placementPressed := false
    placementReleaseTime := 0.0
    placementNextTime := 0.0
}


StartContinuousClicking()
{
    global clicking
    global continuousNextPress
    global continuousEndTime
    global continuousPressed
    global continuousReleaseTime
    global cps
    global burstDuration

    if clicking
        return

    clicking := true
    continuousPressed := false

    now := QPCMilliseconds()

    continuousNextPress := now
    continuousEndTime := now + burstDuration
    continuousReleaseTime := 0.0
}


ContinuousScheduler()
{
    global clicking
    global enabled
    global cps
    global continuousNextPress
    global continuousEndTime
    global continuousPressed
    global continuousReleaseTime
    global pulseMs

    if !clicking
        return

    if !enabled
    {
        StopContinuousClicking()
        return
    }

    if !IsTargetActive()
    {
        StopContinuousClicking()
        return
    }

    now := QPCMilliseconds()

    if now >= continuousEndTime
    {
        StopContinuousClicking()
        return
    }

    if continuousPressed
        return

    if now < continuousNextPress
        return

    interval := 1000.0 / cps

    if PressPlacementButton()
    {
        continuousPressed := true
        continuousReleaseTime := now + pulseMs

        continuousNextPress += interval

        if continuousNextPress <= now
            continuousNextPress := now + interval
    }
}


ContinuousReleaseScheduler()
{
    global clicking
    global continuousPressed
    global continuousReleaseTime

    if !clicking
        return

    if !continuousPressed
        return

    now := QPCMilliseconds()

    if now < continuousReleaseTime
        return

    ReleasePlacementButton()

    continuousPressed := false
}


StopContinuousClicking()
{
    global clicking
    global continuousPressed
    global continuousNextPress
    global continuousEndTime
    global continuousReleaseTime

    if continuousPressed
        ReleasePlacementButton()

    clicking := false
    continuousPressed := false

    continuousNextPress := 0.0
    continuousEndTime := 0.0
    continuousReleaseTime := 0.0
}


StopAllClicking()
{
    StopContinuousClicking()
    ClearPlacementState()
}


TestClick(*)
{
    global minecraftOnly

    if minecraftOnly && !IsTargetActive()
    {
        MsgBox(
            "The selected target program is not active.",
            "Test Click",
            "Icon!"
        )

        return
    }

    QueuePlacementClicks(1)
}


IsTargetActive()
{
    global targetExe

    if !targetExe
        return false

    return WinActive(
        "ahk_exe " targetExe
    ) != 0
}


UpdateStatus()
{
    global guiReady

    global MacroStatus
    global TargetStatus
    global FooterText

    global enabled
    global cps
    global pulseMs
    global placementClicks
    global placementInterval
    global placementQueue
    global clickMode

    global lastMacroState
    global lastTargetState
    global lastFooter

    if !guiReady
        return

    targetActive := IsTargetActive()

    if enabled != lastMacroState
    {
        if enabled
        {
            MacroStatus.Text := "●  MACRO ON"

            MacroStatus.SetFont(
                "s9 Bold c6BE68",
                "Segoe UI"
            )
        }
        else
        {
            MacroStatus.Text := "●  MACRO OFF"

            MacroStatus.SetFont(
                "s9 Bold cF16A6A",
                "Segoe UI"
            )
        }

        lastMacroState := enabled
    }

    if targetActive != lastTargetState
    {
        if targetActive
        {
            TargetStatus.Text := "●  TARGET ACTIVE"

            TargetStatus.SetFont(
                "s9 Bold c6BE68",
                "Segoe UI"
            )
        }
        else
        {
            TargetStatus.Text := "●  TARGET INACTIVE"

            TargetStatus.SetFont(
                "s9 Bold cF16A6A",
                "Segoe UI"
            )
        }

        lastTargetState := targetActive
    }

    footer := cps " CPS | " pulseMs " ms | " placementClicks " clicks/scroll | " placementInterval " ms | Queue: " placementQueue

    if footer != lastFooter
    {
        FooterText.Text := footer
        lastFooter := footer
    }
}


ToggleUI(*)
{
    global uiVisible

    if uiVisible
        HideUI()
    else
        ShowUI()
}


ShowUI()
{
    global MainGui
    global uiVisible

    uiVisible := true

    MainGui.Show()
}


HideUI()
{
    global MainGui
    global uiVisible

    uiVisible := false

    MainGui.Hide()
}


DragWindow()
{
    global MainGui

    PostMessage(
        0xA1,
        2,
        0,
        ,
        "ahk_id " MainGui.Hwnd
    )
}


SoundFeedback(freq)
{
    global soundEnabled

    if soundEnabled
        SoundBeep(
            freq,
            60
        )
}


QPCMilliseconds()
{
    static frequency := 0
    static counter := 0

    if !frequency
    {
        DllCall(
            "QueryPerformanceFrequency",
            "Int64*",
            &frequency
        )
    }

    DllCall(
        "QueryPerformanceCounter",
        "Int64*",
        &counter
    )

    return counter * 1000.0 / frequency
}


LoadSettings()
{
    global ConfigFile

    global mouseId
    global clickButton
    global wheelMode
    global cps
    global pulseMs
    global clickMode
    global burstDuration

    global placementClicks
    global placementInterval

    global enabled
    global minecraftOnly
    global blockWheel
    global soundEnabled

    global alwaysOnTop
    global startMinimized
    global transparency

    global macroHotkey
    global uiHotkey
    global exitHotkey

    global appName
    global targetExe
    global animationEnabled

    if !FileExist(ConfigFile)
        return

    mouseId := ReadInt(
        "Clicker",
        "MouseID",
        mouseId
    )

    clickButton := Clamp(
        ReadInt(
            "Clicker",
            "ClickButton",
            clickButton
        ),
        0,
        2
    )

    cps := Clamp(
        ReadInt(
            "Clicker",
            "CPS",
            cps
        ),
        1,
        100
    )

    pulseMs := Clamp(
        ReadInt(
            "Clicker",
            "PulseMS",
            pulseMs
        ),
        1,
        10
    )

    burstDuration := Clamp(
        ReadInt(
            "Clicker",
            "BurstDuration",
            burstDuration
        ),
        50,
        5000
    )

    placementClicks := Clamp(
        ReadInt(
            "Clicker",
            "PlacementClicks",
            placementClicks
        ),
        1,
        10
    )

    placementInterval := Clamp(
        ReadInt(
            "Clicker",
            "PlacementInterval",
            placementInterval
        ),
        4,
        50
    )

    wheelMode := IniRead(
        ConfigFile,
        "Clicker",
        "WheelMode",
        wheelMode
    )

    clickMode := IniRead(
        ConfigFile,
        "Clicker",
        "ClickMode",
        clickMode
    )

    enabled :=
        ReadInt(
            "Clicker",
            "Enabled",
            0
        ) = 1

    minecraftOnly :=
        ReadInt(
            "Behavior",
            "MinecraftOnly",
            1
        ) = 1

    blockWheel :=
        ReadInt(
            "Behavior",
            "BlockWheel",
            1
        ) = 1

    soundEnabled :=
        ReadInt(
            "Behavior",
            "Sound",
            1
        ) = 1

    alwaysOnTop :=
        ReadInt(
            "Appearance",
            "AlwaysOnTop",
            1
        ) = 1

    startMinimized :=
        ReadInt(
            "Appearance",
            "StartMinimized",
            0
        ) = 1

    transparency := Clamp(
        ReadInt(
            "Appearance",
            "Transparency",
            transparency
        ),
        120,
        255
    )

    animationEnabled :=
        ReadInt(
            "Appearance",
            "Animations",
            1
        ) = 1

    appName := IniRead(
        ConfigFile,
        "Program",
        "Name",
        appName
    )

    targetExe := IniRead(
        ConfigFile,
        "Program",
        "Executable",
        targetExe
    )

    macroHotkey := IniRead(
        ConfigFile,
        "Hotkeys",
        "Macro",
        macroHotkey
    )

    uiHotkey := IniRead(
        ConfigFile,
        "Hotkeys",
        "UI",
        uiHotkey
    )

    exitHotkey := IniRead(
        ConfigFile,
        "Hotkeys",
        "Exit",
        exitHotkey
    )

    if !appName
        appName := "Minecraft GDK Scroll Clicker"

    if !targetExe
        targetExe := "Minecraft.Windows.exe"

    if wheelMode != "Up"
        && wheelMode != "Down"
        && wheelMode != "Both"
    {
        wheelMode := "Both"
    }

    if clickMode != "Single"
        && clickMode != "Continuous"
    {
        clickMode := "Single"
    }
}


ReadInt(section, key, defaultValue)
{
    global ConfigFile

    value := IniRead(
        ConfigFile,
        section,
        key,
        defaultValue
    )

    try
    {
        return Integer(value)
    }
    catch
    {
        return defaultValue
    }
}


Clamp(value, minimum, maximum)
{
    if value < minimum
        return minimum

    if value > maximum
        return maximum

    return value
}


SaveSettings()
{
    global ConfigFile

    global mouseId
    global clickButton
    global wheelMode
    global cps
    global pulseMs
    global clickMode
    global burstDuration

    global placementClicks
    global placementInterval

    global enabled
    global minecraftOnly
    global blockWheel
    global soundEnabled

    global alwaysOnTop
    global startMinimized
    global transparency

    global macroHotkey
    global uiHotkey
    global exitHotkey

    global appName
    global targetExe
    global animationEnabled

    IniWrite(
        mouseId,
        ConfigFile,
        "Clicker",
        "MouseID"
    )

    IniWrite(
        clickButton,
        ConfigFile,
        "Clicker",
        "ClickButton"
    )

    IniWrite(
        wheelMode,
        ConfigFile,
        "Clicker",
        "WheelMode"
    )

    IniWrite(
        cps,
        ConfigFile,
        "Clicker",
        "CPS"
    )

    IniWrite(
        pulseMs,
        ConfigFile,
        "Clicker",
        "PulseMS"
    )

    IniWrite(
        clickMode,
        ConfigFile,
        "Clicker",
        "ClickMode"
    )

    IniWrite(
        burstDuration,
        ConfigFile,
        "Clicker",
        "BurstDuration"
    )

    IniWrite(
        placementClicks,
        ConfigFile,
        "Clicker",
        "PlacementClicks"
    )

    IniWrite(
        placementInterval,
        ConfigFile,
        "Clicker",
        "PlacementInterval"
    )

    IniWrite(
        enabled ? 1 : 0,
        ConfigFile,
        "Clicker",
        "Enabled"
    )

    IniWrite(
        minecraftOnly ? 1 : 0,
        ConfigFile,
        "Behavior",
        "MinecraftOnly"
    )

    IniWrite(
        blockWheel ? 1 : 0,
        ConfigFile,
        "Behavior",
        "BlockWheel"
    )

    IniWrite(
        soundEnabled ? 1 : 0,
        ConfigFile,
        "Behavior",
        "Sound"
    )

    IniWrite(
        alwaysOnTop ? 1 : 0,
        ConfigFile,
        "Appearance",
        "AlwaysOnTop"
    )

    IniWrite(
        startMinimized ? 1 : 0,
        ConfigFile,
        "Appearance",
        "StartMinimized"
    )

    IniWrite(
        transparency,
        ConfigFile,
        "Appearance",
        "Transparency"
    )

    IniWrite(
        animationEnabled ? 1 : 0,
        ConfigFile,
        "Appearance",
        "Animations"
    )

    IniWrite(
        appName,
        ConfigFile,
        "Program",
        "Name"
    )

    IniWrite(
        targetExe,
        ConfigFile,
        "Program",
        "Executable"
    )

    IniWrite(
        macroHotkey,
        ConfigFile,
        "Hotkeys",
        "Macro"
    )

    IniWrite(
        uiHotkey,
        ConfigFile,
        "Hotkeys",
        "UI"
    )

    IniWrite(
        exitHotkey,
        ConfigFile,
        "Hotkeys",
        "Exit"
    )
}


EmergencyExit(*)
{
    global AHI
    global mouseId
    global wheelSubscribed

    StopAllClicking()

    if wheelSubscribed
    {
        try
        {
            AHI.UnsubscribeMouseButton(
                mouseId,
                5
            )
        }
        catch
        {
        }

        wheelSubscribed := false
    }

    ExitApp()
}