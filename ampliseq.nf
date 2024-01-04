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


workflow{
    params.reads = "/home/lniedern/chaco001/input/Niedernhofer_Project_044/21m_S20_L001_R{1,2}_001.fastq.gz"
    params.ref_index = "/common/bioref/ensembl/main/Homo_sapiens-109/GRCh38.p13/bwa/genome.fai"
    read_pairs_ch = Channel.fromFilePairs(params.reads)
    //ref_ch = Channel.fromPath(params.ref)
    //index_ch = Channel.fromPath(params.ref_index)
    //read_pairs_ch.view()
    mapping(read_pairs_ch).view()
}