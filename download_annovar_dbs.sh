#!/bin/bash   
#SBATCH --time=4:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=64g
#SBATCH --tmp=32g
#SBATCH --mail-type=fail  
#SBATCH --mail-user=chaco001@umn.edu
#SBATCH -p msismall

cd dependencies/annovar
mkdir -p humandb

perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar refGene humandb/ # gene models
perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar avsnp150 humandb/ # left-normalized dbsnp
perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar cosmic70 humandb/ # cancer variants
perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar gnomad40_exome humandb/ # gnomad 4
perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar clinvar_20221231 humandb/ # clinvar

echo "done downloading annovar dependencies!"