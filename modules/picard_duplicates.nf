process PICARD_DUPLICATES {
publishDir "${params.outdir}/dedup", mode:'copy', pattern: '*.dedup.bam'
publishDir "${params.outdir}/qc", mode:'copy', pattern: '*.dup_metrics.txt'
container 'quay.io/biocontainers/picard:3.4.0--hdfd78af_0'

input:
tuple val(sample_id), path(sorted_bam)

output:
tuple val(sample_id), path("${sample_id}.dedup.bam"), path("${sample_id}.dup_metrics.txt")

script:
"""
picard MarkDuplicates I=${sorted_bam} O=${sample_id}.dedup.bam \\
M=${sample_id}.dup_metrics.txt CREATE_INDEX=true \\
VALIDATION_STRINGENCY=SILENT

"""

}