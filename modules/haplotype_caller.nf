process HAPLOTYPE_CALLER {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
tuple path(fasta), path(fai), path(dict), val(sample_id), path(recal_bam), path(bai)

output:
tuple val(sample_id), path("${sample_id}.g.vcf.gz"), path("${sample_id}.g.vcf.gz.tbi")

script:
"""
gatk HaplotypeCaller -R ${fasta} -I ${recal_bam} -O ${sample_id}.g.vcf.gz -ERC GVCF

"""


}