"
Wie WATurboFrame, aber ohne das Attribut data-turbo-action=""replace"", das Seaside 3.6.0
fest an jeden Frame schreibt.

Grund (im Browser nachgestellt): Mit dem Attribut ersetzt Turbo beim ersten Seiten-Morphing
NACH dem Laden eines Frames sämtliche Elemente, statt sie anzupassen. Ohne das Attribut
bleiben sie erhalten. Nebenwirkung: Die Adresszeile ändert sich bei Klicks im Frame nicht.
"
Class {
	#name : 'HWTurboFrame',
	#superclass : 'WATurboFrame',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'rendering' }
HWTurboFrame >> renderContentOn: html [
	"Wie in der Oberklasse, nur ohne data-turbo-action."

	| tag |
	tag := html tag: 'turbo-frame'.
	tag id: self id.
	refresh ifNotNil: [ tag attributeAt: 'refresh' put: refresh ].
	(self isRegular or: [ self requestContext request isTurboFrameRequest ])
		ifTrue: [ tag with: [ self renderNextOn: html ] ]
		ifFalse: [
			"Noch kein Inhalt: Turbo holt ihn von der angegebenen Adresse nach."
			tag attributeAt: 'src' put: html actionUrl.
			self isLazy ifTrue: [ tag attributeAt: 'loading' put: 'lazy' ].
			tag with: [ self next renderLazyTurboFrameContentsOn: html ] ]
]
