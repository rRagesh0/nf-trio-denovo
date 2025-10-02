process FASTP {
publishDir "${params.outdir}/fastp", mode: 'copy'
container 'quay.io/biocontainers/fastp:1.0.1--heae3180_0'

input:
tuple val(sample_id), path(reads)

output:
tuple val(sample_id), path("${sample_id}_1.trimmed.fastq.gz"), path("${sample_id}_2.trimmed.fastq.gz"),path("${sample_id}.fastp.html"),
path("${sample_id}.fastp.json")

script:

"""
fastp \\
    -i ${reads[0]} \\
    -I ${reads[1]} \\
    -o ${sample_id}_1.trimmed.fastq.gz \\
    -O ${sample_id}_2.trimmed.fastq.gz \\
    --detect_adapter_for_pe \\
    -h ${sample_id}.fastp.html \\
    -j ${sample_id}.fastp.json

"""

}