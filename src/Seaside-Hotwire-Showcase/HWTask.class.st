"
Eine Aufgabe: Titel, Status und eine stabile Nummer für die DOM-ID. Turbo Streams
adressieren Elemente über diese ID.
"
Class {
	#name : 'HWTask',
	#superclass : 'Object',
	#instVars : [ 'number', 'title', 'done' ],
	#classInstVars : [ 'lastNumber' ],
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'instance creation' }
HWTask class >> title: aString [

	^ self new
		title: aString;
		yourself
]

{ #category : 'instance creation' }
HWTask class >> nextNumber [

	lastNumber := (lastNumber ifNil: [ 0 ]) + 1.
	^ lastNumber
]

{ #category : 'initialization' }
HWTask >> initialize [

	super initialize.
	number := self class nextNumber.
	done := false
]

{ #category : 'accessing' }
HWTask >> domId [

	^ 'hw-task-' , number printString
]

{ #category : 'accessing' }
HWTask >> isDone [

	^ done
]

{ #category : 'accessing' }
HWTask >> title [

	^ title
]

{ #category : 'accessing' }
HWTask >> title: aString [

	title := aString
]

{ #category : 'actions' }
HWTask >> toggle [

	done := done not
]
