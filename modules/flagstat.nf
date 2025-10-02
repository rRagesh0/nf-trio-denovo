process FLAGSTAT {
publishDir "${params.outdir}/qc", mode:'copy'
container 'quay.io/biocontainers/samtools:1.22.1--h96c455f_0'

input:
tuple val(sample_id), path(sorted_bam)

output:
tuple val(sample_id), path("${sample_id}.flagstat.txt")

script:
"""
samtools flagstat ${sorted_bam} > ${sample_id}.flagstat.txt

"""


}