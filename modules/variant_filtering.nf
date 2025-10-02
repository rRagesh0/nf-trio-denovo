process VARIANT_FILTERING {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
path trio_raw_snp_vcf
path trio_raw_snp_vcf_tbi
path trio_raw_indel_vcf
path trio_raw_indel_vcf_tbi

output:
path "trio.filtered.snps.vcf.gz"
path "trio.filtered.snps.vcf.gz.tbi"
path "trio.filtered.indels.vcf.gz"
path "trio.filtered.indels.vcf.gz.tbi"

script:
"""
gatk VariantFiltration \\
    -V ${trio_raw_snp_vcf} \\
    --filter-name "QD_lt2" --filter-expression "QD < 2.0" \\
    --filter-name "FS_gt60" --filter-expression "FS > 60.0" \\
    --filter-name "MQ_lt40" --filter-expression "MQ < 40.0" \\
    --filter-name "MQRankSum_lt-12.5" --filter-expression "MQRankSum < -12.5" \\
    --filter-name "ReadPosRankSum_lt-8.0" --filter-expression "ReadPosRankSum < -8.0" \\
    -O trio.filtered.snps.vcf.gz

gatk VariantFiltration \\
    -V ${trio_raw_indel_vcf} \\
    --filter-name "QD_lt2" --filter-expression "QD < 2.0" \\
    --filter-name "FS_gt200" --filter-expression "FS > 200.0" \\
    --filter-name "ReadPosRankSum_lt-20.0" --filter-expression "ReadPosRankSum < -20.0" \\
    -O trio.filtered.indels.vcf.gz
    

"""

}