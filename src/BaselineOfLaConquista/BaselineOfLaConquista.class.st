Class {
	#name : #BaselineOfLaConquista,
	#superclass : #BaselineOf,
	#category : #BaselineOfLaConquista
}

{ #category : #baselines }
BaselineOfLaConquista >> baseline: spec [
	<baseline>
	spec for: #common do: [ 
		spec
			package: 'A-TRABAJOPARADIGMAS';
			package: 'A-TRABAJOPARADIGMAS-Tests' with: [ spec requires: #( 'A-TRABAJOPARADIGMAS' ) ] ]
]
