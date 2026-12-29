"
Ich bin eine Karte auf der Tafel der Demo: ein Schlüssel (z.B. a1), ein Text und der Schlüssel
der Spalte, in der ich liege (siehe HWDStore class>>columns).
"
Class {
	#name : 'HWDTask',
	#superclass : 'Object',
	#instVars : [
		'key',
		'title',
		'column'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'instance creation' }
HWDTask class >> key: keyArg title: titleArg column: columnArg [
	"Neue Instanz."

	^ self new
		  setKey: keyArg title: titleArg column: columnArg;
		  yourself
]

{ #category : 'initialization' }
HWDTask >> setKey: keyArg title: titleArg column: columnArg [

	key := keyArg.
	title := titleArg.
	column := columnArg.
]

{ #category : 'accessing' }
HWDTask >> key [

	^ key
]

{ #category : 'accessing' }
HWDTask >> title [

	^ title
]

{ #category : 'accessing' }
HWDTask >> column [

	^ column
]

{ #category : 'accessing' }
HWDTask >> column: aColumnKey [

	column := aColumnKey
]
