all:
	scribble --latex example.scrbl
	pdflatex -interaction=nonstopmode example.tex
