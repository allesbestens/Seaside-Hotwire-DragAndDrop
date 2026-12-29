"
Morphing: Ein Klick rendert serverseitig die KOMPLETTE Seite. Turbo vergleicht sie mit dem
aktuellen Stand und ändert nur, was anders ist. Voraussetzungen:
  1. <meta name=""turbo-refresh-method"" content=""morph"">  (siehe HWShowcase>>updateRoot:)
  2. Die Navigation ersetzt die aktuelle Adresse: turboAction: 'replace'
Elemente mit turboPermanent (und einer ID) fasst Turbo dabei nicht an.
"
Class {
	#name : 'HWMorphCard',
	#superclass : 'HWCard',
	#instVars : [ 'tiles' ],
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'initialization' }
HWMorphCard >> initialize [

	super initialize.
	tiles := (1 to: 9) asOrderedCollection
]

{ #category : 'accessing' }
HWMorphCard >> explanation [

	^ 'Schreib etwas ins Notizfeld, dann mische. Die ganze Seite wird neu gerendert, dein Text und die Scrollposition bleiben erhalten.'
]

{ #category : 'accessing' }
HWMorphCard >> technique [

	^ 'Turbo Morphing'
]

{ #category : 'accessing' }
HWMorphCard >> title [

	^ 'Kacheln mischen'
]

{ #category : 'rendering' }
HWMorphCard >> renderBodyOn: html [

	html div
		class: 'tiles';
		with: [
			tiles do: [ :n |
				"Die ID sagt Turbo, welches Element welchem entspricht."
				html div
					id: 'hw-tile-' , n printString;
					class: 'tile t' , (n \\ 5) printString;
					with: n ] ].
	html textInput
		id: 'hw-note';
		placeholder: 'Notiz, die das Mischen überlebt';
		turboPermanent.
	html div
		class: 'row';
		with: [
			self renderButton: 'Mischen' do: [ tiles := tiles shuffled ] on: html.
			self renderButton: 'Sortieren' do: [ tiles := tiles sorted asOrderedCollection ] on: html.
			self renderButton: 'Neue Kachel' do: [
				tiles size < 24 ifTrue: [ tiles add: (tiles inject: 0 into: [ :a :b | a max: b ]) + 1 ] ] on: html.
			self renderButton: 'Zurücksetzen' do: [ tiles := (1 to: 9) asOrderedCollection ] on: html ]
]

{ #category : 'rendering' }
HWMorphCard >> renderButton: aLabel do: aBlock on: html [

	html anchor
		class: 'btn';
		turboAction: 'replace';
		callback: aBlock;
		with: aLabel
]
