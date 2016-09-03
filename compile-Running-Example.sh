#!/bin/bash

pandoc Running-Example.md \
  --from=markdown_github \
  --output=Running-Example.pdf \
  --table-of-contents \
  --variable=geometry:margin=1.1in \
  --variable=course:"Critical Systems Integration Laboratory" \
  --variable=title:"Running Example" \
  --variable=documentclass:report \
  --template=template.latex \
  --variable=numbersections \
  --variable=author:"G\'abor Bergmann, G\'abor Sz\'arnyas" \
  --variable=documentclass:article \
  --latex-engine=xelatex
