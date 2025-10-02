process FINAL_QC {
publishDir "${params.outdir}/multiqc_final_report", mode: 'copy'
container 'quay.io/biocontainers/multiqc:1.30--pyhdfd78af_1'

input:
path(qc_files)

output:
path "multiqc_report.html"
path "multiqc_data"

script:
"""
multiqc .

"""


}