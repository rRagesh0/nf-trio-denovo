process BAM_INDEXING {
publishDir "${params.outdir}/base_recal", mode: 'copy'
container 'quay.io/biocontainers/samtools:1.22.1--h96c455f_0'

input:
tuple val(sample_id), path(recal_bam)

output:
tuple val(sample_id), path(recal_bam), path("*.bai")

script:
"""
samtools index ${recal_bam}

"""

}