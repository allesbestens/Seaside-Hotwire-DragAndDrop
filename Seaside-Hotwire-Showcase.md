# Seaside-Hotwire-Showcase (Goodie)

> **Goodie, only for looking around.** This package is **not needed** for the drag and drop of
> this repository. It is a separate Hotwire and WebSocket showcase, included as a bonus. Its user
> interface, comments and the rest of this page are in German.

Zeigt Hotwire (Turbo, Stimulus) und WebSockets unter Seaside 3.6.0 auf Pharo 13, ohne jQuery:
<http://localhost:8088/showcase>

## Laden

```smalltalk
Metacello new
    baseline: 'SeasideHotwireDragAndDrop';
    repository: 'github://allesbestens/Seaside-Hotwire-DragAndDrop:main/src';
    load: 'Goodie'.
HWShowcase start.
```

## Starten und Stoppen (Playground)

```smalltalk
HWShowcase start.   "Port 8088, nur lokal erreichbar"
HWShowcase stop.
HWHub reset.        "Abstimmung, Chat und Messwerte löschen"
```

## Was zeigt welche Klasse?

| Klasse | Technik |
|---|---|
| `HWShowcase` | Seitenaufbau, Serverstart, Turbo-Einstellungen |
| `HWLiveCard` | Server-Push im Sekundentakt |
| `HWPollCard` | Broadcast mit Morphing (Abstimmung) |
| `HWChatCard` | Broadcast mit Anhängen (Chat) |
| `HWTaskCard`, `HWTask` | Turbo Streams: append, replace, remove, update |
| `HWFrameCard` | Turbo Frame |
| `HWMorphCard` | Seiten-Morphing, `turboPermanent` |
| `HWStimulusCard` | Stimulus, Verhalten im Browser |
| `HWLazyCard` | Lazy geladener Frame |
| `HWHub` | gemeinsamer Zustand und Ticker |
| `HWShowcaseFiles` | CSS und JavaScript |
| `HWShowcaseTest` | 4 SUnit-Tests |

## Umgangene Fallen in Seaside 3.6.0

| Klasse | Problem | Lösung |
|---|---|---|
| `HWTurboStreamSource` | Adresse `ws://localhost:8080` fest im Code | Host aus der Anfrage |
| `HWPusher` | Fehler beim Senden während eines Verbindungsaufbaus; tote Sockets bleiben | eigenes `push:` |
| `HWSession` | nur 20 Zwischenstände je Sitzung | 300 |
| `HWRenderPhaseContinuation` | Frame-Anfrage mit ungültiger Sitzung endet mit HTTP 500, Platzhalter blinkt endlos | Seite lädt neu |
| `HWTurboFrame` | `data-turbo-action="replace"` stört das erste Morphing nach einem Frame-Ladevorgang | Attribut weggelassen |

Nicht für den Produktivbetrieb gedacht: keine Anmeldung, kein Lasttest, Daten nur im Speicher.
