# TUNG TUNG TUNG SAHUR "SKIN"
# Eigene Spieler-Skins kann man in UEFN nicht hochladen. Darum dieser Trick:
# Der echte Spieler-Charakter wird versteckt und ein Tung-Tung-Tung-Sahur-
# Modell (dein importiertes Prop) folgt dem Spieler die ganze Zeit.
# Knopf nochmal druecken = Skin wieder aus.
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }

sahur_morph := class:
    Prop : creative_prop
    var Active : logic = true

sahur_skin_device := class(creative_device):

    @editable SkinButton : button_device = button_device{}

    # Dein Tung-Tung-Tung-Sahur-Prop (Blueprint aus Creative Prop, OHNE Kollision)
    @editable SahurAsset : creative_prop_asset = DefaultCreativePropAsset

    # Hoehenkorrektur, falls das Modell im Boden steckt oder schwebt
    @editable HeightOffset : float = 0.0

    var Morphs : [agent]sahur_morph = map{}

    OnBegin<override>()<suspends> : void =
        SkinButton.InteractedWithEvent.Subscribe(OnToggle)

    OnToggle(Agent : agent) : void =
        if (Existing := Morphs[Agent], Existing.Active?):
            TurnOff(Agent, Existing)
        else:
            TurnOn(Agent)

    TurnOn(Agent : agent) : void =
        if (FC := Agent.GetFortCharacter[]):
            T := FC.GetTransform()
            Result := SpawnProp(SahurAsset, T.Translation, T.Rotation)
            if (Prop := Result(0)?):
                Morph := sahur_morph{Prop := Prop}
                if (set Morphs[Agent] = Morph) {}
                FC.Hide()
                spawn{ FollowLoop(Agent, Morph) }

    TurnOff(Agent : agent, Morph : sahur_morph) : void =
        set Morph.Active = false
        Morph.Prop.Dispose()
        if (FC := Agent.GetFortCharacter[]):
            FC.Show()

    FollowLoop(Agent : agent, Morph : sahur_morph)<suspends> : void =
        loop:
            if (not Morph.Active?):
                break
            if (FC := Agent.GetFortCharacter[]):
                FC.Hide()
                T := FC.GetTransform()
                Pos := T.Translation + vector3{X := 0.0, Y := 0.0, Z := HeightOffset}
                if (Morph.Prop.TeleportTo[Pos, T.Rotation]) {}
            else:
                # Spieler hat die Map verlassen
                set Morph.Active = false
                Morph.Prop.Dispose()
                break
            Sleep(0.0)
