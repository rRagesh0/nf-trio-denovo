process BWA_ALIGN {
maxForks 1
publishDir "${params.outdir}/aligned", mode:'copy'
container 'nfcore/sarek:latest'

input:
tuple path(fasta), path(fai), path(dict), path(amb), path(ann), path(bwt), path(pac), path(sa), val(sample_id), path(reads)

output:
tuple val(sample_id), path("${sample_id}.sorted.bam")

script:

def rg_string = "@RG\\tID:${sample_id}\\tSM:${sample_id}\\tPL:ILLUMINA\\tLB:Lib1\\tPU:Unit1"
"""

bwa mem -M -R "${rg_string}" ${fasta} ${reads[0]} ${reads[1]} | \\
samtools sort -o ${sample_id}.sorted.bam -

"""

}