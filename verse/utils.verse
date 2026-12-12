# Hilfsfunktionen, die von allen Geraeten genutzt werden.
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

# Macht aus einem normalen Text eine "message" (fuer HUD/UI).
ToMessage<localizes>(Text : string) : message = "{Text}"

# Gibt eine neue Liste ohne den Agent zurueck.
RemoveAgent(List : []agent, Agent : agent) : []agent =
    for (A : List, A <> Agent):
        A

# Gibt dem Spieler die Items von allen Item-Granter-Geraeten.
GrantAll(Granters : []item_granter_device, Agent : agent) : void =
    for (G : Granters):
        G.GrantItem(Agent)

# Wechselt die Klasse (z.B. Klasse mit unendlich Ressourcen).
ApplyClasses(Selectors : []class_and_team_selector_device, Agent : agent) : void =
    for (S : Selectors):
        S.ChangeClass(Agent)
