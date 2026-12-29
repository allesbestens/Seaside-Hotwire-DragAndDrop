"
Server-Push ohne Zutun des Benutzers. Der Ticker im HWHub schickt jede Sekunde neue Werte
an alle offenen Browser. Ich selbst rendere nur den Startzustand; alles Weitere kommt als
Turbo Stream über den WebSocket und zielt auf die unten vergebenen IDs.
"
Class {
	#name : 'HWLiveCard',
	#superclass : 'HWCard',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'accessing' }
HWLiveCard >> explanation [

	^ 'Der Server sendet jede Sekunde von sich aus. Kein Polling, kein Neuladen. Im Code: pusher turboStream: [ :ts | ts update: ''hw-clock'' with: ... ]'
]

{ #category : 'accessing' }
HWLiveCard >> technique [

	^ 'WebSocket Push'
]

{ #category : 'accessing' }
HWLiveCard >> title [

	^ 'Live vom Server'
]

{ #category : 'rendering' }
HWLiveCard >> renderBodyOn: html [

	html div
		class: 'stats';
		with: [
			self renderStat: 'Serverzeit' id: 'hw-clock' value: HWHub clockString on: html.
			self renderStat: 'Verbundene Fenster' id: 'hw-clients' value: HWHub default pusher connectionCount printString on: html.
			self renderStat: 'Image-Speicher' id: 'hw-memory' value: HWHub memoryString on: html ].
	html div
		id: 'hw-spark';
		class: 'spark';
		with: [ HWHub default renderSparkOn: html ]
]

{ #category : 'rendering' }
HWLiveCard >> renderStat: aLabel id: anId value: aString on: html [

	html div
		class: 'stat';
		with: [
			html div class: 'stat-label'; with: aLabel.
			html div
				class: 'stat-value';
				id: anId;
				with: aString ]
]
