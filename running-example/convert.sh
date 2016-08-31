#!/bin/bash

for f in *.tex; do
  echo $f
  echo ========================================
  pdflatex -shell-escape -interaction=batchmode $f
done
