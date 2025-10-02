process VALUABLE_VARIANTS {
publishDir "${params.outdir}/final_results", mode: 'copy'
container 'ubuntu:22.04'

input:
path annovar_txt

output:
path "prominent_variants_report.txt"

script:
"""
awk '
BEGIN {
    FS="\\t"; 
    OFS="\\t";
    
    print "Chr", "Position", "Ref", "Alt", "Gene", "Effect", "Pop_Freq", "ClinVar_Significance";
} 
NR > 1 {
    
    is_exonic = (\$6 == "exonic");
    is_high_impact = (\$9 == "stopgain" || \$9 ~ /frameshift/);
    is_rare = (\$12 < 0.01 || \$12 == ".");
    is_pathogenic = (\$48 ~ /Pathogenic/);

    
    if ( is_exonic && is_high_impact && is_rare || is_pathogenic ) {
        print \$1, \$2, \$4, \$5, \$7, \$9, \$12, \$48;
    }
}' ${annovar_txt} > prominent_variants_report.txt


echo "\\n---" >> prominent_variants_report.txt
echo "NOTE: These are possible variants of interest, adjust the filters based on your requirements." >> prominent_variants_report.txt

"""


}