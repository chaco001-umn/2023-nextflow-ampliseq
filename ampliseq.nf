

params.reads = '/home/lniedern/chaco001/input/Niedernhofer_Project_044/04s1_S2_L001_R1_001.fastq.gz'

// this prevents a warning of undefined parameter
params.help             = false


log.info """
BIOCORE@CRG - N F TESTPIPE  
=============================================
reads                           : ${params.reads}
output				: ${params.output}
"""

if (params.help) {
    log.info 'Ampliseq pipeline'
    log.info 'Please define reads location output!\n'
    log.info 'Enjoy!'
    log.info '\n'
    exit 1
}

process gunzip_fastqs {
    output:
    stdout

    """
    gunzip -c '${params.reads}' 
    """
}

process learn_file_paths {
    input:
    path fastq1
    
    output:
    path fastq1
    path fastq2

}

process map_with_bwa {
    input:
    stdin
    
    output:
    stdout
    
    """
    module load bwa/0.7.17
    """
}

process calculate_statistics {
    input:
    stdin

    output:
    stdout

    """
    module load fastx_toolkit/0.0.14
    fastx_quality_stats
    """
}

workflow {
    gunzip_fastqs  | calculate_statistics |  view
}