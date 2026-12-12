# Rundenbasierter Modus. Wird ZWEIMAL in die Map gesetzt:
#   1) als ZONE WARS  (Sturm an, nur NH AR, viele Spieler)
#   2) als 1v1        (MaxPlayers = 2, viele Waffen, unendlich Ressourcen, Gewinner bleibt)
# Die genaue Einstellung steht in der README.
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/SpatialMath }

arena_round_device := class(creative_device):

    @editable ModeName : string = "Zone Wars"

    # Knopf in der Lobby zum Beitreten / Verlassen
    @editable JoinButton : button_device = button_device{}
    @editable LeaveButton : button_device = button_device{}

    # Teleporter in der Arena (Spawnpunkte) und zurueck in die Lobby
    @editable ArenaSpawns : []teleporter_device = array{}
    @editable LobbyTeleporter : teleporter_device = teleporter_device{}

    # Entfernt alle Items vor jeder Runde
    @editable ItemRemover : item_remover_device = item_remover_device{}

    # Zone Wars: nur 1 Granter mit NH AR (Episch)
    # 1v1: viele Granter mit vielen Waffen
    @editable WeaponGranters : []item_granter_device = array{}

    # Ressourcen (Holz/Stein/Metall). Leer lassen = keine Nachfuellung.
    @editable ResourceGranters : []item_granter_device = array{}
    @editable ResourceRefillSeconds : float = 5.0

    # Optional: Klassen-Designer (z.B. unendlich Baumaterial)
    @editable ClassSelectors : []class_and_team_selector_device = array{}

    # Zone Wars: Advanced Storm Controller eintragen. 1v1: leer lassen.
    @editable Storms : []advanced_storm_controller_device = array{}

    # Optional: Punkte fuer den Gewinner
    @editable WinScore : []score_manager_device = array{}

    @editable Hud : hud_message_device = hud_message_device{}

    @editable MinPlayers : int = 2
    @editable MaxPlayers : int = 16
    @editable WinnerStays : logic = false
    @editable AutoRequeue : logic = true
    @editable CountdownSeconds : int = 5
    @editable MaxRoundSeconds : float = 300.0

    var Queue : []agent = array{}
    var Alive : []agent = array{}
    var InRound : []agent = array{}
    var EliminationSubs : []cancelable = array{}
    RoundOver : event() = event(){}

    OnBegin<override>()<suspends> : void =
        JoinButton.InteractedWithEvent.Subscribe(OnJoin)
        LeaveButton.InteractedWithEvent.Subscribe(OnLeave)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        spawn{ ResourceRefillLoop() }
        loop:
            WaitForEnoughPlayers()
            RunRound()
            Sleep(3.0)

    Announce(Text : string) : void =
        Hud.SetText(ToMessage(Text))
        Hud.Show()

    OnJoin(Agent : agent) : void =
        if (Queue.Find[Agent]):
            return
        if (InRound.Find[Agent]):
            return
        set Queue = Queue + array{Agent}
        Announce("{ModeName}: {Queue.Length} Spieler in der Warteschlange")

    OnLeave(Agent : agent) : void =
        RemoveEverywhere(Agent)
        ItemRemover.Remove(Agent)
        LobbyTeleporter.Teleport(Agent)

    OnPlayerRemoved(Player : player) : void =
        RemoveEverywhere(Player)

    RemoveEverywhere(Agent : agent) : void =
        set Queue = RemoveAgent(Queue, Agent)
        set InRound = RemoveAgent(InRound, Agent)
        set Alive = RemoveAgent(Alive, Agent)
        CheckRoundEnd()

    WaitForEnoughPlayers()<suspends> : void =
        loop:
            if (Queue.Length >= MinPlayers):
                var Remaining : int = CountdownSeconds
                loop:
                    if (Remaining <= 0):
                        break
                    Announce("{ModeName} startet in {Remaining}...")
                    Sleep(1.0)
                    set Remaining -= 1
                if (Queue.Length >= MinPlayers):
                    break
            Sleep(1.0)

    RunRound()<suspends> : void =
        Players := for (Index -> A : Queue, Index < MaxPlayers):
            A
        set Queue = for (Index -> A : Queue, Index >= MaxPlayers):
            A
        set Alive = Players
        set InRound = Players

        Spawns := Shuffle(ArenaSpawns)
        for (Index -> A : Players):
            PrepareAgent(A, Spawns, Index)

        for (S : Storms):
            S.GenerateStorm()

        Announce("{ModeName}: LOS!")

        race:
            RoundOver.Await()
            Sleep(MaxRoundSeconds)

        for (Sub : EliminationSubs):
            Sub.Cancel()
        set EliminationSubs = array{}

        for (S : Storms):
            S.DestroyStorm()

        Winners := Alive
        Losers := for (A : InRound, not Winners.Find[A]):
            A

        if (Winners.Length = 1):
            Announce("{ModeName}: Runde vorbei - wir haben einen Gewinner!")
            for (W : Winners, S : WinScore):
                S.Activate(W)
        else:
            Announce("{ModeName}: Unentschieden!")

        for (W : Winners):
            ItemRemover.Remove(W)
            LobbyTeleporter.Teleport(W)

        if (AutoRequeue?):
            if (WinnerStays?):
                set Queue = Winners + Queue + Losers
            else:
                set Queue = Queue + InRound

        set Alive = array{}
        set InRound = array{}

    PrepareAgent(Agent : agent, Spawns : []teleporter_device, Index : int) : void =
        ItemRemover.Remove(Agent)
        if (Count := Spawns.Length, Count > 0, I := Mod[Index, Count], Spawn := Spawns[I]):
            Spawn.Teleport(Agent)
        ApplyClasses(ClassSelectors, Agent)
        GrantAll(WeaponGranters, Agent)
        GrantAll(ResourceGranters, Agent)
        if (FC := Agent.GetFortCharacter[]):
            Sub := FC.EliminatedEvent().Subscribe(OnEliminated)
            set EliminationSubs = EliminationSubs + array{Sub}

    OnEliminated(Result : elimination_result) : void =
        if (A := Result.EliminatedCharacter.GetAgent[]):
            set Alive = RemoveAgent(Alive, A)
            CheckRoundEnd()

    CheckRoundEnd() : void =
        if (InRound.Length > 0, Alive.Length <= 1):
            RoundOver.Signal()

    ResourceRefillLoop()<suspends> : void =
        loop:
            Sleep(Max(ResourceRefillSeconds, 1.0))
            for (A : Alive):
                GrantAll(ResourceGranters, A)
