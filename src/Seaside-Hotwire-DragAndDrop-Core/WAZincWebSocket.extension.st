Extension { #name : 'WAZincWebSocket' }

{ #category : '*Seaside-Hotwire-DragAndDrop-Core' }
WAZincWebSocket >> isHandshakePending [
	"True while the socket is registered but the WebSocket handshake is still running.
	 HWDPusher skips such sockets."

	^ znWebSocket isNil
]
