process BASE_RECALIBRATION {
publishDir "${params.outdir}/base_recal", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
tuple path(fasta), path(fai), path(dict), path(amb), path(ann), path(bwt), path(pac), path(sa), val(sample_id), path(dedup_bam)
tuple path(snps), path(indels), path(snps_index), path(indels_index)

output:
tuple val(sample_id), path("${sample_id}.recal.table")

script:
"""
gatk BaseRecalibrator -R ${fasta} -I ${dedup_bam} --known-sites ${snps} --known-sites ${indels} -O ${sample_id}.recal.table

"""


}
