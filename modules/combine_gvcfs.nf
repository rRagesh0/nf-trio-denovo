process COMBINE_GVCFS {
publishDir "${params.outdir}/variant_calling", mode: 'copy'
container 'quay.io/biocontainers/gatk4:4.6.2.0--py310hdfd78af_0'

input:
val(gvcf_list)
tuple path(fasta), path(fai), path(dict)

output:
path "combined.g.vcf.gz"
path "combined.g.vcf.gz.tbi"

script:
def grouped_list = gvcf_list.collate(3)
def v_options = grouped_list.collect {sample_id, gvcf, tbi -> "-V ${gvcf}" }.join(' ')

"""
gatk CombineGVCFs -R ${fasta} ${v_options} -O combined.g.vcf.gz

"""


}