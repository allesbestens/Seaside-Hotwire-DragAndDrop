"
Ich bin das Modell der Demo: Titel, Playlists, Aufgaben und ein Protokoll. Alles liegt nur im
Speicher. Ich kenne weder Seaside noch Browser und bin deshalb einfach zu testen.

Alle Schlüssel, die ich bekomme, stammen aus dem Browser. Unbekannte oder unpassende Schlüssel
ändern nichts; die Methode antwortet dann nil. Sonst antwortet sie eine Meldung als String.

SCHLÜSSEL FÜR ELEMENTE UND ZONEN
  t1      Titel aus der Sammlung
  p1:t1   Eintrag t1 in der Playlist p1
  p1      Playlist als Zone
  trash   Zone zum Entfernen eines Eintrags
  a1      Aufgabe
  open, doing, done   Spalten

SORTIEREN
before ist der Schlüssel des Eintrags (p1:t2) bzw. der Playlist (p2), vor die abgelegt wurde.
nil oder ein unbekannter Schlüssel heißt: ans Ende. Weil die Stelle relativ angegeben ist, bleibt
sie auch richtig, wenn inzwischen jemand anderes etwas geändert hat.

Ich bin nicht gegen gleichzeitigen Zugriff geschützt; das übernimmt HWDHub.
"
Class {
	#name : 'HWDStore',
	#superclass : 'Object',
	#instVars : [
		'tracks',
		'playlists',
		'tasks',
		'log',
		'nextPlaylist'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'accessing' }
HWDStore class >> columns [
	"Spalten der Tafel: Schlüssel und Überschrift."

	^ {
		  ('open' -> 'Offen').
		  ('doing' -> 'In Arbeit').
		  ('done' -> 'Fertig') }
]

{ #category : 'initialization' }
HWDStore >> initialize [

	super initialize.
	tracks := OrderedCollection new.
	#( #( 'Blue in Green' 'Miles Davis' ) #( 'So What' 'Miles Davis' )
	   #( 'Take Five' 'Dave Brubeck' ) #( 'Clair de Lune' 'Debussy' )
	   #( 'Gymnopédie No. 1' 'Erik Satie' ) #( 'Heroes' 'David Bowie' ) ) doWithIndex: [ :each :index |
		tracks add: (HWDTrack key: 't' , index printString title: each first artist: each second) ].
	playlists := OrderedCollection new.
	nextPlaylist := 0.
	self addPlaylist: 'Morgenkaffee'.
	self addPlaylist: 'Zum Programmieren'.
	tasks := OrderedCollection new.
	#( #( 'Zonen hervorheben' 'done' ) #( 'Ablage an den Server senden' 'doing' )
	   #( 'Alle Fenster aktualisieren' 'doing' ) #( 'Touch-Geräte prüfen' 'open' )
	   #( 'Sortieren innerhalb einer Liste' 'done' ) ) doWithIndex: [ :each :index |
		tasks add: (HWDTask key: 'a' , index printString title: each first column: each second) ].
	log := OrderedCollection new
]

