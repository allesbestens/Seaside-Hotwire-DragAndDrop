"
Tests for the model of the demo (HWDStore): adding, moving, removing, sorting, tasks, new
playlists and the handling of invalid keys coming from the browser.
"
Class {
	#name : 'HWDStoreTest',
	#superclass : 'TestCase',
	#instVars : [
		'store'
	],
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase-Tests',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase-Tests'
}

{ #category : 'running' }
HWDStoreTest >> setUp [

	super setUp.
	store := HWDStore new
]

{ #category : 'tests' }
HWDStoreTest >> testDropTrackOnPlaylist [

	self assert: (store drop: 't1' on: 'p1') notNil.
	self assert: (store playlistAt: 'p1') trackKeys asArray equals: #( 't1' ).
	self assert: store log size equals: 1
]

{ #category : 'tests' }
HWDStoreTest >> testDuplicateIsRejected [

	store drop: 't1' on: 'p1'.
	store drop: 't1' on: 'p1'.
	self assert: (store playlistAt: 'p1') trackKeys size equals: 1.
	self assert: store log size equals: 1
]

{ #category : 'tests' }
HWDStoreTest >> testMoveAndRemoveEntry [

	store drop: 't2' on: 'p1'.
	store drop: 'p1:t2' on: 'p2'.
	self assert: (store playlistAt: 'p1') trackKeys isEmpty.
	self assert: (store playlistAt: 'p2') trackKeys asArray equals: #( 't2' ).
	store drop: 'p2:t2' on: 'trash'.
	self assert: (store playlistAt: 'p2') trackKeys isEmpty
]

{ #category : 'tests' }
HWDStoreTest >> testDropOnOwnPlaylistChangesNothing [

	store drop: 't2' on: 'p1'.
	self assert: (store drop: 'p1:t2' on: 'p1') isNil.
	self assert: (store playlistAt: 'p1') trackKeys asArray equals: #( 't2' )
]

{ #category : 'tests' }
HWDStoreTest >> testForgedKeysChangeNothing [

	#( #( nil 'p1' ) #( '' 'p1' ) #( 't99' 'p1' ) #( 't1' 'p99' ) #( 't1' nil )
	   #( 'p1:t1' 'p2' ) #( 'p9:t1' 'p2' ) #( 'a:b:c' 'p1' ) ) do: [ :each |
		self assert: (store drop: each first on: each second) isNil ].
	self assert: (store playlists allSatisfy: [ :each | each trackKeys isEmpty ]).
	self assert: store log isEmpty
]

{ #category : 'tests' }
HWDStoreTest >> testMoveTask [

	self assert: (store moveTask: 'a4' to: 'done') notNil.
	self assert: ((store tasksIn: 'done') anySatisfy: [ :each | each key = 'a4' ]).
	self assert: (store moveTask: 'a4' to: 'done') isNil.
	self assert: (store moveTask: 'a4' to: 'nowhere') isNil
]

{ #category : 'tests' }
HWDStoreTest >> testAddPlaylist [

	self assert: (store addPlaylist: '   ') isNil.
	self assert: (store addPlaylist: '  Evening  ') notNil.
	self assert: store playlists last name equals: 'Evening'.
	20 timesRepeat: [ store addPlaylist: 'x' ].
	self assert: store playlists size equals: 12
]

{ #category : 'tests' }
HWDStoreTest >> testSortWithinPlaylist [

	#( 't1' 't2' 't3' ) do: [ :each | store drop: each on: 'p1' ].
	self assert: (store drop: 'p1:t3' on: 'p1' before: 'p1:t1') notNil.
	self assert: (store playlistAt: 'p1') trackKeys asArray equals: #( 't3' 't1' 't2' ).
	store drop: 'p1:t3' on: 'p1' before: nil.
	self assert: (store playlistAt: 'p1') trackKeys asArray equals: #( 't1' 't2' 't3' )
]

{ #category : 'tests' }
HWDStoreTest >> testSortWithoutEffectIsSilent [

	#( 't1' 't2' ) do: [ :each | store drop: each on: 'p1' ].
	self assert: (store drop: 'p1:t1' on: 'p1' before: 'p1:t1') isNil.
	self assert: (store drop: 'p1:t1' on: 'p1' before: 'p1:t2') isNil.
	self assert: (store drop: 'p1:t2' on: 'p1' before: nil) isNil.
	self assert: store log size equals: 2
]

{ #category : 'tests' }
HWDStoreTest >> testInsertAtPosition [

	#( 't1' 't2' ) do: [ :each | store drop: each on: 'p1' ].
	store drop: 't3' on: 'p1' before: 'p1:t2'.
	self assert: (store playlistAt: 'p1') trackKeys asArray equals: #( 't1' 't3' 't2' ).
	store drop: 't4' on: 'p2'.
	store drop: 'p2:t4' on: 'p1' before: 'p1:t1'.
	self assert: (store playlistAt: 'p1') trackKeys asArray equals: #( 't4' 't1' 't3' 't2' ).
	self assert: (store playlistAt: 'p2') trackKeys isEmpty
]

{ #category : 'tests' }
HWDStoreTest >> testUnknownSuccessorAppends [

	store drop: 't1' on: 'p1'.
	store drop: 't2' on: 'p1' before: 'p1:t99'.
	store drop: 't3' on: 'p1' before: 'nonsense'.
	self assert: (store playlistAt: 'p1') trackKeys asArray equals: #( 't1' 't2' 't3' )
]

{ #category : 'tests' }
HWDStoreTest >> testMovePlaylist [

	self assert: (store movePlaylist: 'p2' before: 'p1') notNil.
	self assert: (store playlists collect: [ :each | each key ]) asArray equals: #( 'p2' 'p1' ).
	store movePlaylist: 'p2' before: nil.
	self assert: (store playlists collect: [ :each | each key ]) asArray equals: #( 'p1' 'p2' ).
	self assert: (store movePlaylist: 'p2' before: nil) isNil.
	self assert: (store movePlaylist: 'p1' before: 'p1') isNil.
	self assert: (store movePlaylist: 'p1' before: 'p2') isNil.
	self assert: (store movePlaylist: 'p9' before: 'p1') isNil.
	self assert: (store movePlaylist: nil before: nil) isNil
]
