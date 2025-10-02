process APPLY_BQSR {
publishDir "${params.outdir}/base_recal", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
tuple path(fasta), path(fai), path(dict), path(amb), path(ann), path(bwt), path(pac), path(sa), val(sample_id), path(dedup_bam), path(recal_table)

output:
tuple val(sample_id), path("${sample_id}.recal.bam")

script:
"""
gatk ApplyBQSR -R ${fasta} -I ${dedup_bam} --bqsr-recal-file ${recal_table} -O ${sample_id}.recal.bam

"""


}