#!/bin/bash

for f in *.tex; do
  echo $f
  echo ========================================
  xelatex -shell-escape -interaction=batchmode $f
done
