"
Rendert <turbo-stream-source> mit der richtigen WebSocket-Adresse.

Die Originalklasse WAWebSocketTurboStreamSource hat 'ws://localhost:8080' fest im Code.
Ich nehme stattdessen den Host, unter dem der Browser die Seite geholt hat; hinter einem
HTTPS-Proxy (Header X-Forwarded-Proto) wird daraus wss://.
"
Class {
	#name : 'HWTurboStreamSource',
	#superclass : 'WAWebSocketTurboStreamSource',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'rendering' }
HWTurboStreamSource >> renderContentOn: html [

	| request scheme pusherId url |
	request := self requestContext request.
	scheme := (request headerAt: 'x-forwarded-proto') = 'https'
		          ifTrue: [ 'wss://' ]
		          ifFalse: [ 'ws://' ].
	"Meldet den Pusher beim WebSocket-Filter der Sitzung an."
	pusherId := self filter registerPusher: self pusher context: self requestContext.
	url := html context actionUrl withField: WAWebSocket headerField value: pusherId.
	(html tag: 'turbo-stream-source')
		id: 'hw-stream-source';
		turboPermanent;
		attributeAt: 'src' put: scheme , (request headerAt: 'host') , url asString
]