{ #category : 'accessing' }
HWDStore >> tracks [

	^ tracks
]

{ #category : 'accessing' }
HWDStore >> playlists [

	^ playlists
]

{ #category : 'accessing' }
HWDStore >> tasks [

	^ tasks
]

{ #category : 'accessing' }
HWDStore >> log [
	"Meldungen, die neueste zuerst, höchstens zwölf."

	^ log
]

{ #category : 'accessing' }
HWDStore >> tasksIn: aColumnKey [

	^ tasks select: [ :each | each column = aColumnKey ]
]

{ #category : 'accessing' }
HWDStore >> trackAt: aKey [
	"Titel zum Schlüssel oder nil."

	^ tracks detect: [ :each | each key = aKey ] ifNone: [ nil ]
]

{ #category : 'accessing' }
HWDStore >> playlistAt: aKey [
	"Playlist zum Schlüssel oder nil."

	^ playlists detect: [ :each | each key = aKey ] ifNone: [ nil ]
]

{ #category : 'actions' }
HWDStore >> drop: anItemKey on: aZoneKey [
	"Wie drop:on:before: mit «ans Ende»."

	^ self drop: anItemKey on: aZoneKey before: nil
]

{ #category : 'actions' }
HWDStore >> moveTask: aTaskKey to: aColumnKey [
	"Verschiebt eine Aufgabe in eine andere Spalte."

	| task column |
	task := tasks detect: [ :each | each key = aTaskKey ] ifNone: [ ^ nil ].
	column := self class columns detect: [ :each | each key = aColumnKey ] ifNone: [ ^ nil ].
	task column = aColumnKey ifTrue: [ ^ nil ].
	task column: aColumnKey.
	^ self record: '«' , task title , '» liegt jetzt in «' , column value , '».'
]

{ #category : 'actions' }
HWDStore >> addPlaylist: aString [
	"Legt eine Playlist an. Leere Namen und mehr als zwölf Playlists werden abgelehnt."

	| name |
	name := (aString ifNil: [ '' ]) trimBoth.
	(name isEmpty or: [ playlists size >= 12 ]) ifTrue: [ ^ nil ].
	name := name truncateTo: 40.
	nextPlaylist := nextPlaylist + 1.
	playlists add: (HWDPlaylist
			 key: 'p' , nextPlaylist printString
			 name: name
			 trackKeys: OrderedCollection new).
	^ 'Playlist «' , name , '» angelegt.'
]

{ #category : 'private' }
HWDStore >> remove: aTrack from: aPlaylistOrNil [

	aPlaylistOrNil ifNil: [ ^ 'Titel der Sammlung werden nicht gelöscht.' ].
	aPlaylistOrNil trackKeys remove: aTrack key.
	^ self record: '«' , aTrack title , '» aus «' , aPlaylistOrNil name , '» entfernt.'
]

{ #category : 'private' }
HWDStore >> record: aString [
	"Merkt die Meldung im Protokoll und antwortet sie."

	log addFirst: aString.
	[ log size > 12 ] whileTrue: [ log removeLast ].
	^ aString
]

{ #category : 'actions' }
HWDStore >> drop: anItemKey on: aZoneKey before: aBeforeKey [
	"Ein Titel oder Playlist-Eintrag wurde abgelegt. Titel aus der Sammlung werden
	 eingefügt, Einträge umsortiert, verschoben oder über die Zone trash entfernt."

	| parts track source target |
	parts := (anItemKey ifNil: [ '' ]) substrings: ':'.
	(parts size between: 1 and: 2) ifFalse: [ ^ nil ].
	track := self trackAt: parts last.
	track ifNil: [ ^ nil ].
	source := nil.
	parts size = 2 ifTrue: [
		source := self playlistAt: parts first.
		(source notNil and: [ source includes: track key ]) ifFalse: [ ^ nil ] ].
	aZoneKey = 'trash' ifTrue: [ ^ self remove: track from: source ].
	target := self playlistAt: aZoneKey.
	target ifNil: [ ^ nil ].
	target == source ifTrue: [ ^ self sort: track in: target before: (self trackKeyIn: aBeforeKey) ].
	^ self add: track to: target movingFrom: source before: (self trackKeyIn: aBeforeKey)
]

{ #category : 'actions' }
HWDStore >> movePlaylist: aKey before: aBeforeKey [
	"Ändert die Reihenfolge der Playlists. Antwortet nil, wenn sich nichts ändert."

	| playlist old |
	playlist := self playlistAt: aKey.
	playlist ifNil: [ ^ nil ].
	aBeforeKey = aKey ifTrue: [ ^ nil ].
	old := playlists asArray.
	playlists remove: playlist.
	self insert: playlist into: playlists before: (self playlistAt: aBeforeKey).
	playlists asArray = old ifTrue: [ ^ nil ].
	^ self record: 'Playlist «' , playlist name , '» verschoben.'
]

{ #category : 'private' }
HWDStore >> add: aTrack to: aPlaylist movingFrom: aSourceOrNil before: aTrackKey [

	(aPlaylist includes: aTrack key) ifTrue: [
		^ '«' , aTrack title , '» ist bereits in «' , aPlaylist name , '».' ].
	self insert: aTrack key into: aPlaylist trackKeys before: aTrackKey.
	aSourceOrNil ifNotNil: [
		aSourceOrNil trackKeys remove: aTrack key.
		^ self record: '«' , aTrack title , '» von «' , aSourceOrNil name , '» nach «' , aPlaylist name , '» verschoben.' ].
	^ self record: '«' , aTrack title , '» zu «' , aPlaylist name , '» hinzugefügt.'
]

{ #category : 'private' }
HWDStore >> sort: aTrack in: aPlaylist before: aTrackKey [
	"Ordnet einen Titel innerhalb seiner Playlist neu ein."

	| old |
	aTrackKey = aTrack key ifTrue: [ ^ nil ].
	old := aPlaylist trackKeys asArray.
	aPlaylist trackKeys remove: aTrack key.
	self insert: aTrack key into: aPlaylist trackKeys before: aTrackKey.
	aPlaylist trackKeys asArray = old ifTrue: [ ^ nil ].
	^ self record: '«' , aTrack title , '» in «' , aPlaylist name , '» umsortiert.'
]

{ #category : 'private' }
HWDStore >> insert: anObject into: aCollection before: aSuccessorOrNil [
	"Fügt anObject vor aSuccessorOrNil ein, sonst am Ende."

	(aSuccessorOrNil notNil and: [ aCollection includes: aSuccessorOrNil ])
		ifTrue: [ aCollection add: anObject before: aSuccessorOrNil ]
		ifFalse: [ aCollection addLast: anObject ]
]

{ #category : 'private' }
HWDStore >> trackKeyIn: anEntryKey [
	"Aus dem Eintragsschlüssel p1:t2 der Titelschlüssel t2, sonst nil."

	| parts |
	parts := (anEntryKey ifNil: [ ^ nil ]) substrings: ':'.
	^ parts size = 2 ifTrue: [ parts last ] ifFalse: [ nil ]
]
