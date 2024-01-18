


## Nextflow-based pipeline to detect and annotate small variants in ampliseq data

This was developed for Beth Thompson in the Niedernhofer lab. It is specific to an Illumina ampliseq panel developed for them, but could be modified for any ampliseq panel by altering the bed file in the parameters (tbd). 

It is currently also specific to running on a module-based HPC where a few modules are available:

samtools/1.9
python3/3.8.3_anaconda2020.07_mamba
java/openjdk-17.0.2

It also depends on nextflow being available of course. 

Right now it is hard-coded for a specific conda environment which I need to fix. 

It was developed and tested with Nextflow version 23.10, run on the java version above. 

### todo:

1. move dependencies into repo and code their paths relative
2. move the bed file to a params
3. add a process which moves the final .multianno files (txt and vcf) to a desired dir and names them similar to the fastq prefix
4. add a process which finds pairs of fastqs and pipes them into the rest of the pipeline
5. add a control sh script to load java before running nextflow as a submitted slurm job
6. somehow get the conda envs as a dependency or find an alternative
7. turn it into a module?