"
Die Nachbildung von turbo-drag-and-drop (Rails) in Seaside, mit dem im Original fehlenden Teil:
Titel an eine bestimmte Stelle einer Playlist ziehen, sortieren, zwischen Playlists verschieben,
über den Papierkorb entfernen, neue Playlists anlegen und die Playlists selbst umordnen.

Die Ablage geht als Formular an den Server. Die Bestätigung steht in der Antwort und erscheint
nur im ablegenden Fenster; den neuen Stand verteilt HWDHub an alle.

VARIABLEN
  dnd   HWDDragAndDrop der Gruppe music
  name  Eingabe für eine neue Playlist
"
Class {
	#name : 'HWDMusicCard',
	#superclass : 'HWDCard',
	#instVars : [
		'dnd',
		'name'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'initialization' }
HWDMusicCard >> initialize [

	super initialize.
	dnd := HWDDragAndDrop
		       group: 'music'
		       onDrop: [ :item :zone :ts :before |
		       self report: (self drop: item on: zone before: before) on: ts ]
]

{ #category : 'accessing' }
HWDMusicCard >> title [

	^ 'Playlists'
]

{ #category : 'accessing' }
HWDMusicCard >> technique [

	^ 'Drag & Drop + WebSocket'
]

{ #category : 'accessing' }
HWDMusicCard >> explanation [

	^ 'Titel auf eine Playlist ziehen und darin sortieren. Einträge lassen sich verschieben oder in den Papierkorb ziehen, Playlists an ihrer Überschrift umordnen.'
]

{ #category : 'accessing' }
HWDMusicCard >> cssClass [

	^ 'wide'
]

{ #category : 'rendering' }
HWDMusicCard >> renderBodyOn: html [

	dnd renderOn: html with: [
		html div
			class: 'music';
			with: [
				html div: [
					html heading level: 3; with: 'Titel'.
					self renderTracksOn: html ].
				html div: [
					html heading level: 3; with: 'Playlists'.
					(HWDDragAndDrop sortableGrid: html div zone: 'playlists' accepts: 'playlist')
						id: 'hwd-playlists';
						class: 'playlists';
						with: [ HWDHub default critical: [ HWDHub default renderPlaylistsOn: html ] ].
					(HWDDragAndDrop dropZone: html div zone: 'trash')
						class: 'hwd-zone trash';
						id: 'hwd-trash';
						with: 'Papierkorb: Eintrag hierher ziehen' ] ] ].
	html div id: 'hwd-music-flash'; class: 'flash'; with: ''.
	self renderNewPlaylistOn: html
]

{ #category : 'rendering' }
HWDMusicCard >> renderTracksOn: html [
	"Die Sammlung. Sie ändert sich nie und wird deshalb nicht gepusht."

	html unorderedList
		class: 'tracks';
		with: [
			HWDHub default store tracks do: [ :track |
				(HWDDragAndDrop draggable: html listItem item: track key)
					class: 'hwd-item';
					with: [
						html span: track title.
						html span class: 'muted'; with: track artist ] ] ]
]

{ #category : 'rendering' }
HWDMusicCard >> renderNewPlaylistOn: html [

	html form
		class: 'row';
		stimulusController: 'reset';
		stimulusAction: 'turbo:submit-end->reset#clear';
		with: [
			html textInput
				id: 'hwd-new-playlist';
				value: '';
				placeholder: 'Neue Playlist ...';
				attributeAt: 'maxlength' put: '40';
				attributeAt: 'autocomplete' put: 'off';
				stimulusTarget: 'field' inController: 'reset';
				callback: [ :value | name := value ].
			html submitButton
				class: 'btn primary';
				turboStreamCallback: [ :ts | self report: (HWDHub default addPlaylist: name) on: ts ];
				with: 'Anlegen' ]
]

{ #category : 'actions' }
HWDMusicCard >> report: aStringOrNil on: aTurboStreamBuilder [
	"Zeigt die Meldung nur im auslösenden Fenster."

	aStringOrNil ifNotNil: [ aTurboStreamBuilder update: 'hwd-music-flash' with: aStringOrNil ]
]

{ #category : 'actions' }
HWDMusicCard >> drop: anItemKey on: aZoneKey before: aBeforeKey [
	"Die Zone playlists ordnet die Playlists um, alle anderen nehmen Titel an."

	^ aZoneKey = 'playlists'
		  ifTrue: [ HWDHub default movePlaylist: anItemKey before: aBeforeKey ]
		  ifFalse: [ HWDHub default drop: anItemKey on: aZoneKey before: aBeforeKey ]
]
