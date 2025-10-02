process GENOTYPE_GVCFS {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
path combined_gvcf
path combined_gvcf_tbi
tuple path(fasta), path(fai), path(dict)

output:
path "trio.raw.vcf.gz"
path "trio.raw.vcf.gz.tbi"

script:
"""
gatk GenotypeGVCFs -R ${fasta} -V ${combined_gvcf} -O trio.raw.vcf.gz

"""


}