#!/bin/bash   
#SBATCH --time=24:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=64g
#SBATCH --tmp=32g
#SBATCH --mail-type=fail  
#SBATCH -p agsmall


module load java/openjdk-17.0.2

input_dir=$1
output_dir=$2

if [ ! "$input_dir" ]; then
    echo "ERROR: the first argument must be a path to a directory containing fastq.gz files"
    echo "  e.g. ./ampliseq_pipeline /home/lniedern/data_release/umgc/data_delivery/2023-q3/230919_M02921_0723_000000000-GH2P6/Niedernhofer_Project_044/"
    exit 1
fi


if [ ! "$output_dir" ]; then
    output_dir="${PWD}/output"
    echo "No output dir was given, defaulting to here: $output_dir"
fi

n_files=$( ls "$input_dir" | grep "fastq.gz" | wc -l )
if [ ! "$n_files" == "0" ]; then 
    echo "Found ${n_files} fastq.gz files, working on them: "
    ls ${input_dir} | grep fastq.gz 
else
    echo "no files found in $input_dir, check if the path is correct. quitting early."
    exit 1
fi

cd /home/lniedern/shared/ampliseq_pipeline

./nextflow run ampliseq.nf --input_dir "$input_dir" --output_dir "$output_dir"

echo "all done! check here for annotated variants: $output_dir"



    