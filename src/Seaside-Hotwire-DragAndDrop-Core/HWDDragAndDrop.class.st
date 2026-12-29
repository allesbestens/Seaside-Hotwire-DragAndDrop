"
I am the entry point for drag and drop in Seaside applications using Hotwire (Turbo and
Stimulus), without jQuery.

HOW IT WORKS
The browser drags an element (draggable) onto a drop zone (dropZone). My Stimulus controller
hwd puts both keys into a hidden form and submits it by POST. Seaside processes it like any
other form (session, callbacks) and answers with Turbo Streams.
The WebSocket is NOT used to talk to the server; the application uses it to distribute the
result to all windows (see HWDPusher and HWDTurboStreamSource).

USAGE
1. Configure the application once:           HWDDragAndDrop configure: application.
2. In updateRoot: of the root component:     HWDDragAndDrop updateRoot: aRoot.
3. In your component, keep one instance per drag and drop area:

     dnd := HWDDragAndDrop group: 'music' onDrop: [ :item :zone :ts | ... ].

4. Render:

     dnd renderOn: html with: [
         (HWDDragAndDrop draggable: html listItem item: 't1') with: 'Title'.
         (HWDDragAndDrop dropZone: html div zone: 'p1') with: 'Playlist' ].

SORTING
A sortable zone also reports BEFORE which entry the element was dropped:

     (HWDDragAndDrop sortableList: html div zone: 'p1') with: [
         (HWDDragAndDrop sortItem: (HWDDragAndDrop draggable: html listItem item: 't1') key: 't1')
             with: 'Title' ].

The onDrop block then receives the key of that entry as fourth argument, or nil for the end.
Blocks with three arguments keep working.

  sortableList:zone:          entries below each other (upper/lower half decides)
  sortableGrid:zone:accepts:  entries side by side in rows (left/right half decides)
  sortItem:key:               turns an element into an entry that can be dropped BEFORE

The sorting itself happens on the server: the model reorders and the application re-renders.

KINDS
Within a group, the kind decides what may go where. It defaults to 'item'. This way you can,
for example, drag titles into a playlist and also reorder the playlists themselves
(draggable:item:kind: and sortableGrid:zone:accepts:). Zones may be nested.

GROUPS
A zone only accepts elements of the same group. Text or files dragged in from other programs
are ignored.

IMPORTANT
- item and zone come from the browser and are NOT trustworthy: always check them against your
  model in the onDrop block.
- draggable: and dropZone: only set data attributes, no callbacks. They therefore also work in
  HTML that an HWDPusher sends without a request.
- The hidden form carries callbacks. A push may only replace elements INSIDE renderOn:with:,
  never the whole area.
- draggable: and the zone methods set data-action. So an element cannot be both a zone and
  draggable, and cannot carry another Stimulus action; wrap it or nest an element instead.
  To reorder a whole box, make only its heading draggable and mark the box with sortItem:.
- HTML5 drag and drop cannot be operated with the keyboard. Where that is needed, the
  application has to offer buttons as well.

VARIABLES
  group   name of the group (letters, digits, hyphen)
  onDrop  block [ :item :zone :turboStreamBuilder :before | ], before is optional
  item    key of the dragged element, as last submitted
  zone    key of the zone, as last submitted
  before  key of the entry it was dropped before, as last submitted ('' = at the end)
"
Class {
	#name : 'HWDDragAndDrop',
	#superclass : 'Object',
	#instVars : [
		'group',
		'onDrop',
		'item',
		'zone',
		'before'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Core',
	#package : 'Seaside-Hotwire-DragAndDrop-Core'
}

