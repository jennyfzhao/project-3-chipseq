# Reproduction and result files

## Pipeline inputs and execution

The original sample sheet lists four single-end libraries using `name,path` columns. Preserve `IP_rep1`, `IP_rep2`, `INPUT_rep1`, and `INPUT_rep2` so each IP is paired with its matched control. Subsample names may include the `_subset` suffix. Use an edited sample sheet with absolute paths to your FASTQs.

The workflow requires matching GRCh38 FASTA, GENCODE v45 GTF, TruSeq3-SE adapter FASTA, ENCODE hg38 blacklist v2 BED, and UCSC hg38 gene intervals. The defaults in `nextflow.config` point to the original BU cluster locations.

```bash
git clone https://github.com/jennyfzhao/project-3-chipseq.git
cd project-3-chipseq
nextflow run main.nf -profile cluster,singularity \
  --samplesheet /absolute/path/to/samples.csv \
  --genome /absolute/path/to/GRCh38.primary_assembly.genome.fa \
  --gtf /absolute/path/to/gencode.v45.primary_assembly.annotation.gtf \
  --adapter_fa /absolute/path/to/TruSeq3-SE.fa \
  --blacklist /absolute/path/to/hg38-blacklist.v2.bed \
  --ucsc_genes /absolute/path/to/hg38_genes.bed \
  --outdir /absolute/path/to/results_run -resume
```

The cluster profile uses SGE, the `bf528` allocation, and `omp`. Change those settings for another cluster. `local,singularity` selects local execution on a compatible host. The original analysis used Nextflow 26.10.6 and tool containers under `ghcr.io/bu-cds-bf528/`. Container tags use `latest`, so the tags alone do not lock the historical image versions.

Each module has a stub block. With input paths available, add `-stub-run` and use a separate output directory to check connections and filenames. Stub commands create placeholders. They do not execute the biological tools.

## Notebook inputs

Run `chipseq-analysis.ipynb` from the repository root. The retained notebook includes its original figures, tables, and outputs. The code uses Python, Pandas, and Matplotlib. Its peak-overlap calculation uses Python's standard library.

The published RNA-seq table is included at `results/rnaseq/GSE75070_MCF7_shRUNX1_shNS_RNAseq_log2_foldchange.txt.gz`. It contains gene symbols, transcript identifiers, log2 fold changes, and adjusted p-values. Integration uses adjusted p < 0.01 and |log2 fold change| > 1.

For annotation-dependent RNA-seq integration, provide GENCODE v45 at `refs/gencode.v45.primary_assembly.annotation.gtf`, or edit `gtf_file` in the integration cell. The `refs/` directory is ignored by Git. The notebook does not estimate differential expression from RNA-seq reads. It integrates the publication's processed expression results with this project's ChIP-seq peaks.

## bigWig coverage tracks

The pipeline publishes four unnormalized 50 bp-bin coverage tracks under `bigwig/`. They support IGV inspection and recreation of the MALAT1/NEAT1 browser views. The report includes saved locus figures, so the portfolio can be reviewed without downloading the tracks.

The available local tracks have these sizes.

| Track | Size |
| --- | --- |
| `IP_rep1.bw` | 27.81 MiB |
| `IP_rep2.bw` | 59.60 MiB |
| `INPUT_rep1.bw` | 127.02 MiB |
| `INPUT_rep2.bw` | 57.87 MiB |

Keep these large binary tracks outside ordinary Git history. A downloadable release, external dataset location, or Git LFS can make them available for browser-based reproduction. One track exceeds GitHub's 100 MiB regular-file limit. The repository continues to ignore `*.bw`.

- [GitHub large-file guidance](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github)
- [Git Large File Storage](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-git-large-file-storage)

## Retained evidence and limitations

Peak BEDs, annotations, the promoter-gene list, correlation matrix, QC plots, motif outputs, and processed RNA-seq results are retained. The HOMER visual reports depend on their companion logo, motif, and HTML files, so those directories remain together.

During portfolio cleanup, the retained peak files confirmed 89,038 and 22,847 replicate peaks, 5,045 qualifying reciprocal-overlap pairs, and 5,022 filtered intervals. The annotation table confirmed 2,753 peaks within ±2 kb of the nearest TSS. The RNA-seq table confirmed 687 upregulated and 466 downregulated records under the notebook's thresholds.

The notebook's original code outputs and embedded figures were preserved. Its RNA-seq integration GTF path now points to the local `refs/` location above. The full sequencing workflow and analyses requiring that external GTF were not rerun during cleanup.
