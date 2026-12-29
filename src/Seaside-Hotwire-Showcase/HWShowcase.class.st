"
Showcase für Hotwire (Turbo + Stimulus) und WebSockets unter Seaside 3.6.0, ganz ohne jQuery.

GOODIE: Ich liege Seaside-Hotwire-DragAndDrop nur zur Ansicht bei. Das Drag and Drop braucht
mich nicht.

Starten:   HWShowcase start.        -> http://localhost:8088/showcase
Stoppen:   HWShowcase stop.

Ich bin die Wurzelkomponente. Ich setze die Seite aus Karten zusammen; jede Karte ist eine
eigene Komponente und zeigt genau eine Technik:

  HWLiveCard       WebSocket: der Server schickt von sich aus Daten (Uhr, Speicher, Verbindungen)
  HWPollCard       WebSocket + Morphing: Abstimmung, die in allen Browsern gleichzeitig läuft
  HWChatCard       WebSocket: Chat (Anhängen an eine Liste)
  HWTaskCard       Turbo Streams: gezielt Zeilen anhängen, ersetzen, entfernen
  HWFrameCard      Turbo Frame: nur ein Seitenausschnitt wird neu geladen
  HWMorphCard      Turbo Morphing: ganze Seite rendern, nur Unterschiede übernehmen
  HWLazyCard       Lazy Turbo Frame: Inhalt wird erst nachgeladen, wenn er sichtbar wird
  HWStimulusCard   Stimulus: Verhalten rein im Browser, ohne Server

Wichtiger Entwurfsentscheid: Die Komponenten definieren bewusst KEIN #states.
Seaside würde sonst beim Zurückspringen auf einen älteren Zwischenstand (Backtracking)
den Zustand zurücksetzen. Bei Frames und Streams wird aber nur ein Teil der Seite neu
gerendert, die übrigen Links stammen noch aus einem älteren Zwischenstand - ein Klick
dort würde dann z.B. den Zähler zurückdrehen.
"
Class {
	#name : 'HWShowcase',
	#superclass : 'WAComponent',
	#instVars : [ 'cards' ],
	#classInstVars : [ 'adaptor' ],
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'server' }
HWShowcase class >> start [
	"Startet den Showcase auf Port 8088.
	 HWShowcase start"

	^ self startOn: 8088
]

{ #category : 'server' }
HWShowcase class >> startOn: aPort [
	"Registriert die Anwendung, startet den Ticker und einen eigenen Webserver.
	 Kann beliebig oft aufgerufen werden: ein laufender Showcase wird vorher beendet."

	| application |
	self stop.
	application := WAAdmin register: self asApplicationAt: 'showcase'.

	"Diese beiden Continuation-Klassen schalten Turbo Frames und Turbo Streams ein.
	 Ohne sie antwortet Seaside immer mit der kompletten Seite."
	application
		preferenceAt: #actionPhaseContinuationClass put: WATurboCallbackProcessingActionContinuation;
		preferenceAt: #renderPhaseContinuationClass put: HWRenderPhaseContinuation;
		preferenceAt: #sessionClass put: HWSession.

	HWHub default startTicker.

	adaptor := ZnZincServerAdaptor port: aPort.
	"Nur auf dem lokalen Rechner erreichbar. Für Tests vom Handy im LAN diese Zeile
	 entfernen - dann ist der Server für jeden im Netz offen."
	adaptor server bindingAddress: #[127 0 0 1].
	adaptor start.
	^ 'http://localhost:' , aPort printString , '/showcase'
]

{ #category : 'server' }
HWShowcase class >> stop [
	"Hält Webserver und Ticker an. Fremde Server im Image bleiben unberührt."

	adaptor ifNotNil: [
		adaptor stop.
		WAServerManager default unregister: adaptor.
		adaptor := nil ].
	HWHub default stopTicker
]

{ #category : 'initialization' }
HWShowcase >> initialize [

	super initialize.
	"Die Reihenfolge hier ist die Reihenfolge auf der Seite. Die Lazy-Karte steht bewusst
	 weit unten, damit man das Nachladen beim Scrollen beobachten kann."
	cards := OrderedCollection
		with: HWLiveCard new
		with: HWPollCard new
		with: HWChatCard new
		with: HWTaskCard new
		with: HWFrameCard new
		with: HWMorphCard new.
	cards
		add: HWStimulusCard new;
		add: HWLazyCard new
]

{ #category : 'accessing' }
HWShowcase >> children [
	"Seaside muss alle Unterkomponenten kennen, sonst funktionieren ihre Callbacks nicht."

	^ cards
]

{ #category : 'rendering' }
HWShowcase >> renderContentOn: html [

	"Die unsichtbare WebSocket-Quelle. Turbo öffnet darüber die Verbindung und wendet
	 jedes empfangene <turbo-stream>-Element automatisch auf die Seite an."
	html render: (HWTurboStreamSource new pusher: HWHub default pusher).

	self renderHeaderOn: html.
	(html tag: 'main')
		class: 'grid';
		with: [ cards do: [ :each | html render: each ] ].
	(html tag: 'footer') with: 'Seaside 3.6.0 - Hotwire Turbo - Stimulus - WebSocket - ohne jQuery.
		Tipp: Seite in zwei Fenstern nebeneinander öffnen.'
]

{ #category : 'rendering' }
HWShowcase >> renderHeaderOn: html [

	(html tag: 'header')
		class: 'hero';
		with: [
			html div: [
				html heading level: 1; with: 'Seaside Live'.
				html paragraph: 'Reaktive Oberflächen, vollständig in Pharo geschrieben.'.
				"Ändert sich nur, wenn wirklich die ganze Seite neu gerendert wird.
				 Bei Frames, Streams und Push bleibt die Zeit stehen."
				html div
					class: 'rendered';
					with: 'Ganze Seite zuletzt gerendert: ' , HWHub clockString ].
			html div
				class: 'hero-tools';
				with: [
					"Stimulus-Controller 'connection' zeigt den Zustand des WebSockets an."
					html span
						id: 'hw-connection';
						class: 'pill';
						turboPermanent;
						stimulusController: 'connection';
						with: 'verbinde ...'.
					html button
						class: 'btn ghost';
						attributeAt: 'type' put: 'button';
						stimulusController: 'theme';
						stimulusAction: 'theme#toggle';
						with: 'Hell / Dunkel' ] ]
]

{ #category : 'updating' }
HWShowcase >> updateRoot: aRoot [
	"Alles, was in den <head> gehört."

	super updateRoot: aRoot.
	aRoot title: 'Seaside Live - Hotwire & WebSocket'.
	aRoot meta
		name: 'viewport';
		content: 'width=device-width, initial-scale=1'.

	"Bei einem Seiten-Refresh nur die Unterschiede einarbeiten und nicht nach oben springen."
	aRoot meta turboRefreshMethod: 'morph'.
	aRoot meta turboRefreshScroll: 'preserve'.

	aRoot stylesheet url: HWShowcaseFiles / #showcaseCss.
	"Unser Skript ist ein ES-Modul, weil es Stimulus per import lädt.
	 Turbo selbst wird von WATurboRenderPhaseContinuation eingebunden."
	aRoot javascript
		type: 'module';
		url: HWShowcaseFiles / #showcaseJs
]
