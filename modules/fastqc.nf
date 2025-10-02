process FASTQC {
publishDir "${params.outdir}/fastqc", mode: 'copy'
container 'quay.io/biocontainers/fastqc:0.12.1--hdfd78af_0'

input:
tuple val(sample_id), path(reads)

output:
tuple path("*.zip"), path("*.html")

script:
"""
fastqc ${reads.join(' ')}

"""

}