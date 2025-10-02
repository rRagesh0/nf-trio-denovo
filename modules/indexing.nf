process INDEXING {
publishDir "${params.outdir}/indexes", mode: 'copy'
container 'nfcore/sarek:latest'

input:
path fasta

output:
tuple path(fasta), path("*.fai"), path("*.dict"), path("*.amb"), path("*.ann"), path("*.bwt"), path("*.pac"), path("*.sa")

script:
"""
bwa index ${fasta}
samtools faidx ${fasta}
gatk CreateSequenceDictionary -R ${fasta}

"""

}