//module load java/openjdk-17.0.2

annovar="/home/lniedern/chaco001/annovar/table_annovar.pl"
db_loc="/home/lniedern/chaco001/annovar/humandb/"
params.ref = "/common/bioref/ensembl/ensembl_update_03_2023/main/Homo_sapiens-109/GRCh38.p13/bwa/genome"

process mapping {

    input:
      tuple val(sampleId), file(reads)
      //path reference
      
    output:
      path 'test.bam'
      
      script:
      """
      module load bwa/0.7.17
      echo ${params.ref}
      echo ${reads[0]}
      echo ${reads[1]}
      bwa mem -t 2 "${params.ref}" "${reads[0]}" "${reads[1]}" > test.bam
      """
}

process sorting_and_indexing {

    input:
        path 'test.bam'
        
    output:
        path 'test2.bam'
        
    script:
        """
        module load samtools/1.9
        samtools view -F 2572 -f 3 -h "test.bam" | \
        samtools sort -@ 2 -o "test2.bam"
        samtools index -@ 2 "test2.bam"
        """

}

process variant_calling {
    
    input:
        path 'test2.bam'
        
    output:
        path "testout.txt"
        
    conda "/home/lniedern/chaco001/Conda_Envs/VarDict"
    
    
    script:
        """
        module load python3/3.8.3_anaconda2020.07_mamba
        echo "I love you"
        source "/home/riss/chaco001/projects/collapse_GTF/Conda_Envs/conda_initialize.sh"
        
    
        /home/lniedern/chaco001/Conda_Envs/VarDict/bin/vardict_java --amplicon 24:0.9 \
        -f 0.3 \
        -r 10 \
        -b "test2.bam" \
        -G /common/bioref/ensembl/ensembl_update_03_2023/main/Homo_sapiens-109/GRCh38.p13/seq/genome.fa \
        /home/lniedern/chaco001/input/amplicon_coords_grc38.bed > "testout.txt"
        """
}

process convert_vardict_txt_to_vcf {
    input:
        path "vardict.txt"
    
    output:
        path "vardict.vcf"
        
    conda "/home/lniedern/chaco001/Conda_Envs/VarDict"

        
    script:
    """
    module load python3/3.8.3_anaconda2020.07_mamba
    source "/home/riss/chaco001/projects/collapse_GTF/Conda_Envs/conda_initialize.sh"

    perl /home/lniedern/chaco001/Conda_Envs/VarDict/bin/var2vcf_valid.pl "vardict.txt" > "vardict.vcf"

    """
}

process annotate_with_annovar {
    input:
        path "input.vcf"
        

    script:
    
    """
    perl "${annovar}" "input.vcf" "${db_loc}" -buildver hg38 -out "/home/lniedern/shared/ampliseq_pipeline/out/" -protocol refGene,avsnp150,cosmic70,gnomad40_exome,clinvar_20221231 -operation g,f,f,f,f -vcfinput -otherinfo

    """
}

process move_final_data {
    
    input:
        path "testout.txt"
    
    script:
    """
    cp "testout.txt" /home/lniedern/shared/ampliseq_pipeline/out/
    """
    
}



workflow{
    params.reads = "/home/lniedern/chaco001/input/Niedernhofer_Project_044/21m_S20_L001_R{1,2}_001.fastq.gz"
    params.ref_index = "/common/bioref/ensembl/main/Homo_sapiens-109/GRCh38.p13/bwa/genome.fai"
    read_pairs_ch = Channel.fromFilePairs(params.reads)
    //ref_ch = Channel.fromPath(params.ref)
    //index_ch = Channel.fromPath(params.ref_index)
    //read_pairs_ch.view()
    mapping(read_pairs_ch) | sorting_and_indexing | variant_calling | convert_vardict_txt_to_vcf | annotate_with_annovar
}