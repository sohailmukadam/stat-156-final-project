OVERLEAF: ORIGINAL BIOSTATISTICS LAYOUT

1. Open your existing Biostatistics template project, or open:
   https://www.overleaf.com/latex/templates/template-for-biostatistics-journal/fggrvggtkxmg
   and choose Open as Template.
2. Unzip stat156_overleaf_bio.zip on your computer.
3. Upload the extracted files into that Overleaf project, replacing samplebibtex.tex and refs.bib.
4. Keep the original bio.cls and biorefs.bst files. They are required and are supplied by the template, not by this replacement archive.
5. Set samplebibtex.tex as the Main document if necessary. Use pdfLaTeX and recompile.

The paper uses the exact document class, author block, running-header commands,
abstract format, table-caption commands, and bibliography style from your supplied layout.
The headings cover Introduction, Data, Methods, Results, Discussion, Software,
Supplementary Material, Acknowledgments, references, and appendices.

The old simulation and genetics headings were replaced with the actual NHANES
analyses. No studies or results were added to fill those unrelated headings.
All tables and code are inside samplebibtex.tex. Keep balance.pdf, grid.pdf,
and refs.bib in the same folder. results_48.csv is included for reference.

The official bio.cls and biorefs.bst are not installed in the local workspace,
so the exact journal-class compilation could not be checked here. This package
is intended for the original Overleaf template, not a new blank project.
