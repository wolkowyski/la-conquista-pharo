"
Pruebas del jugador: tiempo inicial y la ventaja del duelo número 10.
"
Class {
	#name : #JugadorTest,
	#superclass : #TestCase,
	#category : #'A-TRABAJOPARADIGMAS-Tests'
}

{ #category : #tests }
JugadorTest >> testExtraDuelAllowsThreeMistakes [

	| jugador |
	jugador := Jugador new darid: 1.
	self deny: jugador tieneDueloExtra.
	jugador activarDueloExtra.
	3 timesRepeat: [ 
		self assert: jugador tieneDueloExtra.
		jugador reducirDueloExtra ].
	self deny: jugador tieneDueloExtra
]

{ #category : #tests }
JugadorTest >> testNewPlayerIsPlayingWith45Seconds [

	| jugador |
	jugador := Jugador new darid: 7.
	self assert: jugador idjugador equals: 7.
	self assert: jugador estado equals: 'JUGANDO'.
	self assert: jugador tiempoRestante equals: 45.
	self assert: jugador territorio isEmpty
]
