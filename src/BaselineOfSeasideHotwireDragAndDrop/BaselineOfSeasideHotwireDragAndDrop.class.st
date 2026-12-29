"
I describe how to load Seaside-Hotwire-DragAndDrop with Metacello.

     Metacello new
         baseline: 'SeasideHotwireDragAndDrop';
         repository: 'github://allesbestens/Seaside-Hotwire-DragAndDrop:main/src';
         load.

I load the required parts of Seaside 3.6.0 (Core, Zinc, Hotwired, WebSocket) first.

GROUPS
  Core      the library only
  Tests     the library and its tests
  Showcase  the library, the demo (German user interface) and the tests of the demo
  Goodie    an extra Hotwire and WebSocket showcase (German), only for looking around;
            drag and drop does not need it
  default   Core, Tests and Showcase (without Goodie)
"
Class {
	#name : 'BaselineOfSeasideHotwireDragAndDrop',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSeasideHotwireDragAndDrop',
	#package : 'BaselineOfSeasideHotwireDragAndDrop'
}

{ #category : 'baselines' }
BaselineOfSeasideHotwireDragAndDrop >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec baseline: 'Seaside3' with: [
			spec
				repository: 'github://SeasideSt/Seaside:v3.6.0/repository';
				loads: #( 'Core' 'Zinc' 'Hotwired' 'WebSocket' ) ].
		spec
			package: 'Seaside-Hotwire-DragAndDrop-Core' with: [ spec requires: #( 'Seaside3' ) ];
			package: 'Seaside-Hotwire-DragAndDrop-Tests' with: [ spec requires: #( 'Seaside-Hotwire-DragAndDrop-Core' ) ];
			package: 'Seaside-Hotwire-DragAndDrop-Showcase' with: [ spec requires: #( 'Seaside-Hotwire-DragAndDrop-Core' ) ];
			package: 'Seaside-Hotwire-DragAndDrop-Showcase-Tests' with: [ spec requires: #( 'Seaside-Hotwire-DragAndDrop-Showcase' ) ];
			package: 'Seaside-Hotwire-Showcase' with: [ spec requires: #( 'Seaside3' ) ].
		spec
			group: 'Core' with: #( 'Seaside-Hotwire-DragAndDrop-Core' );
			group: 'Tests' with: #( 'Seaside-Hotwire-DragAndDrop-Tests' );
			group: 'Showcase' with: #( 'Seaside-Hotwire-DragAndDrop-Showcase' 'Seaside-Hotwire-DragAndDrop-Showcase-Tests' );
			group: 'Goodie' with: #( 'Seaside-Hotwire-Showcase' );
			group: 'default' with: #( 'Core' 'Tests' 'Showcase' ) ]
]
