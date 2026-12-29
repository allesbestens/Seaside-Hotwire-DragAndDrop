"
Ich verbinde das gemeinsame Modell (HWDStore) mit allen offenen Fenstern.

- Jede Änderung läuft durch mich. Ein Mutex sorgt dafür, dass Ändern und Verschicken zusammen
  passieren; kein Fenster bekommt so einen älteren Stand nach einem neueren.
- Nach jeder Änderung schicke ich über meinen HWDPusher die Bereiche hwd-playlists, hwd-board
  und hwd-log neu an alle Fenster.
- Ich rendere diese Bereiche auch beim ersten Seitenaufbau, damit es nur eine Stelle gibt.
  Sie enthalten nur data-Attribute und keine Callbacks und sind deshalb per Push verschickbar.

Zugriff über HWDHub default. HWDHub reset verwirft alle Daten; offene Browser danach neu laden.

Die render...-Methoden sperren nicht selbst. Aufrufer verwenden critical:.
Der Mutex ist nicht wiedereintrittsfähig.

VARIABLEN
  store   HWDStore
  pusher  HWDPusher
  mutex   Semaphore
"
Class {
	#name : 'HWDHub',
	#superclass : 'Object',
	#instVars : [
		'store',
		'pusher',
		'mutex'
	],
	#classInstVars : [
		'default'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'accessing' }
HWDHub class >> default [
	"Die gemeinsame Instanz aller Sitzungen."

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
HWDHub class >> reset [
	"Verwirft alle Daten."

	default := nil
]

{ #category : 'initialization' }
HWDHub >> initialize [

	super initialize.
	store := HWDStore new.
	pusher := HWDPusher new.
	mutex := Semaphore forMutualExclusion
]

{ #category : 'accessing' }
HWDHub >> store [

	^ store
]

{ #category : 'accessing' }
HWDHub >> pusher [

	^ pusher
]

{ #category : 'accessing' }
HWDHub >> critical: aBlock [
	"Wertet aBlock aus, während niemand das Modell ändert."

	^ mutex critical: aBlock
]

{ #category : 'actions' }
HWDHub >> drop: anItemKey on: aZoneKey before: aBeforeKey [
	"Siehe HWDStore>>drop:on:before:."

	^ self change: [ store drop: anItemKey on: aZoneKey before: aBeforeKey ]
]

{ #category : 'actions' }
HWDHub >> moveTask: aTaskKey to: aColumnKey [
	"Siehe HWDStore>>moveTask:to:."

	^ self change: [ store moveTask: aTaskKey to: aColumnKey ]
]

{ #category : 'actions' }
HWDHub >> addPlaylist: aString [
	"Siehe HWDStore>>addPlaylist:."

	^ self change: [ store addPlaylist: aString ]
]

{ #category : 'private' }
HWDHub >> change: aBlock [
	"Führt eine Änderung aus und verteilt danach den neuen Stand. Antwortet die Meldung."

	^ mutex critical: [
		  | message |
		  message := aBlock value.
		  message ifNotNil: [ self broadcast ].
		  message ]
]

{ #category : 'private' }
HWDHub >> broadcast [
	"Schickt alle veränderlichen Bereiche an alle Fenster."

	pusher turboStream: [ :ts |
		ts update: 'hwd-playlists' with: [ :html | self renderPlaylistsOn: html ].
		ts update: 'hwd-board' with: [ :html | self renderBoardOn: html ].
		ts update: 'hwd-log' with: [ :html | self renderLogOn: html ] ]
]

{ #category : 'rendering' }
HWDHub >> renderPlaylistsOn: html [
	"Alle Playlists. Jeder Kasten ist sortierbare Zone für Titel und zugleich selbst ein
	 Eintrag der Art playlist, den man an seiner Überschrift verschiebt."

	store playlists do: [ :playlist |
		(HWDDragAndDrop
			 sortItem: (HWDDragAndDrop sortableList: html div zone: playlist key)
			 key: playlist key
			 kind: 'playlist')
			class: 'hwd-zone playlist';
			id: 'hwd-' , playlist key;
			with: [
				(HWDDragAndDrop draggable: html div item: playlist key kind: 'playlist')
					class: 'zone-title hwd-item';
					title: 'Zum Umsortieren ziehen';
					with: [
						html span: '⠿ ' , playlist name.
						html span class: 'count'; with: playlist trackKeys size printString ].
				html unorderedList: [
					playlist trackKeys do: [ :trackKey |
						| entryKey |
						entryKey := playlist key , ':' , trackKey.
						(HWDDragAndDrop
							 sortItem: (HWDDragAndDrop draggable: html listItem item: entryKey)
							 key: entryKey)
							class: 'hwd-item';
							with: (store trackAt: trackKey) title ] ] ] ]
]

{ #category : 'rendering' }
HWDHub >> renderBoardOn: html [
	"Die Spalten der Tafel als Ablagezonen mit ziehbaren Aufgaben."

	store class columns do: [ :column |
		(HWDDragAndDrop dropZone: html div zone: column key)
			class: 'hwd-zone column';
			id: 'hwd-' , column key;
			with: [
				html div class: 'zone-title'; with: column value.
				html unorderedList: [
					(store tasksIn: column key) do: [ :task |
						(HWDDragAndDrop draggable: html listItem item: task key)
							class: 'hwd-item';
							with: task title ] ] ] ]
]

{ #category : 'rendering' }
HWDHub >> renderLogOn: html [
	"Die letzten Änderungen."

	store log ifEmpty: [
		html listItem class: 'muted'; with: 'Noch nichts passiert.'.
		^ self ].
	store log do: [ :each | html listItem: each ]
]

{ #category : 'actions' }
HWDHub >> movePlaylist: aKey before: aBeforeKey [
	"Siehe HWDStore>>movePlaylist:before:."

	^ self change: [ store movePlaylist: aKey before: aBeforeKey ]
]
