process DENOVO_VARIANTS {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/bcftools:1.22--h3a4d415_1'

input:
path trio_final_pass_vcf
path trio_final_pass_vcf_tbi

output:
path "trio.denovo_candidates.vcf"

script:
"""
bcftools view -i 'GT[0]="het" && GT[1]="hom" && GT[2]="hom"' ${trio_final_pass_vcf} > trio.denovo_candidates.vcf

"""


}