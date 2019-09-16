#!/bin/bash

pandoc Java.md \
  --from=markdown_github \
  --output=Java.pdf \
  --table-of-contents \
  --variable=geometry:margin=0.5in \
  --variable=course:"Critical Systems Integration Laboratory" \
  --variable=title:"Parallel Programming in Java" \
  --variable=documentclass:report \
  --template=template.latex \
  --variable=numbersections
