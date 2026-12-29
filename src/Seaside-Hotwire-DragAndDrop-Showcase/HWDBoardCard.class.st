"
Zweites Beispiel für HWDDragAndDrop: Aufgaben zwischen den Spalten einer Tafel verschieben.
Es zeigt, dass mehrere unabhängige Bereiche auf einer Seite stehen können. Die Gruppe board
und die Gruppe music nehmen gegenseitig nichts an.

VARIABLEN
  dnd   HWDDragAndDrop der Gruppe board
"
Class {
	#name : 'HWDBoardCard',
	#superclass : 'HWDCard',
	#instVars : [
		'dnd'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'initialization' }
HWDBoardCard >> initialize [

	super initialize.
	dnd := HWDDragAndDrop
		       group: 'board'
		       onDrop: [ :item :zone :ts | HWDHub default moveTask: item to: zone ]
]

{ #category : 'accessing' }
HWDBoardCard >> title [

	^ 'Aufgabentafel'
]

{ #category : 'accessing' }
HWDBoardCard >> technique [

	^ 'Eigene Gruppe'
]

{ #category : 'accessing' }
HWDBoardCard >> explanation [

	^ 'Karten zwischen den Spalten verschieben. Alle offenen Fenster ziehen sofort nach.'
]

{ #category : 'accessing' }
HWDBoardCard >> cssClass [

	^ 'wide'
]

{ #category : 'rendering' }
HWDBoardCard >> renderBodyOn: html [

	dnd renderOn: html with: [
		html div
			id: 'hwd-board';
			class: 'board';
			with: [ HWDHub default critical: [ HWDHub default renderBoardOn: html ] ] ]
]
