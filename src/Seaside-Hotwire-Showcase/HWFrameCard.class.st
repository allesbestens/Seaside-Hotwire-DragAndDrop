"
Turbo Frame: Die Dekoration HWTurboFrame (eine Unterklasse von WATurboFrame) umschließt mich mit <turbo-frame id=""hw-counter"">.
Links und Formulare darin laden automatisch nur diesen Rahmen neu.
Am Programm ändert sich sonst nichts: ganz normale Seaside-Callbacks.
"
Class {
	#name : 'HWFrameCard',
	#superclass : 'HWCard',
	#instVars : [ 'count' ],
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'initialization' }
HWFrameCard >> initialize [

	super initialize.
	count := 0.
	self addDecoration: (HWTurboFrame newWithId: 'hw-counter')
]

{ #category : 'accessing' }
HWFrameCard >> explanation [

	^ 'Vergleiche die Zeit unten mit der im Seitenkopf: Hier ändert sie sich bei jedem Klick, oben nicht.'
]

{ #category : 'accessing' }
HWFrameCard >> technique [

	^ 'Turbo Frame'
]

{ #category : 'accessing' }
HWFrameCard >> title [

	^ 'Zähler im Rahmen'
]

{ #category : 'rendering' }
HWFrameCard >> renderBodyOn: html [

	html div class: 'big'; with: count.
	html div
		class: 'row center';
		with: [
			html anchor class: 'btn'; callback: [ count := count - 1 ]; with: '−1'.
			html anchor class: 'btn'; callback: [ count := 0 ]; with: 'Null'.
			html anchor class: 'btn primary'; callback: [ count := count + 1 ]; with: '+1' ].
	html div
		class: 'muted center';
		with: 'Rahmen gerendert: ' , HWHub clockString
]
