"
Demo für Drag and Drop mit Hotwire unter Seaside.

Starten:   HWDShowcase start.      -> http://localhost:8089/dnd
Stoppen:   HWDShowcase stop.
Daten zurücksetzen:   HWDHub reset.

Ich bin die Wurzelkomponente und setze die Seite aus Karten zusammen:

  HWDMusicCard   Titel und Playlists (Nachbildung von turbo-drag-and-drop)
  HWDBoardCard   Aufgabentafel mit eigener Gruppe
  HWDLogCard     Protokoll aller Änderungen

Zum Ausprobieren die Seite in zwei Fenstern nebeneinander öffnen.

Ich definiere keine #states: beim Zurückspringen soll Seaside den Zustand nicht
zurückdrehen.

VARIABLEN
  cards    die Karten in Anzeigereihenfolge
  adaptor  (Klassenseite) der eigene Webserver
"
Class {
	#name : 'HWDShowcase',
	#superclass : 'WAComponent',
	#instVars : [
		'cards'
	],
	#classInstVars : [
		'adaptor'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'server' }
HWDShowcase class >> start [
	"Startet die Demo auf Port 8089.
	 HWDShowcase start"

	^ self startOn: 8089
]

{ #category : 'server' }
HWDShowcase class >> startOn: aPort [
	"Registriert die Anwendung unter dnd und startet einen eigenen Webserver, der nur auf
	 dem lokalen Rechner erreichbar ist. Kann wiederholt aufgerufen werden."

	| application |
	self stop.
	application := WAAdmin register: self asApplicationAt: 'dnd'.
	HWDDragAndDrop configure: application.
	adaptor := ZnZincServerAdaptor port: aPort.
	adaptor server bindingAddress: #[127 0 0 1].
	adaptor start.
	^ 'http://localhost:' , aPort printString , '/dnd'
]

{ #category : 'server' }
HWDShowcase class >> stop [
	"Hält den eigenen Webserver an. Andere Server im Image bleiben unberührt."

	adaptor ifNotNil: [
		adaptor stop.
		WAServerManager default unregister: adaptor.
		adaptor := nil ]
]

{ #category : 'initialization' }
HWDShowcase >> initialize [

	super initialize.
	cards := {
		         HWDMusicCard new.
		         HWDBoardCard new.
		         HWDLogCard new }
]

{ #category : 'accessing' }
HWDShowcase >> children [
	"Seaside muss alle Unterkomponenten kennen."

	^ cards
]

{ #category : 'rendering' }
HWDShowcase >> renderContentOn: html [

	self renderHeaderOn: html.
	(html tag: 'main')
		class: 'grid';
		with: [ cards do: [ :each | html render: each ] ].
	(html tag: 'footer') with: 'Seaside - Hotwire Turbo - Stimulus - WebSocket - ohne jQuery. Tipp: Seite in zwei Fenstern nebeneinander öffnen.'
]

{ #category : 'rendering' }
HWDShowcase >> renderHeaderOn: html [

	(html tag: 'header')
		class: 'hero';
		with: [
			html div: [
				html heading level: 1; with: 'Seaside Drag & Drop'.
				html paragraph: 'Ziehen, ablegen, in allen Fenstern sichtbar.' ].
			html div
				class: 'hero-tools';
				with: [
					html render: (HWDTurboStreamSource new pusher: HWDHub default pusher).
					html button
						class: 'btn';
						attributeAt: 'type' put: 'button';
						stimulusController: 'theme';
						stimulusAction: 'theme#toggle';
						with: 'Hell / Dunkel' ] ]
]

{ #category : 'updating' }
HWDShowcase >> updateRoot: aRoot [

	super updateRoot: aRoot.
	aRoot title: 'Seaside Drag & Drop'.
	aRoot meta
		name: 'viewport';
		content: 'width=device-width, initial-scale=1'.
	HWDDragAndDrop updateRoot: aRoot.
	aRoot stylesheet url: HWDShowcaseFiles / #showcaseCss.
	aRoot javascript
		type: 'module';
		url: HWDShowcaseFiles / #showcaseJs
]
