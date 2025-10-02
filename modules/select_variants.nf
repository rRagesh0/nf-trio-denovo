process SELECT_VARIANTS {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
path trio_raw_vcf
path trio_raw_vcf_tbi

output:
path "trio.raw.snps.vcf.gz"
path "trio.raw.snps.vcf.gz.tbi"
path "trio.raw.indels.vcf.gz"
path "trio.raw.indels.vcf.gz.tbi"

script:
"""
gatk SelectVariants -V ${trio_raw_vcf} --select-type-to-include SNP -O "trio.raw.snps.vcf.gz"
gatk SelectVariants -V ${trio_raw_vcf} --select-type-to-include INDEL -O "trio.raw.indels.vcf.gz"

"""

}