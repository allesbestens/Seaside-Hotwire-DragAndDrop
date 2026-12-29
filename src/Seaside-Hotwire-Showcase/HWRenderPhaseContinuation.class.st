"
Fängt Frame-Anfragen mit ungültiger Sitzung ab (Server neu gestartet, Anwendung neu
registriert, Sitzung abgelaufen).

Seaside 3.6.0 legt dann eine neue Sitzung an und will nur den Rahmen rendern. Dafür fehlt
aber der Render-Kontext der ursprünglichen Seite: Der Server antwortet mit HTTP 500
(receiver of document:during: is nil) und im Browser bleibt der Platzhalter stehen.

Ich antworte stattdessen mit der Turbo-Anweisung, die ganze Seite neu zu laden.
"
Class {
	#name : 'HWRenderPhaseContinuation',
	#superclass : 'WATurboRenderPhaseContinuation',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'processing' }
HWRenderPhaseContinuation >> processRendering: aResponse [

	(self requestContext request isTurboFrameRequest and: [ renderContext isNil ])
		ifTrue: [ ^ self requestPageReloadOn: aResponse ].
	super processRendering: aResponse
]

{ #category : 'processing' }
HWRenderPhaseContinuation >> requestPageReloadOn: aResponse [
	"turbo-visit-control = reload: Turbo verwirft den Frame-Abruf und lädt die Seite komplett."

	aResponse
		doNotCache;
		contentType: self application contentType.
	aResponse stream nextPutAll:
		'<!DOCTYPE html><html><head><meta name="turbo-visit-control" content="reload"></head><body></body></html>'
]
