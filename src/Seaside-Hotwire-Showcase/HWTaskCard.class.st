"
Aufgabenliste (je Sitzung). Zeigt die Turbo-Stream-Aktionen append, replace, remove und
update. Die Antwort auf einen Klick enthält nur die geänderten Fragmente.

Bemerkenswert: Auch die Links in nachträglich eingefügten Zeilen haben funktionierende
Seaside-Callbacks, denn die Zeile wird mit derselben Methode #renderTask:on: erzeugt.
"
Class {
	#name : 'HWTaskCard',
	#superclass : 'HWCard',
	#instVars : [ 'tasks' ],
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'initialization' }
HWTaskCard >> initialize [

	super initialize.
	tasks := OrderedCollection
		with: (HWTask title: 'Showcase ausprobieren')
		with: (HWTask title: 'Zweites Fenster öffnen')
]

{ #category : 'accessing' }
HWTaskCard >> explanation [

	^ 'Nur die betroffene Zeile wird angehängt, ersetzt oder entfernt. Der Rest der Seite bleibt unangetastet.'
]

{ #category : 'accessing' }
HWTaskCard >> tasks [

	^ tasks
]

{ #category : 'accessing' }
HWTaskCard >> technique [

	^ 'Turbo Streams'
]

{ #category : 'accessing' }
HWTaskCard >> title [

	^ 'Aufgaben'
]

{ #category : 'accessing' }
HWTaskCard >> summary [

	| open |
	open := (tasks reject: [ :each | each isDone ]) size.
	^ open printString , ' offen von ' , tasks size printString
]

{ #category : 'actions' }
HWTaskCard >> add: aString on: aStream [
	"Legt eine Aufgabe an und hängt genau ihre Zeile an die Liste an."

	| task |
	aString trimBoth ifEmpty: [ ^ self ].
	task := HWTask title: aString trimBoth.
	tasks add: task.
	aStream append: 'hw-tasks' with: [ :html | self renderTask: task on: html ].
	aStream update: 'hw-summary' with: self summary
]

{ #category : 'actions' }
HWTaskCard >> remove: aTask on: aStream [

	tasks remove: aTask ifAbsent: [  ].
	aStream remove: aTask domId.
	aStream update: 'hw-summary' with: self summary
]

{ #category : 'actions' }
HWTaskCard >> toggle: aTask on: aStream [

	aTask toggle.
	aStream replace: aTask domId with: [ :html | self renderTask: aTask on: html ].
	aStream update: 'hw-summary' with: self summary
]

{ #category : 'rendering' }
HWTaskCard >> renderBodyOn: html [

	| title |
	html unorderedList
		id: 'hw-tasks';
		class: 'tasks';
		with: [ tasks do: [ :each | self renderTask: each on: html ] ].
	html div id: 'hw-summary'; class: 'muted'; with: self summary.
	html form
		class: 'row';
		stimulusController: 'reset';
		stimulusAction: 'turbo:submit-end->reset#clear';
		with: [
			html textInput
				value: '';
				placeholder: 'Neue Aufgabe ...';
				attributeAt: 'maxlength' put: '80';
				attributeAt: 'autocomplete' put: 'off';
				stimulusTarget: 'field' inController: 'reset';
				callback: [ :value | title := value ].
			html submitButton
				class: 'btn primary';
				turboStreamCallback: [ :ts | self add: title on: ts ];
				with: 'Anlegen' ]
]

{ #category : 'rendering' }
HWTaskCard >> renderTask: aTask on: html [

	html listItem
		id: aTask domId;
		class: (aTask isDone ifTrue: [ 'done' ] ifFalse: [ 'open' ]);
		with: [
			html anchor
				class: 'check';
				turboStreamCallback: [ :ts | self toggle: aTask on: ts ];
				with: (aTask isDone ifTrue: [ '✓' ] ifFalse: [ '○' ]).
			html span class: 'task-title'; with: aTask title.
			html anchor
				class: 'del';
				turboStreamCallback: [ :ts | self remove: aTask on: ts ];
				with: '✕' ]
]
