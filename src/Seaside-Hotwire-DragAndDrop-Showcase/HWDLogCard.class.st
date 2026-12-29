"
Ich zeige die letzten Änderungen aller Benutzer. Ich habe keine eigenen Callbacks; HWDHub
schickt meinen Inhalt nach jeder Änderung neu.
"
Class {
	#name : 'HWDLogCard',
	#superclass : 'HWDCard',
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'accessing' }
HWDLogCard >> title [

	^ 'Protokoll'
]

{ #category : 'accessing' }
HWDLogCard >> technique [

	^ 'WebSocket Push'
]

{ #category : 'accessing' }
HWDLogCard >> explanation [

	^ 'Die letzten Änderungen aus allen Fenstern.'
]

{ #category : 'accessing' }
HWDLogCard >> cssClass [

	^ 'wide'
]

{ #category : 'rendering' }
HWDLogCard >> renderBodyOn: html [

	html unorderedList
		id: 'hwd-log';
		class: 'log';
		with: [ HWDHub default critical: [ HWDHub default renderLogOn: html ] ]
]
