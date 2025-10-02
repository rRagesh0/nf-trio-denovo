process ANNOVAR_CONVERT {
publishDir "${params.outdir}/annotated_variants", mode: 'copy'
container 'quay.io/biocontainers/perl:5.32'

input:
path trio_denovo_vcf

output:
path "trio.denovo.candidates.avinput"

script:
"""
perl /opt/annovar/convert2annovar.pl -format vcf4 -includeinfo ${trio_denovo_vcf} > trio.denovo.candidates.avinput

"""


}