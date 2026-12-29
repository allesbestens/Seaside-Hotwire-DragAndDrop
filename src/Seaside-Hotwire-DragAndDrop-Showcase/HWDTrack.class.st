"
Ich bin ein Titel der Sammlung in der Demo: ein Schlüssel (z.B. t1), Name und Interpret.
Ich bin unveränderlich. HWDStore verwaltet mich; Playlists merken sich nur meinen Schlüssel.
"
Class {
	#name : 'HWDTrack',
	#superclass : 'Object',
	#instVars : [
		'key',
		'title',
		'artist'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'instance creation' }
HWDTrack class >> key: keyArg title: titleArg artist: artistArg [
	"Neue Instanz."

	^ self new
		  setKey: keyArg title: titleArg artist: artistArg;
		  yourself
]

{ #category : 'initialization' }
HWDTrack >> setKey: keyArg title: titleArg artist: artistArg [

	key := keyArg.
	title := titleArg.
	artist := artistArg.
]

{ #category : 'accessing' }
HWDTrack >> key [

	^ key
]

{ #category : 'accessing' }
HWDTrack >> title [

	^ title
]

{ #category : 'accessing' }
HWDTrack >> artist [

	^ artist
]
