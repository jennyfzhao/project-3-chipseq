# RUNX1 Binding and Gene Regulation in MCF-7 Cells

A Nextflow and Python analysis of ChIP-seq binding, replicate agreement, motif enrichment, and expression responses to RUNX1 depletion in human breast cancer cells.

**Biological question** — Where does the factor bind, what do its binding sites suggest about its function, and how does nearby occupancy relate to expression changes after knockdown?

## Analysis approach and contributions

I first analyzed the libraries **blind to factor identity**, using replicate QC, promoter association, and motif enrichment to identify a RUNX-family factor as a candidate. I then performed an **informed analysis** using the published RUNX1 study and its RNA-seq results.

- Built the modular workflow for read QC, trimming, alignment, coverage analysis, matched IP–INPUT peak calling, annotation, and motif analysis.
- Matched IP and INPUT libraries by replicate and required 50% reciprocal peak overlap before blacklist filtering.
- Assessed the weaker agreement of IP replicate 2 and focused interpretation on replicate-supported peaks.
- Integrated peak coordinates with published knockdown RNA-seq, accounted for unmatched gene annotations, and compared MALAT1 and NEAT1 with the original study.

The workflow scaffold, reference materials, and tool containers originated in Boston University's BF528 course. The repository retains the course foundation and implementation history.

## Key results

| Measure | Result |
| --- | --- |
| Design | Two IP replicates and two matched INPUT controls |
| IP replicate Spearman correlation | 0.5737 across 10 kb bins |
| Peaks called in replicate 1 / replicate 2 | 89,038 / 22,847 |
| Replicate-1 intervals supported by reciprocal overlap | 5,045 |
| Replicate-supported peaks after blacklist filtering | 5,022 |
| Peaks within ±2 kb of the nearest TSS | 2,753 of 5,022 (54.8%) |
| Top known motif | RUNX, present in 29.77% of peaks versus 6.43% of background |

![Spearman correlation of ChIP-seq coverage across IP and INPUT libraries](results/qc/correlation_plot.png)

IP replicate 2 showed weaker fingerprint separation from its matched input and correlated more strongly with INPUT replicate 1 than with IP replicate 1. Shared promoter-proximal signal and RUNX-family motif enrichment supported downstream interpretation, with replicate quality retained as a limitation.

Published knockdown RNA-seq identified 687 upregulated and 466 downregulated genes at adjusted p < 0.01 and |log2 fold change| > 1. The recorded integration found nearby peaks at 77 upregulated and 61 downregulated genes within ±5 kb of the TSS. MALAT1 had two retained promoter-proximal peaks. NEAT1 showed localized coverage but no retained peak in the equivalent window. These observations identify candidate regulatory relationships for further testing.

## Explore the project

- [Analysis notebook](chipseq-analysis.ipynb) — Blind and informed analyses, figures, code, limitations, and follow-up proposals.
- [QC and profiles](results/qc/) — MultiQC, correlation, fingerprint, and [gene-body profiles](results/profiles/).
- [Peak results](results/peaks/) — Replicate calls, filtered intervals, annotations, and promoter-associated genes.
- [Motif summary](results/motifs/knownResults.txt) — Known-motif enrichment results, with linked visual reports retained in the motif folder.
- [Published RNA-seq results](results/rnaseq/) — The compact expression table used for ChIP-seq/RNA-seq integration.

## Workflow and reproducibility

FastQC → Trimmomatic → Bowtie2 → SAMtools → coverage QC and HOMER peak calling → reciprocal overlap → blacklist removal → annotation and motif enrichment.

The recorded full-data analysis ran on BU SCC with Nextflow 26.10.6 and Singularity. Four single-end FASTQs and matching GRCh38 reference files are external inputs. Paths and execution settings are described in the [reproduction guide](docs/reproduction.md), [pipeline specifications](specifications.md), and [output reference](docs/outputs.md).

The [reproducibility guide](docs/reproduction.md) identifies required inputs, reference sources, environment details, notebook dependencies, and SHA-256 checksums for retained result files. Peak totals, promoter-proximal counts, correlation coefficients, and RNA-seq significance counts were checked against those artifacts.

To reproduce the analysis, supply the four original FASTQs and matching reference files, update the sample-sheet paths, and run the documented Nextflow command. The notebook and retained results support inspection of the downstream analysis. Large sequencing inputs and coverage tracks are supplied separately to keep the repository manageable.

## Reference

Barutcu et al. (2016). *RUNX1 contributes to higher-order chromatin organization and gene regulation in breast cancer cells.* [Publication](https://pubmed.ncbi.nlm.nih.gov/27514584/) · [GEO GSE75070](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE75070).