{ #category : 'instance creation' }
HWDDragAndDrop class >> group: aString onDrop: aThreeArgumentBlock [
	"A new drag and drop area. The block receives the item key, the zone key, a
	 WATurboStreamBuilder for the answer to the dropping window and, if it takes a fourth
	 argument, the key of the entry the item was dropped before."

	^ self new
		  setGroup: aString onDrop: aThreeArgumentBlock;
		  yourself
]

{ #category : 'markup' }
HWDDragAndDrop class >> draggable: aBrush item: aString [
	"Make the element of aBrush draggable; aString is its key. Answer aBrush so that
	 you can continue with with:."

	^ self draggable: aBrush item: aString kind: 'item'
]

{ #category : 'markup' }
HWDDragAndDrop class >> dropZone: aBrush zone: aString [
	"Make the element of aBrush a drop zone with the key aString. Answer aBrush."

	^ self dropZone: aBrush zone: aString accepts: 'item'
]

{ #category : 'setup' }
HWDDragAndDrop class >> configure: aWAApplication [
	"Enable Turbo Streams for the application and set HWDSession as session class.
	 Without the two continuation classes Seaside always answers with the whole page."

	aWAApplication
		preferenceAt: #actionPhaseContinuationClass put: WATurboCallbackProcessingActionContinuation;
		preferenceAt: #renderPhaseContinuationClass put: WATurboRenderPhaseContinuation;
		preferenceAt: #sessionClass put: HWDSession
]

{ #category : 'setup' }
HWDDragAndDrop class >> updateRoot: aRoot [
	"Add the stylesheet and the Stimulus controllers to the page head. Turbo itself is added
	 by WATurboRenderPhaseContinuation."

	aRoot stylesheet url: HWDFileLibrary / #dndCss.
	aRoot javascript
		type: 'module';
		url: HWDFileLibrary / #dndControllerJs
]

{ #category : 'initialization' }
HWDDragAndDrop >> setGroup: aString onDrop: aThreeArgumentBlock [

	group := aString.
	onDrop := aThreeArgumentBlock
]

{ #category : 'rendering' }
HWDDragAndDrop >> renderOn: html with: aBlock [
	"Render the area: the content of aBlock, followed by the hidden form."

	html div
		class: 'hwd';
		stimulusController: 'hwd';
		dataAttributeAt: 'hwd-group-value' put: group;
		with: [
			aBlock value.
			self renderFormOn: html ]
]

{ #category : 'rendering' }
HWDDragAndDrop >> renderFormOn: html [
	"The form the controller fills in. The field callbacks run before the button callback,
	 so item, zone and before are already set there."

	html form
		attributeAt: 'hidden' put: 'hidden';
		stimulusTarget: 'form' inController: 'hwd';
		with: [
			html hiddenInput
				stimulusTarget: 'item' inController: 'hwd';
				value: '';
				callback: [ :value | item := value ].
			html hiddenInput
				stimulusTarget: 'zone' inController: 'hwd';
				value: '';
				callback: [ :value | zone := value ].
			html hiddenInput
				stimulusTarget: 'before' inController: 'hwd';
				value: '';
				callback: [ :value | before := value ].
			html submitButton
				stimulusTarget: 'submit' inController: 'hwd';
				turboStreamCallback: [ :ts | self performDropOn: ts ];
				with: 'Drop' ]
]

{ #category : 'actions' }
HWDDragAndDrop >> performDropOn: aTurboStreamBuilder [
	"Evaluate the onDrop block with the submitted keys. An empty before becomes nil."

	onDrop
		cull: item
		cull: zone
		cull: aTurboStreamBuilder
		cull: ((before isNil or: [ before isEmpty ]) ifTrue: [ nil ] ifFalse: [ before ])
]

{ #category : 'markup' }
HWDDragAndDrop class >> draggable: aBrush item: aString kind: aKind [
	"Like draggable:item:, but only zones accepting aKind react to the element."

	aBrush attributeAt: 'draggable' put: 'true'.
	aBrush dataAttributeAt: 'action' put: 'dragstart->hwd#start dragend->hwd#end'.
	aBrush dataAttributeAt: 'hwd-item-param' put: aString.
	aBrush dataAttributeAt: 'hwd-kind-param' put: aKind.
	^ aBrush
]

{ #category : 'markup' }
HWDDragAndDrop class >> dropZone: aBrush zone: aString accepts: aKind [
	"Like dropZone:zone:, but for elements of kind aKind."

	aBrush dataAttributeAt: 'action' put: 'dragenter->hwd#over dragover->hwd#over dragleave->hwd#leave drop->hwd#drop'.
	aBrush dataAttributeAt: 'hwd-zone-param' put: aString.
	aBrush dataAttributeAt: 'hwd-accepts-param' put: aKind.
	^ aBrush
]

{ #category : 'markup' }
HWDDragAndDrop class >> sortableList: aBrush zone: aString [
	"A drop zone whose entries (sortItem:key:) are stacked below each other."

	(self dropZone: aBrush zone: aString) dataAttributeAt: 'hwd-layout-param' put: 'list'.
	^ aBrush
]

{ #category : 'markup' }
HWDDragAndDrop class >> sortableGrid: aBrush zone: aString accepts: aKind [
	"A drop zone whose entries of kind aKind are laid out side by side in rows. If a narrow
	 window leaves only one column, the upper/lower half decides, as with sortableList:."

	(self dropZone: aBrush zone: aString accepts: aKind) dataAttributeAt: 'hwd-layout-param' put: 'grid'.
	^ aBrush
]

{ #category : 'markup' }
HWDDragAndDrop class >> sortItem: aBrush key: aString [
	"Mark an entry of a sortable zone. Answer aBrush."

	^ self sortItem: aBrush key: aString kind: 'item'
]

{ #category : 'markup' }
HWDDragAndDrop class >> sortItem: aBrush key: aString kind: aKind [
	"Mark an entry of kind aKind. A dropped element can be placed BEFORE it."

	aBrush dataAttributeAt: 'hwd-sort-key' put: aString.
	aBrush dataAttributeAt: 'hwd-sort-kind' put: aKind.
	^ aBrush
]
