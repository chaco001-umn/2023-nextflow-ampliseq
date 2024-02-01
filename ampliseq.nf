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
      path 'mapped.bam'
      
      script:
      """
      module load bwa/0.7.17
      bwa mem -t 2 "${params.ref}" "${reads[0]}" "${reads[1]}" > mapped.bam
      """
}

process sorting_and_indexing {

    input:
        path 'input.bam'
        
    output:
        path 'sorted_indexed.bam'
        
    script:
        """
        module load samtools/1.9
        samtools view -F 2572 -f 3 -h "input.bam" | \
        samtools sort -@ 2 -o "sorted_indexed.bam"
        samtools index -@ 2 "sorted_indexed.bam"
        """

}

process variant_calling {
    
    input:
        path 'input.bam'
        
    output:
        path "variants.txt"
        
    script:
        """

        ${projectDir}/dependencies/vardict-java-1.8.3-0/bin/vardict_java --amplicon 24:0.9 \
        -f 0.3 \
        -r 10 \
        -b "input.bam" \
        -G ${genome} \
        ${amplicon_bedfile} > "variants.txt"
        """
}

process convert_vardict_txt_to_vcf {
    input:
        path "vardict.txt"
    
    output:
        path "vardict.vcf"
        
    script:
    """
    perl ${projectDir}/dependencies/vardict-java-1.8.3-0/bin/var2vcf_valid.pl "vardict.txt" > "vardict.vcf"

    """
}

process annotate_with_annovar {
    input:
        path "input.vcf"
        
    script:
    """
    mkdir -p "${output_dir}"
    perl "${annovar}" "input.vcf" "${db_loc}" -buildver hg38 -out "${output_dir}" -protocol refGene,avsnp150,cosmic70,gnomad40_exome,clinvar_20221231 -operation g,f,f,f,f -vcfinput -otherinfo

    """
}


workflow{
    //params.reads = "/home/lniedern/shared/ampliseq_pipeline/test_input/Niedernhofer_Project_044/21m_S20_L001_R{1,2}_001.fastq.gz"
    read_pairs_ch = Channel.fromFilePairs('/home/lniedern/shared/ampliseq_pipeline/test_input/*_R{1,2}*.gz')
    //read_pairs_ch = Channel.fromFilePairs(params.reads)
    mapping(read_pairs_ch) | sorting_and_indexing | variant_calling | convert_vardict_txt_to_vcf | annotate_with_annovar
}