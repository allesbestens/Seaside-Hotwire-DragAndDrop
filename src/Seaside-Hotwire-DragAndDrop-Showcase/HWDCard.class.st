"
Abstrakte Oberklasse der Karten in HWDShowcase. Ich zeichne
Rahmen, Überschrift, Technik-Etikett und Erklärung. Unterklassen implementieren #title,
#technique, #explanation und #renderBodyOn:.
"
Class {
	#name : 'HWDCard',
	#superclass : 'WAComponent',
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'rendering' }
HWDCard >> renderContentOn: html [
	"Template-Methode: der Aufbau ist für alle Karten gleich."

	(html tag: 'section')
		class: 'card ' , self cssClass;
		with: [
			html div
				class: 'card-head';
				with: [
					html heading level: 2; with: self title.
					html span class: 'badge'; with: self technique ].
			html paragraph class: 'hint'; with: self explanation.
			self renderBodyOn: html ]
]

{ #category : 'rendering' }
HWDCard >> renderBodyOn: html [

	self subclassResponsibility
]

{ #category : 'accessing' }
HWDCard >> title [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HWDCard >> technique [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HWDCard >> explanation [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HWDCard >> cssClass [
	"Zusätzliche CSS-Klasse, z.B. wide für die volle Breite."

	^ ''
]
