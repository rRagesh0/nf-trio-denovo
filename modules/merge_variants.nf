process MERGE_VARIANTS {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
path trio_filtered_snp_vcf
path trio_filtered_snp_vcf_tbi
path trio_filtered_indel_vcf
path trio_filtered_indel_vcf_tbi

output:
path "trio.filtered.merged.vcf.gz"
path "trio.filtered.merged.vcf.gz.tbi"

script:
"""

gatk MergeVcfs -I ${trio_filtered_snp_vcf} -I ${trio_filtered_indel_vcf} -O trio.filtered.merged.vcf.gz

"""

}