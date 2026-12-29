"
Ich bin eine Playlist der Demo: ein Schlüssel (z.B. p1), ein Name und die geordneten Schlüssel
meiner Titel. Ich bin zugleich Ablagezone und Quelle: meine Einträge lassen sich weiterziehen.
Geändert werde ich nur durch HWDStore.
"
Class {
	#name : 'HWDPlaylist',
	#superclass : 'Object',
	#instVars : [
		'key',
		'name',
		'trackKeys'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'instance creation' }
HWDPlaylist class >> key: keyArg name: nameArg trackKeys: trackKeysArg [
	"Neue Instanz."

	^ self new
		  setKey: keyArg name: nameArg trackKeys: trackKeysArg;
		  yourself
]

{ #category : 'initialization' }
HWDPlaylist >> setKey: keyArg name: nameArg trackKeys: trackKeysArg [

	key := keyArg.
	name := nameArg.
	trackKeys := trackKeysArg.
]

{ #category : 'accessing' }
HWDPlaylist >> key [

	^ key
]

{ #category : 'accessing' }
HWDPlaylist >> name [

	^ name
]

{ #category : 'accessing' }
HWDPlaylist >> trackKeys [

	^ trackKeys
]

{ #category : 'testing' }
HWDPlaylist >> includes: aTrackKey [

	^ trackKeys includes: aTrackKey
]
