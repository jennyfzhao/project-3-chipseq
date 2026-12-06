# Reproduction and result files

## Reproducibility status

| Component | Available evidence and requirements |
| --- | --- |
| Recorded analysis | Notebook figures/outputs, peak files, QC reports, motif results, and processed RNA-seq table are committed |
| Peak-summary calculations | Retained BED, annotation, and motif tables supply the notebook's count and enrichment summaries |
| RNA-seq integration | Processed expression table and peak files are committed. Matching GENCODE v45 GTF is an external input |
| Full ChIP-seq processing | Requires the original four FASTQs, five reference files, compatible containers, and an execution host |
| Browser views | Screenshots are retained. Recreating the views requires the four external bigWig tracks |
| Exact environment recovery | Original software versions are recorded. Historical container digests and exact notebook-package versions are not recorded |

This review checks code, paths, documentation, and retained artifacts. It does not establish an independently repeated end-to-end run.

## Pipeline inputs and execution

The original sample sheet lists four single-end libraries using `name,path` columns. Preserve `IP_rep1`, `IP_rep2`, `INPUT_rep1`, and `INPUT_rep2` so each IP is paired with its matched control. Subsample names may include the `_subset` suffix. Use an edited sample sheet with absolute paths to your FASTQs.

The workflow requires matching GRCh38 FASTA, GENCODE v45 GTF, TruSeq3-SE adapter FASTA, ENCODE hg38 blacklist v2 BED, and UCSC hg38 gene intervals. The defaults in `nextflow.config` point to the original BU cluster locations.

| Input | Required identity or source |
| --- | --- |
| Four single-end FASTQs | Original `IP_rep1`, `IP_rep2`, `INPUT_rep1`, and `INPUT_rep2` files listed in `full_samplesheet.csv` |
| Genome FASTA | GRCh38 primary assembly, `GRCh38.primary_assembly.genome.fa` |
| Gene annotation | GENCODE v45 comprehensive primary-assembly GTF, `gencode.v45.primary_assembly.annotation.gtf` |
| Adapter sequences | Original `TruSeq3-SE.fa` supplied with the analysis |
| Blacklist | hg38 blacklist v2, `hg38-blacklist.v2.bed` |
| Gene intervals | Original supplied `hg38_genes.bed` used for gene-body profiles |

The sample sheet records original cluster paths. A verified mapping from these anonymized library labels to public read accessions is not included. Obtain the original FASTQs and supplied gene BED to reproduce the recorded input selection. Replacing the gene BED with another annotation-derived BED can change the averaged coverage profiles.

Reference-provider links are given below. Select the primary-assembly FASTA and comprehensive primary-assembly GTF from the GENCODE v45 release, decompress them, and use the exact reference filenames in the command or pass their actual paths.

- [GENCODE human release 45](https://www.gencodegenes.org/human/release_45.html)
- [Boyle Lab hg38 blacklist v2](https://github.com/Boyle-Lab/Blacklist/blob/master/lists/hg38-blacklist.v2.bed.gz)
- [Trimmomatic adapter resources](https://github.com/usadellab/Trimmomatic/tree/main/adapters)

The provider links identify reference resources. Checksums of the original externally stored references are needed to establish byte-for-byte equivalence with the recorded run.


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

Install Nextflow 26.10.6 and a compatible Singularity installation on the execution host before using the command above. The full genome index and intermediate alignments also require adequate RAM and disk space.

The cluster profile uses SGE, the `bf528` allocation, and `omp`. Change those settings for another cluster. `local,singularity` selects local execution on a compatible host. The original analysis used Nextflow 26.10.6 and tool containers under `ghcr.io/bu-cds-bf528/`. Container tags use `latest`, so the tags alone do not lock the historical image versions. The recorded tool-version table is in `specifications.md`. For a future reproducibility record, retain the resolved image digests or original Singularity image files and their SHA-256 checksums. Resolving today's `latest` images would identify current images and cannot recover the original run's image identities.

Each module has a stub block. With input paths available, add `-stub-run` and use a separate output directory to check connections and filenames. Stub commands create placeholders. They do not execute the biological tools.

## Notebook inputs

Run `chipseq-analysis.ipynb` from the repository root. The retained notebook includes its original figures, tables, and outputs. The code uses Python, Pandas, and Matplotlib. Its peak-overlap calculation uses Python's standard library. The retained kernel metadata records Python 3.8.20, but exact Pandas and Matplotlib versions are not recorded.

For a new notebook environment, install JupyterLab, Pandas, and Matplotlib, then select that environment as the notebook kernel. These commands provide a current environment rather than a historical package lock.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install jupyterlab pandas matplotlib
jupyter lab chipseq-analysis.ipynb
```

Run cells in order from the repository root. The later annotation-comparison cell reuses `genes`, `rna_genes`, and other objects created by the RNA-seq integration cell. That integration cell requires the external GTF before subsequent cells can execute.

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

## Retained-file integrity

These SHA-256 values identify the exact committed result artifacts reviewed during cleanup. They establish file identity and do not measure biological accuracy. Paths are relative to the repository root.

| File | SHA-256 |
| --- | --- |
| `results/peaks/repr_peaks_filtered.bed` | `b38ac5dfae10b44903232491ef541b86c51cc582994f04d8aa1ea5d78be5be09` |
| `results/peaks/annotated_peaks.txt` | `7879c889448abc4815af23ebfa5009c13d1a3febe5baee2369abc5d4535169a9` |
| `results/motifs/knownResults.txt` | `bd1579c67ee7f7bce190199b166eb0f37c262bf6be14985999353aa37360fddb` |
| `results/qc/correlation_matrix.tsv` | `d27fa81b5ee052441690f4b308eb5d9af8ddf401b71942809a1dbe1d95a0b357` |
| `results/rnaseq/GSE75070_MCF7_shRUNX1_shNS_RNAseq_log2_foldchange.txt.gz` | `d549a1efdce91bec7912bb1c817b067159372967bd5d0dae017cebbc1b2b212a` |

To check a downloaded artifact on macOS, run `shasum -a 256 path/to/file`. On Linux, use `sha256sum path/to/file`. Compare the result with the table.

For a future full run, retain the exact command, sample sheet, input/reference checksums, resolved container identities, and Nextflow execution records. Nextflow's `-with-report`, `-with-trace`, and `-with-timeline` options can save execution provenance. Reference and image identity are needed to assess numerical differences across runs.
