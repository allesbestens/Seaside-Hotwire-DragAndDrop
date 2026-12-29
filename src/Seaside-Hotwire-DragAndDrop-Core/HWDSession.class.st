"
I am a session that remembers more continuations than WASession.

Every drop is a request of its own while the page with its form stays in place. With the usual
20 continuations the form could become invalid after a few drops. I keep up to 300 and discard
the least recently used first.

HWDDragAndDrop class>>configure: sets me as session class. Applications with their own session
class make it a subclass of mine and set it after configure:.
"
Class {
	#name : 'HWDSession',
	#superclass : 'WASession',
	#category : 'Seaside-Hotwire-DragAndDrop-Core',
	#package : 'Seaside-Hotwire-DragAndDrop-Core'
}

{ #category : 'initialization' }
HWDSession >> createContinuationCache [
	"A larger cache for continuations."

	^ WAHashCache
		  initialSize: 31
		  maximumSize: 300
		  maximumAbsoluteAge: 0
		  maximumRelativeAge: 0
		  overflowAction: WAHashCache removeRelativeOldest
]
