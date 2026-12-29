"
I connect a page to an HWDPusher. I also show the state of the connection.

     html render: (HWDTurboStreamSource new pusher: aPusher).

I only render an element with the Stimulus controller hwd-live and the PATH of the WebSocket
request. The controller creates the <turbo-stream-source> with the complete address in the
browser (see HWDFileLibrary). My superclass instead writes ws://localhost:8080 into the page.

I am marked turbo-permanent: the connection survives a page morph. There should be at most
one instance of me per page.
"
Class {
	#name : 'HWDTurboStreamSource',
	#superclass : 'WAWebSocketTurboStreamSource',
	#category : 'Seaside-Hotwire-DragAndDrop-Core',
	#package : 'Seaside-Hotwire-DragAndDrop-Core'
}

{ #category : 'rendering' }
HWDTurboStreamSource >> renderContentOn: html [
	"Register the pusher with the WebSocket filter of the session and render the indicator."

	| pusherId url |
	pusherId := self filter registerPusher: self pusher context: self requestContext.
	url := html context actionUrl withField: WAWebSocket headerField value: pusherId.
	(html tag: 'span')
		id: 'hwd-live';
		class: 'hwd-live';
		turboPermanent;
		stimulusController: 'hwd-live';
		dataAttributeAt: 'hwd-live-path-value' put: url asString;
		with: [
			html span
				stimulusTarget: 'label' inController: 'hwd-live';
				with: 'connecting ...' ]
]
