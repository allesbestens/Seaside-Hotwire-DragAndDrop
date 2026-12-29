"
Ein robuster Turbo-Stream-Pusher, der auch ausserhalb eines HTTP-Requests senden kann
(nötig für den Ticker).

Gegenüber der Oberklasse (Seaside 3.6.0) ändere ich #push:
  - Ein Socket wird schon registriert, BEVOR die Verbindung steht (znWebSocket ist dann nil).
    Die Originalmethode fragt trotzdem isConnected und würde mit einem Fehler abbrechen.
  - Tote Verbindungen werden entfernt, statt sich anzusammeln.
  - Ein fehlerhafter Client hält die Zustellung an die übrigen nicht auf.
"
Class {
	#name : 'HWPusher',
	#superclass : 'WAWebSocketTurboStreamPusherOutsideOfRequest',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'accessing' }
HWPusher >> connectionCount [

	^ self mutex critical: [
		  (sockets select: [ :each | (self isPending: each) not and: [ each isConnected ] ]) size ]
]

{ #category : 'testing' }
HWPusher >> isPending: aSocket [
	"Registriert, aber der WebSocket-Handshake ist noch nicht abgeschlossen.
	 Es gibt dafür keinen öffentlichen Zugriff, daher instVarNamed:."

	^ (aSocket instVarNamed: #znWebSocket) isNil
]

{ #category : 'private' }
HWPusher >> deliver: aString to: aSocket [
	"Antwortet false, wenn der Socket entfernt werden soll."

	(self isPending: aSocket) ifTrue: [ ^ true ].
	^ [
	  aSocket isConnected
		  ifTrue: [
			  aSocket send: aString.
			  true ]
		  ifFalse: [ false ] ]
		  on: Error
		  do: [ false ]
]

{ #category : 'public' }
HWPusher >> push: aString [

	self mutex critical: [
		sockets removeAllSuchThat: [ :each | (self deliver: aString to: each) not ] ]
]
