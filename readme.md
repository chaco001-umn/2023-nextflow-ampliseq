


## Nextflow-based pipeline to detect and annotate small variants in ampliseq data

This was developed for Beth Thompson in the Niedernhofer lab. It is specific to an Illumina ampliseq panel developed for them, but could be modified for any ampliseq panel by altering the bed file in the parameters (tbd). 

It is currently also specific to running on a module-based HPC where a few modules are available:

- samtools/1.9
- python3/3.8.3_anaconda2020.07_mamba
- java/openjdk-17.0.2

It also depends on nextflow being available of course. 

It was developed and tested with Nextflow version 23.10, run on the java version above. 

Right now, annovar is included BUT the databases are not (because they are > 20GB). Therefore, there is a download_annovar_dbs.sh script which is best submitted as a small sbatch job. 

## overall process to make work on msi



1. clone this repo

```
git clone https://github.umn.edu/chaco001/ampliseq_pipeline.git
```

2. go into the cloned directory and install nextflow

```
cd ampliseq_pipeline
module load java/openjdk-17.0.2
wget -qO- https://get.nextflow.io | bash
```

3. download the necessary annovar libraries

```
sbatch ./download_annovar_dbs.sh
```

4. (for now) edit the line in the pipeline's workflow ampliseq.nf to point to the dir with fastq files:

```
    // this next line here:
    read_pairs_ch = Channel.fromFilePairs('/home/lniedern/shared/ampliseq_pipeline/test_input/*_R{1,2}*.gz')
```

5. (for now) start an interactive job to host the nextflow head 


```
srun --cpus-per-task 8 --mem-per-cpu 16gb -t 4:00:00 -p interactive --pty bash
```

6. (for now) re-load java, then run the nextflow job. it will eventually put the variant files into a subdirectory called 'out'

```
module load java/openjdk-17.0.2
./nextflow run ampliseq.nf
```


### todo:

1. add a control sh script to load java before running nextflow as a submitted slurm job
2. un-hard-code the input and output directories