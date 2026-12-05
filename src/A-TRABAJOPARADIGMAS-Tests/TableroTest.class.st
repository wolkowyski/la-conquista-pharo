"
Pruebas del tablero: reparto inicial, vecinos que se pueden desafiar y resultado de un duelo.
Necesitan la carpeta temas/ junto a la imagen, igual que el juego.
"
Class {
	#name : #TableroTest,
	#superclass : #TestCase,
	#instVars : [
		'tablero'
	],
	#category : #'A-TRABAJOPARADIGMAS-Tests'
}

{ #category : #helpers }
TableroTest >> jugadorEn: fila columna: columna [

	^ ((tablero grilla at: fila) at: columna) jugador
]

{ #category : #running }
TableroTest >> setUp [

	super setUp.
	tablero := Tablero new
]

{ #category : #tests }
TableroTest >> testCancelledOrInvalidInputIsNil [

	self assert: (tablero numeroIngresado: '2') equals: 2.
	self assert: (tablero numeroIngresado: ' 3 ') equals: 3.
	"Cancelar el diálogo devuelve nil: antes rompía el juego"
	self assert: (tablero numeroIngresado: nil) isNil.
	self assert: (tablero numeroIngresado: '') isNil.
	self assert: (tablero numeroIngresado: 'abc') isNil
]

{ #category : #tests }
TableroTest >> testCornerHasTwoNeighboursAndCentreFour [

	self assert: (tablero jugadoresCercanosPara: (self jugadorEn: 1 columna: 1)) size equals: 2.
	self assert: (tablero jugadoresCercanosPara: (self jugadorEn: 1 columna: 4)) size equals: 2.
	self assert: (tablero jugadoresCercanosPara: (self jugadorEn: 2 columna: 2)) size equals: 4.
	self assert: (tablero jugadoresCercanosPara: (self jugadorEn: 1 columna: 2)) size equals: 3
]

{ #category : #tests }
TableroTest >> testEverySquareBelongsToOnePlayer [

	tablero grilla do: [ :fila | 
		fila do: [ :casilla | 
			self assert: casilla jugador notNil.
			self assert: casilla jugador territorio asArray equals: { casilla } ] ]
]

{ #category : #tests }
TableroTest >> testNeighboursGrowWithTheTerritory [

	| ganador |
	ganador := self jugadorEn: 1 columna: 1.
	tablero realizarDueloEntre: ganador y: (self jugadorEn: 1 columna: 2).
	"Con (1,1) y (1,2) limita con (2,1), (2,2) y (1,3)"
	self
		assert: ((tablero jugadoresCercanosPara: ganador) collect: [ :jugador | jugador territorio first mostrar ]) asSet
		equals: { #(2 1). #(2 2). #(1 3) } asSet
]

{ #category : #tests }
TableroTest >> testSixteenPlayersWithDifferentThemes [

	self assert: tablero listaJugadores size equals: 16.
	self assert: (tablero listaJugadores collect: [ :jugador | jugador tema nombre ]) asSet size equals: 16.
	self assert: (tablero listaJugadores allSatisfy: [ :jugador | jugador tiempoRestante = 45 ])
]

{ #category : #tests }
TableroTest >> testWinnerTakesTheSquaresAndTheTheme [

	| ganador perdedor temaDelPerdedor casillaDelPerdedor |
	ganador := self jugadorEn: 1 columna: 1.
	perdedor := self jugadorEn: 1 columna: 2.
	temaDelPerdedor := perdedor tema.
	casillaDelPerdedor := (tablero grilla at: 1) at: 2.
	tablero realizarDueloEntre: ganador y: perdedor.
	self assert: ganador territorio size equals: 2.
	self assert: casillaDelPerdedor jugador identicalTo: ganador.
	self assert: ganador tema identicalTo: temaDelPerdedor.
	self assert: perdedor estado equals: 'ELIMINADO'.
	self assert: perdedor territorio isEmpty.
	self assert: tablero listaJugadores size equals: 15.
	self deny: (tablero listaJugadores includes: perdedor)
]
