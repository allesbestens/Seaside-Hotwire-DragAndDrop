"
Stimulus: kleines Verhalten direkt im Browser. Seaside liefert nur das HTML mit data-
Attributen (stimulusController:, stimulusTarget:inController:, stimulusAction:), die Logik
steht in HWShowcaseFiles>>showcaseJs. Es geht dabei nichts an den Server.
"
Class {
	#name : 'HWStimulusCard',
	#superclass : 'HWCard',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'accessing' }
HWStimulusCard >> cssClass [

	^ 'wide'
]

{ #category : 'accessing' }
HWStimulusCard >> explanation [

	^ 'Zeichenzähler und Farbmischer laufen ohne Server-Anfrage. turboPermanent sorgt dafür, dass Morphing deine Eingaben nicht zurücksetzt.'
]

{ #category : 'accessing' }
HWStimulusCard >> technique [

	^ 'Stimulus'
]

{ #category : 'accessing' }
HWStimulusCard >> title [

	^ 'Verhalten im Browser'
]

{ #category : 'rendering' }
HWStimulusCard >> renderBodyOn: html [

	html div
		id: 'hw-stimulus';
		turboPermanent;
		with: [
			self renderCharacterCounterOn: html.
			self renderColorMixerOn: html ]
]

{ #category : 'rendering' }
HWStimulusCard >> renderCharacterCounterOn: html [

	html div
		stimulusController: 'charcount';
		with: [
			html textArea
				placeholder: 'Tippe hier ...';
				attributeAt: 'maxlength' put: '140';
				stimulusTarget: 'input' inController: 'charcount';
				stimulusAction: 'input->charcount#update'.
			html div
				class: 'meter';
				with: [
					html div
						stimulusTarget: 'bar' inController: 'charcount';
						with: '' ].
			html div
				class: 'muted';
				stimulusTarget: 'output' inController: 'charcount';
				with: '0 / 140 Zeichen' ]
]

{ #category : 'rendering' }
HWStimulusCard >> renderColorMixerOn: html [

	html div
		class: 'mixer';
		stimulusController: 'mixer';
		with: [
			#( 'red' 'green' 'blue' ) with: #( '99' '102' '241' ) do: [ :channel :start |
				(html tag: 'input')
					attributeAt: 'type' put: 'range';
					attributeAt: 'min' put: '0';
					attributeAt: 'max' put: '255';
					attributeAt: 'value' put: start;
					attributeAt: 'aria-label' put: channel;
					stimulusTarget: channel inController: 'mixer';
					stimulusAction: 'input->mixer#mix' ].
			html div
				class: 'swatch';
				stimulusTarget: 'swatch' inController: 'mixer';
				with: '' ]
]
