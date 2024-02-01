//module load java/openjdk-17.0.2
//note: this requires at least 16g ram, and was tested with 8 cores
annovar="${projectDir}/dependencies/annovar/table_annovar.pl"
db_loc="${projectDir}/dependencies/annovar/humandb/"

vardict="${projectDir}/dependencies/vardict-java-1.8.3-0/bin/vardict_java"

genome="/common/bioref/ensembl/ensembl_update_03_2023/main/Homo_sapiens-109/GRCh38.p13/seq/genome.fa"
params.ref = "/common/bioref/ensembl/ensembl_update_03_2023/main/Homo_sapiens-109/GRCh38.p13/bwa/genome"
amplicon_bedfile="/home/lniedern/chaco001/input/amplicon_coords_grc38.bed"
output_dir="/home/lniedern/shared/ampliseq_pipeline/out/"

process mapping {

    input:
      tuple val(sampleId), file(reads)
      //path reference
      
    output:
      path "${reads[0].baseName}.bam"
      
      script:
      """
      module load bwa/0.7.17
      bwa mem -t 2 "${params.ref}" "${reads[0]}" "${reads[1]}" > "${reads[0].baseName}.bam"
      """
}

process sorting_and_indexing {

    input:
        path inputbam
        
    output:
        path "${inputbam.baseName}_sorted.bam"
        
    script:
        """
        module load samtools/1.9
        samtools view -F 2572 -f 3 -h "${inputbam}" | \
        samtools sort -@ 2 -o "${inputbam.baseName}_sorted.bam"
        samtools index -@ 2 "${inputbam.baseName}_sorted.bam"
        """

}

process variant_calling {
    
    input:
        path inputbam
        
    output:
        path "${inputbam.baseName}.txt"
        
    script:
        """

        ${projectDir}/dependencies/vardict-java-1.8.3-0/bin/vardict_java --amplicon 24:0.9 \
        -f 0.3 \
        -r 10 \
        -b "${inputbam}" \
        -G ${genome} \
        ${amplicon_bedfile} > "${inputbam.baseName}.txt"
        """
}

process convert_vardict_txt_to_vcf {
    input:
        path inputtxt
    
    output:
        path "${inputtxt.baseName.replace('.fastq_sorted', '')}"
        
    script:
    """
    perl ${projectDir}/dependencies/vardict-java-1.8.3-0/bin/var2vcf_valid.pl "${inputtxt}" > "${inputtxt.baseName.replace('.fastq_sorted', '')}"

    """
}

process annotate_with_annovar {
    input:
        path this_sample
        
    script:
    """
    mkdir -p "${output_dir}"
    perl "${annovar}" "${this_sample}" "${db_loc}" -buildver hg38 -protocol refGene,avsnp150,cosmic70,gnomad40_exome,clinvar_20221231 -operation g,f,f,f,f -vcfinput -otherinfo
    cp *multianno* "${output_dir}"

    """
}


workflow{
    //params.reads = "/home/lniedern/shared/ampliseq_pipeline/test_input/Niedernhofer_Project_044/21m_S20_L001_R{1,2}_001.fastq.gz"
    read_pairs_ch = Channel.fromFilePairs('/home/lniedern/shared/ampliseq_pipeline/test_input/*_R{1,2}*.gz')
    //read_pairs_ch = Channel.fromFilePairs(params.reads)
    mapping(read_pairs_ch) | sorting_and_indexing | variant_calling | convert_vardict_txt_to_vcf | annotate_with_annovar
}