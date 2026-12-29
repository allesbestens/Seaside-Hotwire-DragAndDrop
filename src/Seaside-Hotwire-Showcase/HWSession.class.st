"
Seaside merkt sich je Sitzung nur 20 Zwischenstände (Continuations). Jeder Klick in einem
Frame oder Stream verbraucht einen, während der Rest der Seite stehen bleibt - nach ein paar
Klicks wären ältere Links ungültig. Ich behalte deutlich mehr.
"
Class {
	#name : 'HWSession',
	#superclass : 'WASession',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'initialization' }
HWSession >> createContinuationCache [

	^ WAHashCache
		  initialSize: 31
		  maximumSize: 300
		  maximumAbsoluteAge: 0
		  maximumRelativeAge: 0
		  overflowAction: WAHashCache removeRelativeOldest
]
