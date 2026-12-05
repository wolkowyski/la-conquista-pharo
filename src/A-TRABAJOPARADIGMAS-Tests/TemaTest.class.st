"
Pruebas de los bancos de preguntas de temas/: los 16 temas que usa el tablero se cargan
y cada pregunta tiene 4 opciones y una respuesta correcta entre 1 y 4.
"
Class {
	#name : #TemaTest,
	#superclass : #TestCase,
	#category : #'A-TRABAJOPARADIGMAS-Tests'
}

{ #category : #helpers }
TemaTest >> cargar: numero [

	^ Tema new
		  cargarPreguntasDesdeArchivo: 'tema' , numero printString , '.txt';
		  yourself
]

{ #category : #tests }
TemaTest >> testEveryQuestionHasFourOptionsAndAValidAnswer [

	1 to: 16 do: [ :numero | 
		| tema |
		tema := self cargar: numero.
		self deny: tema nombre isEmpty.
		self assert: tema preguntas size >= 19.
		tema preguntas do: [ :pregunta | 
			self deny: pregunta enunciado isEmpty.
			self assert: pregunta opciones size equals: 4.
			self assert: (pregunta correcta between: 1 and: 4) ] ]
]

{ #category : #tests }
TemaTest >> testFirstLineIsTheThemeName [

	| tema |
	tema := self cargar: 1.
	self assert: tema nombre equals: 'Matemáticas'.
	self assert: tema preguntas first enunciado equals: '¿Cuál es el resultado de 5 + 7?'.
	self assert: (tema preguntas first opciones at: tema preguntas first correcta) equals: '12'
]
