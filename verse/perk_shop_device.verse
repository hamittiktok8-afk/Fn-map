# PERK-SHOP: "Flying" und "Immortal" (je 300 V-Bucks).
#
# WICHTIG: Echte V-Bucks kann man NUR ueber Epics offizielles
# "In-Island Transactions"-System verlangen (siehe README).
# Dieses Geraet enthaelt die komplette Perk-Logik. Solange
# FreeTestMode = true ist, bekommt man die Perks zum Testen gratis.
# Mit dem echten Shop verbindest du einfach GrantFly / GrantImmortal.
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }

# Gekaufte Perks werden gespeichert (bleiben auch nach dem Verlassen der Map).
perk_save := class<final><persistable>:
    HasFly : logic = false
    HasImmortal : logic = false

var PerkSaves : weak_map(player, perk_save) = map{}

perk_shop_device := class(creative_device):

    @editable FlyBuyButton : button_device = button_device{}
    @editable ImmortalBuyButton : button_device = button_device{}

    # Item, das Fliegen ermoeglicht (z.B. Jetpack) - im Granter auswaehlen
    @editable FlyItemGranter : item_granter_device = item_granter_device{}

    # Alle Spawn-Pads: nach jedem Respawn werden Perks neu gegeben
    @editable AllSpawners : []player_spawner_device = array{}

    @editable ImmortalMaxHealth : float = 10000.0
    @editable FlyPriceVBucks : int = 300
    @editable ImmortalPriceVBucks : int = 300

    # true = Perks gratis (zum Testen). false = nur ueber echten Shop.
    @editable FreeTestMode : logic = true

    @editable Hud : hud_message_device = hud_message_device{}

    OnBegin<override>()<suspends> : void =
        FlyBuyButton.InteractedWithEvent.Subscribe(OnFlyButton)
        ImmortalBuyButton.InteractedWithEvent.Subscribe(OnImmortalButton)
        for (S : AllSpawners):
            S.SpawnedEvent.Subscribe(OnSpawned)
        ImmortalLoop()

    Say(Text : string) : void =
        Hud.SetText(ToMessage(Text))
        Hud.Show()

    OnFlyButton(Agent : agent) : void =
        if (FreeTestMode?):
            GrantFly(Agent)
        else:
            Say("Flying kostet {FlyPriceVBucks} V-Bucks - bitte im Shop kaufen")

    OnImmortalButton(Agent : agent) : void =
        if (FreeTestMode?):
            GrantImmortal(Agent)
        else:
            Say("Immortal kostet {ImmortalPriceVBucks} V-Bucks - bitte im Shop kaufen")

    GetSave(Player : player)<transacts> : perk_save =
        if (S := PerkSaves[Player]) then S else perk_save{}

    HasFly(Agent : agent)<decides><transacts> : void =
        Player := player[Agent]
        GetSave(Player).HasFly?

    HasImmortal(Agent : agent)<decides><transacts> : void =
        Player := player[Agent]
        GetSave(Player).HasImmortal?

    # >>> Diese beiden Funktionen nach einem echten Kauf aufrufen <<<
    GrantFly<public>(Agent : agent) : void =
        if (Player := player[Agent]):
            Old := GetSave(Player)
            if (set PerkSaves[Player] = perk_save{HasFly := true, HasImmortal := Old.HasImmortal}) {}
        FlyItemGranter.GrantItem(Agent)
        Say("Perk FLYING aktiviert!")

    GrantImmortal<public>(Agent : agent) : void =
        if (Player := player[Agent]):
            Old := GetSave(Player)
            if (set PerkSaves[Player] = perk_save{HasFly := Old.HasFly, HasImmortal := true}) {}
        Say("Perk IMMORTAL aktiviert!")

    OnSpawned(Agent : agent) : void =
        if (HasFly[Agent]):
            FlyItemGranter.GrantItem(Agent)

    # Haelt die Leben aller Immortal-Spieler dauerhaft voll.
    ImmortalLoop()<suspends> : void =
        loop:
            for (P : GetPlayspace().GetPlayers(), HasImmortal[P], FC := P.GetFortCharacter[]):
                if (FC.GetMaxHealth() < ImmortalMaxHealth):
                    FC.SetMaxHealth(ImmortalMaxHealth)
                if (FC.GetHealth() < FC.GetMaxHealth()):
                    FC.SetHealth(FC.GetMaxHealth())
                if (FC.GetShield() < FC.GetMaxShield()):
                    FC.SetShield(FC.GetMaxShield())
            Sleep(0.1)
