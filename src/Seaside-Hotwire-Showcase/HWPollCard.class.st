"
Gemeinsame Abstimmung. Ein Klick läuft als normaler Seaside-Callback zum Server; die neue
Balkengrafik schickt der Server per WebSocket an ALLE, auch an den Abstimmenden selbst.
Deshalb bleibt die HTTP-Antwort auf den Klick leer.

Regel für Broadcasts: In gepushtem HTML dürfen keine Callbacks stehen. Callbacks gehören
zu genau einer Sitzung, der Broadcast geht aber an viele. Darum liegen die Buttons hier
ausserhalb des gepushten Bereichs #hw-poll.
"
Class {
	#name : 'HWPollCard',
	#superclass : 'HWCard',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'accessing' }
HWPollCard >> explanation [

	^ 'Stimme ab und sieh im zweiten Fenster zu: Die Balken wachsen dort mit. Morphing erhält die Elemente, deshalb kann CSS die Breite animieren.'
]

{ #category : 'accessing' }
HWPollCard >> technique [

	^ 'WebSocket + Morph'
]

{ #category : 'accessing' }
HWPollCard >> title [

	^ 'Live-Abstimmung: Lieblingssprache'
]

{ #category : 'rendering' }
HWPollCard >> renderBodyOn: html [

	html div
		id: 'hw-poll';
		with: [ HWHub default renderPollOn: html ].
	html div
		class: 'row';
		with: [
			HWHub default languages do: [ :language |
				"turboStreamCallback: statt callback: - Turbo schickt den Klick per fetch,
				 die Seite bleibt stehen."
				html anchor
					class: 'btn';
					turboStreamCallback: [ :ts | HWHub default vote: language ];
					with: '+1 ' , language ] ]
]
