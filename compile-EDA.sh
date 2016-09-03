#!/bin/bash

pandoc EDA.md \
  --from=markdown_github \
  --output=EDA.pdf \
  --table-of-contents \
  --variable=geometry:margin=0.5in \
  --variable=course:"Critical Systems Integration Laboratory" \
  --variable=title:"Data Analysis Techniques for Benchmark Evaluation" \
  --variable=documentclass:report \
  --template=template.latex \
  --variable=numbersections \
  --variable=author:"\'Agnes Sal\'anki" \
  --variable=documentclass:article
