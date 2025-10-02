process KNOWN_SITES_INDEXING {
publishDir "${params.outdir}/indexes", mode: 'copy'
container 'quay.io/biocontainers/bcftools:1.22--h3a4d415_1'

input:
path snps
path indels

output:
tuple path(snps), path(indels), path("${snps}.tbi"), path("${indels}.tbi")

script:
"""
tabix -p vcf ${snps}
tabix -p vcf ${indels}

"""

}