# Seaside-Hotwire-DragAndDrop

Drag and drop for Seaside using Turbo, Stimulus and WebSocket, without jQuery. The demo was
inspired by [turbo-drag-and-drop](https://github.com/aviflombaum/turbo-drag-and-drop) (Rails).
Developed and tested with Seaside 3.6.0 on Pharo 13.

![Two browser windows side by side: titles are dragged into playlists, sorted, moved and the playlists reordered; the second window follows immediately](docs/demo.gif)

*The demo (German user interface) in two windows: dragging happens on the left, the right one follows via WebSocket.*

The library (`Core`) and its tests are documented in English. The demo (`Showcase`) has a
German user interface and German comments.

## Installation

In a Pharo 13 image:

```smalltalk
Metacello new
    baseline: 'SeasideHotwireDragAndDrop';
    repository: 'github://allesbestens/Seaside-Hotwire-DragAndDrop:main/src';
    load.
```

This loads Seaside 3.6.0 (Core, Zinc, Hotwired, WebSocket) as well. Use `load: 'Core'` for the
library only; the other groups are `Tests`, `Showcase` and `Goodie` (see below).

## Demo

Demo: <http://localhost:8089/dnd> (reachable from the local machine only)

```smalltalk
HWDShowcase start.   "port 8089"
HWDShowcase stop.
HWDHub reset.        "reset the demo data, then reload the browser"
```

## How it works

```
drag/drop ──> Stimulus fills a hidden form ──POST──> Seaside (session, callbacks)
                                                       │
   dropping window <── Turbo Stream (confirmation) ────┤
   all windows     <── WebSocket, Turbo Stream (new state) ──┘
```

The WebSocket is only used from the server to the browser.

## Using it in your own application

```smalltalk
"once, when registering"
HWDDragAndDrop configure: (WAAdmin register: MyRoot asApplicationAt: 'my').

"root component"
updateRoot: aRoot
    super updateRoot: aRoot.
    HWDDragAndDrop updateRoot: aRoot.

"component"
initialize
    super initialize.
    dnd := HWDDragAndDrop group: 'files' onDrop: [ :item :zone :ts |
        model move: item to: zone.              "always validate item and zone!"
        ts update: 'message' with: 'Moved.' ].

renderContentOn: html
    dnd renderOn: html with: [
        (HWDDragAndDrop draggable: html div item: 'f1') with: 'Report.pdf'.
        (HWDDragAndDrop dropZone: html div zone: 'archive') class: 'hwd-zone'; with: 'Archive' ].
    html div id: 'message'; with: ''
```

For live updates in all windows:

```smalltalk
"shared model: pusher := HWDPusher new"
html render: (HWDTurboStreamSource new pusher: model pusher).   "once per page"
model pusher turboStream: [ :ts | ts update: 'list' with: [ :html | ... ] ].
```

## Sorting

```smalltalk
(HWDDragAndDrop sortableList: html div zone: 'p1') with: [
    (HWDDragAndDrop sortItem: (HWDDragAndDrop draggable: html listItem item: 't1') key: 't1')
        with: 'Title' ].
```

The `onDrop` block receives as fourth argument the key of the entry the element was dropped
before, or `nil` for the end. For boxes laid out side by side there is
`sortableGrid:zone:accepts:`. With `draggable:item:kind:` you can tell different kinds apart,
for example titles and whole playlists. The reordering happens in the model on the server.

## Classes

Every class has a detailed class comment in the image.

Package names start with `Seaside-Hotwire-DragAndDrop-`.

| Package | Class | Purpose |
|---|---|---|
| Core | `HWDDragAndDrop` | entry point: markup, hidden form, setup |
| Core | `HWDFileLibrary` | Stimulus controllers `hwd` and `hwd-live`, CSS |
| Core | `HWDPusher` | Turbo Streams to all windows, removes dead sockets |
| Core | `HWDTurboStreamSource` | WebSocket connection and connection indicator |
| Core | `HWDSession` | more continuations per session |
| Core | `WAZincWebSocket>>isHandshakePending` | extension method for `HWDPusher` |
| Tests | `HWDDragAndDropTest`, `HWDPusherTest` | tests of the library |
| Showcase | `HWDShowcase` | root component, server start |
| Showcase | `HWDCard`, `HWDMusicCard`, `HWDBoardCard`, `HWDLogCard` | the cards of the demo |
| Showcase | `HWDHub` | shared state, mutex, push |
| Showcase | `HWDStore`, `HWDTrack`, `HWDPlaylist`, `HWDTask` | model without Seaside |
| Showcase | `HWDShowcaseFiles` | CSS and JavaScript of the demo |
| Showcase-Tests | `HWDStoreTest` | tests of the demo model |

## Tested

- 19 SUnit tests
- installation from GitHub with the command above into a fresh Pharo 13 image, then tests and
  demo start
- Chrome, real mouse drags, two windows: add, move, remove, task board, a foreign group is
  ignored, a new playlist is a drop target immediately
- sorting with real mouse drags: title to the top, insert at a position, entry into another
  playlist, trash, playlists stacked (narrow) and side by side (wide)
- scripted: insertion marks, 40 drops in quick succession, HTML in a name, invalid session,
  stopping and restarting the demo server

After a change to `HWDFileLibrary`, hard-reload the page (Ctrl+Shift+R): Seaside allows the
browser to keep the files for 30 minutes.

## Not tested / not included

- touch devices, browsers other than Chrome, HTTPS and proxy
- keyboard operation (HTML5 drag and drop offers none)
- authentication, database, load test: the data lives in memory only
- `HWDPusher` sends inside a mutex: a very slow client delays all others

## Goodie: Seaside-Hotwire-Showcase

The package `Seaside-Hotwire-Showcase` (classes `HW*`) is included **as a goodie, only for
looking around**. It is **not needed for drag and drop**: nothing in this library depends on it,
and it is not loaded by default. It shows more of Hotwire and WebSockets under Seaside (live
data, poll, chat, Turbo frames and morphing) and is written in German.

Load it with `load: 'Goodie'`, then `HWShowcase start`. Details:
[Seaside-Hotwire-Showcase.md](Seaside-Hotwire-Showcase.md).

## License

MIT, see [LICENSE](LICENSE). Copyright (c) 2026 Olaf Buwen.
