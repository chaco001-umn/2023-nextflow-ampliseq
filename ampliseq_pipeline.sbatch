#!/bin/bash   
#SBATCH --time=04:00:00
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

workdir="/scratch.global/${RANDOM}${RANDOM}"

cd /home/lniedern/shared/ampliseq_pipeline

./nextflow run ampliseq.nf --input_dir "$input_dir" --output_dir "$output_dir" -w "$workdir" -resume

echo "all done! check here for annotated variants: $output_dir"



    