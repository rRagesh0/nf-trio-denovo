process ANNOVAR_ANNOTATE {
publishDir "${params.outdir}/annotated_variants", mode: 'copy'
container 'quay.io/biocontainers/perl:5.32'

input:
path trio_denovo_avinput

output:
path "trio.denovo_candidates.hg38_multianno.txt"

script:
"""
perl /opt/annovar/table_annovar.pl ${trio_denovo_avinput} /opt/annovar/humandb/ \\
-buildver hg38 -out trio.denovo_candidates -remove \\
-protocol refGene,gnomad211_exome,gnomad30_genome,clinvar_20250721,dbnsfp42a \\
-operation g,f,f,f,f -nastring . -polish -otherinfo

"""


}