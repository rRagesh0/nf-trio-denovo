process PICARD_QC_METRICS {
publishDir "${params.outdir}/qc", mode:'copy', pattern: '*.alignment_metrics.txt'
publishDir "${params.outdir}/qc", mode:'copy', pattern: '*.insert_metrics.txt'
publishDir "${params.outdir}/qc", mode:'copy', pattern: '*.insert_metrics.pdf'
container 'quay.io/biocontainers/picard:3.4.0--hdfd78af_0'

input:
tuple path(fasta), path(fai), path(dict), path(amb), path(ann), path(bwt), path(pac), path(sa), val(sample_id), path(dedup_bam)

output:
tuple val(sample_id), path("${sample_id}.alignment_metrics.txt"), path("${sample_id}.insert_metrics.txt"), path("${sample_id}.insert_metrics.pdf")

script:
"""
picard CollectAlignmentSummaryMetrics R=${fasta} I=${dedup_bam} O=${sample_id}.alignment_metrics.txt
picard CollectInsertSizeMetrics I=${dedup_bam} O=${sample_id}.insert_metrics.txt H=${sample_id}.insert_metrics.pdf M=0.5

"""

}