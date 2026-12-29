"
Lazy Turbo Frame: Beim ersten Seitenaufbau rendere ich nur einen Platzhalter
(#renderLazyTurboFrameContentsOn:). Erst wenn der Rahmen sichtbar wird, holt Turbo den
echten Inhalt. So hält Teures den Seitenaufbau nicht auf.
"
Class {
	#name : 'HWLazyCard',
	#superclass : 'HWCard',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'initialization' }
HWLazyCard >> initialize [

	super initialize.
	self addDecoration: (HWTurboFrame new
			 loadLazy;
			 refreshUsingMorph;
			 yourself)
]

{ #category : 'accessing' }
HWLazyCard >> cssClass [

	^ 'wide'
]

{ #category : 'accessing' }
HWLazyCard >> explanation [

	^ 'Diese Kennzahlen wurden erst beim Sichtbarwerden berechnet. Die kurze Wartezeit ist künstlich, damit man den Platzhalter sieht.'
]

{ #category : 'accessing' }
HWLazyCard >> technique [

	^ 'Lazy Turbo Frame'
]

{ #category : 'accessing' }
HWLazyCard >> title [

	^ 'Blick ins Image'
]

{ #category : 'rendering' }
HWLazyCard >> renderBodyOn: html [

	| classes |
	"Nur zur Anschauung: simuliert eine langsame Abfrage."
	800 milliSeconds wait.
	classes := Smalltalk globals allClasses.
	html div
		class: 'stats';
		with: [
			{
				('Pharo' -> SystemVersion current major printString).
				('Klassen' -> classes size printString).
				('Methoden' -> (classes inject: 0 into: [ :sum :each |
					 sum + each methodDictionary size + each class methodDictionary size ]) printString).
				('Pakete' -> PackageOrganizer default packages size printString) } do: [ :pair |
				html div
					class: 'stat';
					with: [
						html div class: 'stat-label'; with: pair key.
						html div class: 'stat-value'; with: pair value ] ] ].
	html anchor
		class: 'btn';
		callback: [  ];
		with: 'Neu berechnen (' , HWHub clockString , ')'
]

{ #category : 'rendering' }
HWLazyCard >> renderLazyTurboFrameContentsOn: html [
	"Der Platzhalter, bis der echte Inhalt da ist."

	(html tag: 'section')
		class: 'card wide';
		with: [
			html heading level: 2; with: self title.
			html div class: 'skeleton'; with: ''.
			html div class: 'skeleton short'; with: '' ]
]
