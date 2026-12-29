"
Tests für die Logik hinter dem Showcase (ohne Browser).
Jeder Test arbeitet mit einem eigenen HWHub, der laufende Showcase bleibt unberührt.
"
Class {
	#name : 'HWShowcaseTest',
	#superclass : 'TestCase',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'tests' }
HWShowcaseTest >> testVoteIsCounted [

	| hub |
	hub := HWHub new.
	hub vote: 'Pharo'.
	hub vote: 'Pharo'.
	self assert: (hub votesFor: 'Pharo') equals: 2.
	self assert: (hub votesFor: 'Perl') equals: 0
]

{ #category : 'tests' }
HWShowcaseTest >> testChatKeepsThirtyMessagesAndIgnoresEmptyOnes [

	| hub |
	hub := HWHub new.
	hub say: '   ' from: 'x'.
	self assert: hub messages isEmpty.
	1 to: 35 do: [ :i | hub say: i printString from: '' ].
	self assert: hub messages size equals: 30.
	self assert: hub messages first third equals: '6'.
	self assert: hub messages first second equals: 'anonym'
]

{ #category : 'tests' }
HWShowcaseTest >> testTaskToggle [

	| task |
	task := HWTask title: 'a'.
	self deny: task isDone.
	task toggle.
	self assert: task isDone.
	self deny: task domId equals: (HWTask title: 'b') domId
]

{ #category : 'tests' }
HWShowcaseTest >> testPendingSocketSurvivesPush [
	"Der Fall, an dem die Originalklasse scheitert: registriert, noch nicht verbunden."

	| pusher socket |
	pusher := HWPusher new.
	socket := WAZincWebSocket basicNew.
	pusher addSocket: socket.
	pusher push: 'x'.
	self assert: pusher connectionCount equals: 0.
	self assert: (pusher instVarNamed: #sockets) size equals: 1
]
