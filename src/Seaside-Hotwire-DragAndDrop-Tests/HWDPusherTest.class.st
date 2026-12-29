"
Tests for HWDPusher without a network: a socket in its handshake must not raise an error and
is kept, a dead socket is removed, incoming messages have a receiver.
"
Class {
	#name : 'HWDPusherTest',
	#superclass : 'TestCase',
	#category : 'Seaside-Hotwire-DragAndDrop-Tests',
	#package : 'Seaside-Hotwire-DragAndDrop-Tests'
}

{ #category : 'tests' }
HWDPusherTest >> testPendingSocketSurvivesPush [

	| pusher socket |
	pusher := HWDPusher new.
	socket := WAZincWebSocket basicNew.
	pusher addSocket: socket.
	pusher push: 'x'.
	self assert: pusher connectionCount equals: 0.
	self assert: (pusher instVarNamed: #sockets) size equals: 1
]

{ #category : 'tests' }
HWDPusherTest >> testClosedSocketIsRemoved [

	| pusher socket |
	pusher := HWDPusher new.
	socket := WAZincWebSocket on: ZnWebSocket new.
	pusher addSocket: socket.
	pusher push: 'x'.
	self assert: (pusher instVarNamed: #sockets) isEmpty
]

{ #category : 'tests' }
HWDPusherTest >> testIncomingMessagesAreIgnored [

	| socket |
	socket := WAZincWebSocket basicNew.
	HWDPusher new addSocket: socket.
	self assert: (socket instVarNamed: #onMessage) notNil
]
