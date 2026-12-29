"
I distribute Turbo Streams over WebSockets to all connected windows, also outside of a request
(for example from a background process).

USAGE
     pusher := HWDPusher new.                                   (one instance per shared model)
     html render: (HWDTurboStreamSource new pusher: pusher).    (while rendering the page)
     pusher turboStream: [ :ts | ts update: 'list' with: [ :html | ... ] ].

DIFFERENCES TO MY SUPERCLASS
- Sockets whose handshake is still running are skipped instead of raising an error.
- Disconnected or failing sockets are removed.
- Messages from the browser are discarded. Without a receiver the superclass would send them
  to nil and raise an error.

LIMITATIONS
- Sending happens inside my mutex, so that messages do not get mixed up. A very slow client
  therefore delays all others.
- A socket whose handshake is never completed stays in the list.
- Pushed HTML cannot contain Seaside callbacks.
"
Class {
	#name : 'HWDPusher',
	#superclass : 'WAWebSocketTurboStreamPusherOutsideOfRequest',
	#category : 'Seaside-Hotwire-DragAndDrop-Core',
	#package : 'Seaside-Hotwire-DragAndDrop-Core'
}

{ #category : 'sockets' }
HWDPusher >> addSocket: aWebSocket [
	"Add a new socket. Incoming messages are discarded."

	aWebSocket onMessage: [ :message | ].
	super addSocket: aWebSocket
]

{ #category : 'accessing' }
HWDPusher >> connectionCount [
	"The number of fully connected windows."

	^ self mutex critical: [
		  (sockets select: [ :each | each isHandshakePending not and: [ each isConnected ] ]) size ]
]

{ #category : 'sending' }
HWDPusher >> push: aString [
	"Send aString to all connected windows and remove dead sockets on the way."

	self mutex critical: [
		sockets removeAllSuchThat: [ :each | (self deliver: aString to: each) not ] ]
]

{ #category : 'private' }
HWDPusher >> deliver: aString to: aSocket [
	"Answer false if the socket is to be removed."

	aSocket isHandshakePending ifTrue: [ ^ true ].
	^ [
	  aSocket isConnected
		  ifTrue: [
			  aSocket send: aString.
			  true ]
		  ifFalse: [ false ] ]
		  on: Error
		  do: [ false ]
]
