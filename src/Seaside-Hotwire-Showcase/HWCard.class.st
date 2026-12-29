"
Abstrakte Oberklasse aller Karten. Ich zeichne Rahmen, Überschrift, Technik-Etikett und
Erklärung. Unterklassen implementieren #title, #technique, #explanation und #renderBodyOn:.
"
Class {
	#name : 'HWCard',
	#superclass : 'WAComponent',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'accessing' }
HWCard >> cssClass [
	"Zusätzliche CSS-Klasse, z.B. 'wide' für doppelte Breite."

	^ ''
]

{ #category : 'accessing' }
HWCard >> explanation [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HWCard >> technique [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HWCard >> title [

	^ self subclassResponsibility
]

{ #category : 'rendering' }
HWCard >> renderBodyOn: html [

	self subclassResponsibility
]

{ #category : 'rendering' }
HWCard >> renderContentOn: html [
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
