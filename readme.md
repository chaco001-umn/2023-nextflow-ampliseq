


## Nextflow-based pipeline to detect and annotate small variants in ampliseq data

This was developed for Beth Thompson in the Niedernhofer lab. It is specific to an Illumina ampliseq panel developed for them, but could be modified for any ampliseq panel by altering the bed file in the parameters at the top of the ampliseq.nf script. 

It is currently also specific to running on a module-based HPC where a few modules are available:

- samtools/1.9
- python3/3.8.3_anaconda2020.07_mamba
- java/openjdk-17.0.2

It also depends on nextflow being available of course. 

It was developed and tested with Nextflow version 23.10, run on the java version above. 

Right now, annovar is included BUT the databases are not (because they are > 20GB). Therefore, there is a download_annovar_dbs.sh script which is best submitted as a small sbatch job. 

## INSTALLATION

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
## USAGE

For these examples, we will assume that there is a directory of paired fastq files called:

```
input_dir="/home/lniedern/data_delivery/umgc/2024-q3/Neidernhofer_Project_44"
```

### option 1: run nextflow in an interactive job (most work)

```
# start the interactive job
srun --cpus-per-task 2 --mem-per-cpu 16gb -t 24:00:00 -p interactive --pty bash
# navigate to the correct directory
cd ampliseq_pipeline
# run nextflow 
./nextflow run ampliseq_pipeline.nf --input_dir $input_dir
```

### option 2: use the control script to submit a job that runs nextflow (medium work)

```
# navigate to the correct directory
cd ampliseq_pipeline
# submit the job
./ampliseq_pipeline $input_dir
```

### option 3: use the module (least work)

```
# load the module
module load ./ampliseq_pipeline/1.0
# run it
ampliseq_pipeline $input_dir
```

## TODO
1. have finished / error messages emailed to user
2. get user and group info to populate the sbatch command