# GEHEIMCODE-PANEL: Spieler drueckt einen Knopf -> Ziffernblock erscheint.
# Richtiger Code (Standard 1940) -> Teleport in den geheimen Raum
# und das OP XP-Trampolin wird fuer diesen Spieler freigeschaltet.
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }

keypad_panel := class:
    Canvas : canvas
    Display : text_block
    var Entered : string = ""
    var IsOpen : logic = false

keypad_digit_handler := class:
    Owner : secret_code_device
    Digit : string
    OnClick(Msg : widget_message) : void =
        Owner.PressDigit(Msg.Player, Digit)

secret_code_device := class(creative_device):

    # Knopf am Panel in der Lobby
    @editable OpenPanelButton : button_device = button_device{}
    @editable SecretCode : string = "1940"
    @editable SecretRoomTeleporter : teleporter_device = teleporter_device{}
    @editable Trampoline : xp_trampoline_device = xp_trampoline_device{}

    var Panels : [player]keypad_panel = map{}

    OnBegin<override>()<suspends> : void =
        OpenPanelButton.InteractedWithEvent.Subscribe(OnOpenPanel)

    OnOpenPanel(Agent : agent) : void =
        if (Player := player[Agent]):
            Panel := GetOrCreatePanel(Player)
            set Panel.Entered = ""
            Panel.Display.SetText(ToMessage("Geheimcode eingeben"))
            if (not Panel.IsOpen?, PlayerUI := GetPlayerUI[Player]):
                PlayerUI.AddWidget(Panel.Canvas, player_ui_slot{InputMode := ui_input_mode.All})
                set Panel.IsOpen = true

    ClosePanel(Player : player) : void =
        if (Panel := Panels[Player], Panel.IsOpen?, PlayerUI := GetPlayerUI[Player]):
            PlayerUI.RemoveWidget(Panel.Canvas)
            set Panel.IsOpen = false

    PressDigit(Player : player, Digit : string) : void =
        if (Panel := Panels[Player]):
            if (Digit = "C"):
                set Panel.Entered = ""
                Panel.Display.SetText(ToMessage("Geheimcode eingeben"))
            else if (Digit = "X"):
                ClosePanel(Player)
            else if (Digit = "OK"):
                Submit(Player, Panel)
            else if (Panel.Entered.Length < 8):
                set Panel.Entered = Panel.Entered + Digit
                Panel.Display.SetText(ToMessage(Panel.Entered))

    Submit(Player : player, Panel : keypad_panel) : void =
        if (Panel.Entered = SecretCode):
            Panel.Display.SetText(ToMessage("RICHTIG! Trampolin freigeschaltet"))
            ClosePanel(Player)
            Trampoline.Unlock(Player)
            SecretRoomTeleporter.Teleport(Player)
        else:
            set Panel.Entered = ""
            Panel.Display.SetText(ToMessage("FALSCH! Nochmal versuchen"))

    GetOrCreatePanel(Player : player) : keypad_panel =
        if (Existing := Panels[Player]):
            Existing
        else:
            NewPanel := BuildPanel()
            if (set Panels[Player] = NewPanel) {}
            NewPanel

    MakeButton(Label : string) : widget =
        B := button_loud{DefaultText := ToMessage(Label)}
        B.OnClick().Subscribe(keypad_digit_handler{Owner := Self, Digit := Label}.OnClick)
        B

    MakeRow(Labels : []string) : widget =
        stack_box:
            Orientation := orientation.Horizontal
            Slots := for (L : Labels):
                stack_box_slot:
                    Widget := MakeButton(L)
                    Padding := margin{Left := 4.0, Top := 4.0, Right := 4.0, Bottom := 4.0}

    BuildPanel() : keypad_panel =
        Display := text_block:
            DefaultText := ToMessage("Geheimcode eingeben")
            DefaultTextColor := NamedColors.White

        Rows : []widget = array{
            Display,
            MakeRow(array{"1", "2", "3"}),
            MakeRow(array{"4", "5", "6"}),
            MakeRow(array{"7", "8", "9"}),
            MakeRow(array{"C", "0", "OK"}),
            MakeRow(array{"X"})}

        Column := stack_box:
            Orientation := orientation.Vertical
            Slots := for (R : Rows):
                stack_box_slot:
                    Widget := R
                    HorizontalAlignment := horizontal_alignment.Center
                    Padding := margin{Left := 4.0, Top := 4.0, Right := 4.0, Bottom := 4.0}

        Background := overlay:
            Slots := array:
                overlay_slot:
                    Widget := color_block{DefaultColor := NamedColors.Black, DefaultOpacity := 0.8}
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                overlay_slot:
                    Widget := Column
                    Padding := margin{Left := 20.0, Top := 20.0, Right := 20.0, Bottom := 20.0}

        Root := canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Background

        keypad_panel{Canvas := Root, Display := Display}
