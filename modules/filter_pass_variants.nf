process FILTER_PASS_VARIANTS {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
path trio_filtered_merged_vcf
path trio_filtered_merged_vcf_tbi

output:
path "trio.final.pass.vcf.gz"
path "trio.final.pass.vcf.gz.tbi"

script:
"""
gatk SelectVariants -V ${trio_filtered_merged_vcf} --exclude-filtered -O trio.final.pass.vcf.gz

"""


}