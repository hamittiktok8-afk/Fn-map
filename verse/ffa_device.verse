# FREE FOR ALL: Jeder gegen jeden, endlos.
# Loadout: Pump (Episch) + NH AR (Episch) + unendlich Ressourcen.
# Wer stirbt, spawnt in der Lobby und wird automatisch zurueck in die Arena geschickt.
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /Verse.org/Random }

ffa_device := class(creative_device):

    @editable JoinButton : button_device = button_device{}
    # Knopf IN der FFA-Arena zum Verlassen
    @editable LeaveButton : button_device = button_device{}

    @editable ArenaSpawns : []teleporter_device = array{}
    @editable LobbyTeleporter : teleporter_device = teleporter_device{}
    @editable ItemRemover : item_remover_device = item_remover_device{}

    # 2 Granter: Pump (Episch) und NH AR (Episch)
    @editable WeaponGranters : []item_granter_device = array{}

    # Holz / Stein / Metall - wird regelmaessig nachgefuellt = unendlich
    @editable ResourceGranters : []item_granter_device = array{}
    @editable ResourceRefillSeconds : float = 5.0
    @editable ClassSelectors : []class_and_team_selector_device = array{}

    # ALLE Spawn-Pads in der Lobby (dort respawnt man nach einem Tod)
    @editable LobbySpawners : []player_spawner_device = array{}

    # Optional: +1 Punkt pro Elimination
    @editable ElimScore : []score_manager_device = array{}

    @editable Hud : hud_message_device = hud_message_device{}

    var Players : []agent = array{}
    var Subs : [agent]cancelable = map{}

    OnBegin<override>()<suspends> : void =
        JoinButton.InteractedWithEvent.Subscribe(OnJoin)
        LeaveButton.InteractedWithEvent.Subscribe(OnLeave)
        for (S : LobbySpawners):
            S.SpawnedEvent.Subscribe(OnLobbySpawn)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        loop:
            Sleep(Max(ResourceRefillSeconds, 1.0))
            for (A : Players):
                GrantAll(ResourceGranters, A)

    OnJoin(Agent : agent) : void =
        if (not Players.Find[Agent]):
            set Players = Players + array{Agent}
            Hud.SetText(ToMessage("FFA: {Players.Length} Spieler in der Arena"))
            Hud.Show()
        SendIn(Agent)

    OnLeave(Agent : agent) : void =
        set Players = RemoveAgent(Players, Agent)
        if (Sub := Subs[Agent]):
            Sub.Cancel()
        ItemRemover.Remove(Agent)
        LobbyTeleporter.Teleport(Agent)

    OnPlayerRemoved(Player : player) : void =
        set Players = RemoveAgent(Players, Player)

    SendIn(Agent : agent) : void =
        ItemRemover.Remove(Agent)
        if (ArenaSpawns.Length > 0, Spawn := ArenaSpawns[GetRandomInt(0, ArenaSpawns.Length - 1)]):
            Spawn.Teleport(Agent)
        ApplyClasses(ClassSelectors, Agent)
        GrantAll(WeaponGranters, Agent)
        GrantAll(ResourceGranters, Agent)
        if (Old := Subs[Agent]):
            Old.Cancel()
        if (FC := Agent.GetFortCharacter[]):
            NewSub := FC.EliminatedEvent().Subscribe(OnEliminated)
            if (set Subs[Agent] = NewSub) {}

    OnEliminated(Result : elimination_result) : void =
        if (Killer := Result.EliminatingCharacter?, KA := Killer.GetAgent[]):
            if (Victim := Result.EliminatedCharacter.GetAgent[], KA <> Victim):
                for (S : ElimScore):
                    S.Activate(KA)

    # Nach dem Tod respawnt der Spieler in der Lobby -> zurueck in die FFA
    OnLobbySpawn(Agent : agent) : void =
        if (Players.Find[Agent]):
            spawn{ DelayedSendIn(Agent) }

    DelayedSendIn(Agent : agent)<suspends> : void =
        Sleep(0.5)
        if (Players.Find[Agent]):
            SendIn(Agent)
