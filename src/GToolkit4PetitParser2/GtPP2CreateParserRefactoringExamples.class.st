Class {
	#name : #GtPP2CreateParserRefactoringExamples,
	#superclass : #Object,
	#category : #'GToolkit4PetitParser2-Examples'
}

{ #category : #'as yet unclassified' }
GtPP2CreateParserRefactoringExamples >> failInvalidClassName [
	<gtExample>
	| refactoring |
	refactoring := GtPP2CreateParserRefactoring
			model: GtRBNamespace new
			className: #'New ParserClass'
			category: self class category
			source: 'number := #digit asPParser plus.
expr := (number , ''+'' asPParser , number) / number'.
	[ refactoring primitiveExecute ]
		on: RBRefactoringError
		do: [ :ex | ^ ex copy freeze ].
	self error: 'Refactoring did not throw an error'
]

{ #category : #'as yet unclassified' }
GtPP2CreateParserRefactoringExamples >> failNotAParser [
	<gtExample>
	| refactoring |
	refactoring := GtPP2CreateParserRefactoring
			model: GtRBNamespace new
			className: #NewParserClass
			category: self class category
			source: 'parser parse: ''3 + 4'''.
	[ refactoring primitiveExecute ]
		on: RBRefactoringError
		do: [ :ex | ^ ex copy freeze ].
	self error: 'Refactoring did not throw an error'
]

{ #category : #'as yet unclassified' }
GtPP2CreateParserRefactoringExamples >> simpleParser [
	<gtExample>
	| refactoring model cls |
	model := GtRBNamespace new.
	refactoring := GtPP2CreateParserRefactoring
			model: model
			className: #NewParserClass
			category: self class category
			source: 'number := #digit asPParser plus.
expr := (number , ''+'' asPParser , number) / number'.
	refactoring primitiveExecute.
	cls := model classNamed: #NewParserClass.
	self
		assert: (cls sourceCodeFor: #number)
		equals: 'number
	^ #digit asPParser plus'.
	self
		assert: (cls sourceCodeFor: #expr)
		equals: 'expr
	^ (number , ''+'' asPParser , number) / number'.
	^ model
]

{ #category : #examples }
GtPP2CreateParserRefactoringExamples >> simpleParserInTaggedPackage [
	<gtExample>
	| model refactoring packageName parser |
	model := GtRBNamespace new.
	packageName := self class package name , '-PlacementPreview-'
			, UUID new asString.
	refactoring := GtPP2CreateParserRefactoring
			model: model
			className: #GtPlacementPreviewParser
			package: packageName
			tag: 'Placement-Tag'
			source: 'number := #digit asPParser plus.
expr := (number , ''+'' asPParser , number) / number'.
	refactoring primitiveExecute.
	parser := model classNamed: #GtPlacementPreviewParser.
	self assert: parser packageName asString equals: packageName.
	self assert: parser tagName equals: 'Placement-Tag'.
	self assert: (parser directlyDefinesMethod: #number).
	self assert: parser instanceVariableNames asArray equals: #('number' 'expr').
	self
		assert: (model changes changes
				anySatisfy: [ :change | 
					(change isKindOf: GtRBAddClassChange)
						and: [ change changeClassName = parser name ] ]).
	^ parser
]
