"
Die gemeinsame Datendrehscheibe aller Sitzungen: Abstimmung, Chatverlauf, Messwerte, der
WebSocket-Pusher und der Ticker-Prozess.

Seaside verarbeitet Anfragen parallel, deshalb schützt ein Mutex die gemeinsamen Daten.
Reihenfolge der Sperren ist immer Hub vor Pusher, nie umgekehrt (kein Deadlock).
Alle Daten liegen nur im Speicher; HWHub reset löscht sie.
"
Class {
	#name : 'HWHub',
	#superclass : 'Object',
	#instVars : [ 'mutex', 'pusher', 'votes', 'messages', 'samples', 'ticker' ],
	#classInstVars : [ 'default' ],
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'accessing' }
HWHub class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
HWHub class >> reset [
	"Verwirft alle Daten. Offene Browser danach neu laden."

	default ifNotNil: [ default stopTicker ].
	default := nil
]

{ #category : 'formatting' }
HWHub class >> clockString [

	| now |
	now := Time now.
	^ (now hour printPaddedWith: $0 to: 2) , ':'
		, (now minute printPaddedWith: $0 to: 2) , ':'
		, (now second printPaddedWith: $0 to: 2)
]

{ #category : 'formatting' }
HWHub class >> usedMegabytes [

	^ (Smalltalk vm memorySize - Smalltalk vm freeSize) / 1048576.0
]

{ #category : 'formatting' }
HWHub class >> memoryString [

	^ (self usedMegabytes printShowingDecimalPlaces: 1) , ' MB'
]

{ #category : 'initialization' }
HWHub >> initialize [

	super initialize.
	mutex := Semaphore forMutualExclusion.
	pusher := HWPusher new.
	votes := Dictionary new.
	self languages do: [ :each | votes at: each put: 0 ].
	messages := OrderedCollection new.
	samples := OrderedCollection new
]

{ #category : 'accessing' }
HWHub >> languages [

	^ #( 'Pharo' 'Perl' 'Tcl/Tk' 'Python' )
]

{ #category : 'accessing' }
HWHub >> messages [
	"Eine Kopie, damit beim Rendern nichts unter den Füßen geändert wird."

	^ mutex critical: [ messages asArray ]
]

{ #category : 'accessing' }
HWHub >> pusher [

	^ pusher
]

{ #category : 'accessing' }
HWHub >> votesFor: aLanguage [

	^ votes at: aLanguage
]

{ #category : 'actions' }
HWHub >> vote: aLanguage [
	"Zählt eine Stimme und schickt die neue Grafik an alle."

	mutex critical: [
		votes at: aLanguage put: (votes at: aLanguage) + 1.
		pusher turboStream: [ :ts |
			ts update: 'hw-poll' morph: true with: [ :html | self renderPollOn: html ] ] ]
]

{ #category : 'actions' }
HWHub >> say: aString from: aName [
	"Nimmt eine Nachricht an, merkt sich die letzten 30 und verteilt sie."

	| text message |
	text := (aString ifNil: [ '' ]) trimBoth.
	text ifEmpty: [ ^ self ].
	text size > 200 ifTrue: [ text := text first: 200 ].
	message := {
		           HWHub clockString.
		           ((aName ifNil: [ '' ]) trimBoth ifEmpty: [ 'anonym' ]).
		           text }.
	mutex critical: [
		messages add: message.
		[ messages size > 30 ] whileTrue: [ messages removeFirst ].
		pusher turboStream: [ :ts |
			ts append: 'hw-chat' with: [ :html | self renderMessage: message on: html ] ] ]
]

{ #category : 'rendering' }
HWHub >> renderMessage: aMessage on: html [

	html listItem: [
		html span class: 'muted'; with: aMessage first.
		html strong with: ' ' , aMessage second , ': '.
		"with: kodiert Sonderzeichen - kein HTML von Benutzern möglich."
		html span with: aMessage third ]
]

{ #category : 'rendering' }
HWHub >> renderPollOn: html [

	| total |
	total := votes values inject: 0 into: [ :a :b | a + b ].
	self languages do: [ :language |
		| count percent |
		count := votes at: language.
		percent := total = 0 ifTrue: [ 0 ] ifFalse: [ (count * 100 / total) rounded ].
		html div
			class: 'poll-row';
			id: 'hw-poll-' , (language select: #isLetter);
			with: [
				html span class: 'poll-label'; with: language.
				html div
					class: 'poll-track';
					with: [
						html div
							class: 'poll-bar';
							style: 'width: ' , percent printString , '%';
							with: '' ].
				html span class: 'poll-count'; with: count printString ] ]
]

{ #category : 'rendering' }
HWHub >> renderSparkOn: html [
	"Balkendiagramm der letzten Speicherwerte, auf den Wertebereich skaliert."

	| values low high |
	values := samples asArray.
	values ifEmpty: [ ^ self ].
	low := values min.
	high := values max.
	values do: [ :each |
		| height |
		height := high - low < 0.01
			          ifTrue: [ 50 ]
			          ifFalse: [ (10 + ((each - low) / (high - low) * 90)) rounded ].
		html span
			style: 'height: ' , height printString , '%';
			with: '' ]
]

{ #category : 'ticker' }
HWHub >> startTicker [
	"Startet den Hintergrundprozess, der jede Sekunde tickt."

	self stopTicker.
	ticker := [
	          [ true ] whileTrue: [
		          1 second wait.
		          "Ein Fehler beim Senden darf den Ticker nicht beenden."
		          [ self tick ]
			          on: Error
			          do: [ :error | ('HWShowcase ticker: ' , error description) traceCr ] ] ]
		          forkAt: Processor userBackgroundPriority
		          named: 'HWShowcase ticker'
]

{ #category : 'ticker' }
HWHub >> stopTicker [

	ticker ifNotNil: [ ticker terminate ].
	ticker := nil
]

{ #category : 'ticker' }
HWHub >> tick [
	"Ein Takt: Messwert sammeln und an alle offenen Fenster schicken."

	| clients |
	samples add: HWHub usedMegabytes.
	[ samples size > 40 ] whileTrue: [ samples removeFirst ].
	clients := pusher connectionCount.
	clients = 0 ifTrue: [ ^ self ].
	pusher turboStream: [ :ts |
		ts update: 'hw-clock' with: HWHub clockString.
		ts update: 'hw-clients' with: clients printString.
		ts update: 'hw-memory' with: HWHub memoryString.
		ts update: 'hw-spark' with: [ :html | self renderSparkOn: html ] ]
]
