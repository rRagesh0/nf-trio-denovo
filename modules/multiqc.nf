process MULTIQC {
publishDir "${params.outdir}/qc", mode: 'copy'
container 'quay.io/biocontainers/multiqc:1.30--pyhdfd78af_1'

input:
path(fastqc_results)

output:
path("multiqc_report.html")

script:
"""
multiqc .

"""

}