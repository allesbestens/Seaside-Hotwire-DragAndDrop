"
Ein kleiner Chat. Senden: Turbo Stream Callback (HTTP). Empfangen: WebSocket (Broadcast).
Der Name bleibt in der Komponente, also in der Sitzung, gespeichert.

Zwei Stimulus-Controller helfen: 'reset' leert das Eingabefeld nach dem Senden,
'autoscroll' hält die Liste am unteren Ende.
"
Class {
	#name : 'HWChatCard',
	#superclass : 'HWCard',
	#instVars : [ 'nickname' ],
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'initialization' }
HWChatCard >> initialize [

	super initialize.
	nickname := 'Gast ' , 99 atRandom printString
]

{ #category : 'accessing' }
HWChatCard >> explanation [

	^ 'Neue Nachrichten werden an die Liste angehängt (ts append:with:). Seaside kodiert die Texte, eingegebenes HTML wird nur angezeigt.'
]

{ #category : 'accessing' }
HWChatCard >> technique [

	^ 'WebSocket + Stimulus'
]

{ #category : 'accessing' }
HWChatCard >> title [

	^ 'Chat in Echtzeit'
]

{ #category : 'rendering' }
HWChatCard >> renderBodyOn: html [

	| text |
	html unorderedList
		id: 'hw-chat';
		class: 'chat';
		stimulusController: 'autoscroll';
		with: [
			HWHub default messages do: [ :each |
				HWHub default renderMessage: each on: html ] ].

	html form
		class: 'row';
		stimulusController: 'reset';
		stimulusAction: 'turbo:submit-end->reset#clear';
		with: [
			"Die callback:-Blöcke der Felder laufen VOR dem Button-Block. Wenn dieser
			 ausgeführt wird, sind nickname und text also schon gesetzt."
			html textInput
				class: 'short';
				value: nickname;
				attributeAt: 'maxlength' put: '20';
				callback: [ :value | nickname := value ].
			html textInput
				value: '';
				placeholder: 'Nachricht ...';
				attributeAt: 'maxlength' put: '200';
				attributeAt: 'autocomplete' put: 'off';
				stimulusTarget: 'field' inController: 'reset';
				callback: [ :value | text := value ].
			html submitButton
				class: 'btn primary';
				turboStreamCallback: [ :ts | HWHub default say: text from: nickname ];
				with: 'Senden' ]
]
