# OP XP-TRAMPOLIN: Jeder Sprung aufs Trampolin gibt XP (Accolades-Geraet).
# Nur fuer Spieler, die den Geheimcode eingegeben haben (abschaltbar).
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

xp_trampoline_device := class(creative_device):

    # Trigger-Volumen direkt auf dem Trampolin (Bouncer/Trampolin-Prop)
    @editable BounceTriggers : []trigger_device = array{}

    # Accolades-Geraet mit maximalem XP-Wert
    @editable Accolades : accolades_device = accolades_device{}

    # Wie oft hintereinander XP vergeben wird (pro Sprung)
    @editable AwardsPerBounce : int = 3
    @editable CooldownSeconds : float = 0.5
    @editable RequireUnlock : logic = true

    var Unlocked : [agent]logic = map{}
    var LastAward : [agent]float = map{}

    OnBegin<override>()<suspends> : void =
        for (T : BounceTriggers):
            T.TriggeredEvent.Subscribe(OnBounce)

    Unlock(Agent : agent) : void =
        if (set Unlocked[Agent] = true) {}

    IsAllowed(Agent : agent)<decides><transacts> : void =
        not RequireUnlock? or Unlocked[Agent]?

    OnBounce(MaybeAgent : ?agent) : void =
        if (Agent := MaybeAgent?, IsAllowed[Agent]):
            Now := GetSimulationElapsedTime()
            var Last : float = -1000.0
            if (L := LastAward[Agent]):
                set Last = L
            if (Now - Last >= CooldownSeconds):
                if (set LastAward[Agent] = Now) {}
                for (I := 1..AwardsPerBounce):
                    Accolades.Award(Agent)
