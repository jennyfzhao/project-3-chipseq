# Workflow Diagram

```mermaid
flowchart TD
    samples[/"samplesheet.csv IP & INPUT, rep1 & rep2"/]
    genome[/"params.genome hg38 FASTA"/]
    gtf[/"params.gtf"/]
    blacklist[/"params.blacklist ENCODE blacklist BED"/]
    genebed[/"UCSC hg38 gene BED"/]

    FASTQC["FASTQC"]
    TRIM["TRIMMOMATIC"]
    BUILD["BOWTIE2_BUILD"]
    ALIGN["BOWTIE2_ALIGN"]
    SORT["SAMTOOLS_SORT"]
    INDEX["SAMTOOLS_INDEX"]
    FLAGSTAT["SAMTOOLS_FLAGSTAT"]
    MULTIQC["MULTIQC"]
    BAMCOV["BAMCOVERAGE"]
    MBWS["MULTIBWSUMMARY"]
    FINGERPRINT["PLOTFINGERPRINT"]
    PLOTCOR["PLOTCORRELATION"]
    CMATRIX["COMPUTEMATRIX"]
    PROFILE["PLOTPROFILE"]
    TAGDIR["MAKETAGDIR"]
    PEAKS["FINDPEAKS"]
    POS2BED["POS2BED"]
    INTERSECT["BEDTOOLS_INTERSECT"]
    FILTER["BEDTOOLS_REMOVE_BLACKLIST"]
    ANNOTATE["ANNOTATEPEAKS"]
    MOTIFS["FINDMOTIFSGENOME"]

    samples --> FASTQC
    samples --> TRIM
    genome --> BUILD
    TRIM -- trimmed reads --> ALIGN
    BUILD -- index --> ALIGN
    ALIGN -- SAM --> SORT
    SORT --> INDEX
    SORT --> FLAGSTAT
    FASTQC -- zip --> MULTIQC
    TRIM -- log --> MULTIQC
    FLAGSTAT --> MULTIQC
    INDEX -- sorted BAM + BAI --> BAMCOV
    SORT -- sorted BAMs --> FINGERPRINT
    INDEX -- BAM indexes --> FINGERPRINT
    BAMCOV -- all bigWigs --> MBWS
    MBWS --> PLOTCOR
    BAMCOV -- IP bigWigs only --> CMATRIX
    genebed --> CMATRIX
    CMATRIX --> PROFILE
    SORT --> TAGDIR
    TAGDIR -- IP + INPUT per replicate --> PEAKS
    PEAKS --> POS2BED
    POS2BED -- rep1 + rep2 BEDs --> INTERSECT
    INTERSECT --> FILTER
    blacklist --> FILTER
    FILTER --> ANNOTATE
    FILTER --> MOTIFS
    genome --> ANNOTATE
    gtf --> ANNOTATE
    genome --> MOTIFS
```

# Objective

This Nextflow workflow analyzes single-end human ChIP-seq data from 2 IP libraries and their matched INPUT controls. It checks read quality, trims adapters and low-quality sequence, aligns reads to GRCh38, and summarizes coverage and agreement across libraries. It calls peaks separately for each IP–INPUT pair, identifies peaks supported by both replicates, removes peaks overlapping blacklisted regions, and uses the filtered peaks for annotation and motif enrichment. It also plots average ChIP-seq signal across gene bodies for each IP library.

# Inputs

The workflow processes 4 single-end, gzip-compressed FASTQ files. `full_samplesheet.csv` records 1 library per row. The name column identifies `IP_rep1`, `INPUT_rep1`, `IP_rep2`, or `INPUT_rep2`, and the `path` column gives the corresponding FASTQ path. Each IP library is paired with the INPUT library carrying the same replicate number. The development samplesheet uses the same columns and appends `_subset` to each sample name.

Reference | Configuration parameter | File
|---|---|---|
GRCh38 primary assembly | `genome` | `GRCh38.primary_assembly.genome.fa` |
GENCODE v45 gene annotation	| `gtf` | `gencode.v45.primary_assembly.annotation.gtf` |
TruSeq single-end adapters | `adapter_fa` | `TruSeq3-SE.fa` |
ENCODE hg38 blacklist | `blacklist` | `hg38-blacklist.v2.bed` |
Course-provided UCSC hg38 gene intervals | `ucsc_genes` | `hg38_genes.bed` |

# Outputs

Per Sample:
- For each of the 4 libraries: FastQC HTML and ZIP reports, trimmed FASTQ and trimming log, alignment SAM and Bowtie2 log, sorted BAM and BAI index, SAMtools flagstat report, bigWig coverage track, and HOMER tag directory.
- For each of the 2 IP libraries: a gene-body coverage matrix and a signal profile plot.

Per pipeline run:
- 1 GRCh38 Bowtie2 index.
- 1 MultiQC report, 1 fingerprint plot, and 1 coverage correlation heatmap with its coefficient table.
- 2 sets of HOMER peak calls, 1 per matched IP–INPUT pair, each in TXT and BED format.
- 1 reproducible peak BED before blacklist filtering and 1 filtered peak BED.
- 1 peak annotation table and 1 HOMER motif results directory.

# Pipeline Steps

## Pipeline Table

| Step | Input type | Depends on |
|---|---|---|
| `FASTQC` (4 tasks) | Raw FASTQ | Samplesheet |
| `TRIM` (4) | Raw FASTQ and adapter FASTA | Samplesheet and configured adapter reference |
| `BOWTIE2_BUILD` (1) | GRCh38 FASTA | Configured genome reference |
| `BOWTIE2_ALIGN` (4) | Trimmed FASTQ and Bowtie2 index | `TRIM`, `BOWTIE2_BUILD` |
| `SAMTOOLS_SORT` (4) | Alignment SAM | `BOWTIE2_ALIGN` |
| `SAMTOOLS_IDX` (4) | Coordinate-sorted BAM | `SAMTOOLS_SORT` |
| `SAMTOOLS_FLAGSTAT` (4) | Coordinate-sorted BAM | `SAMTOOLS_SORT` |
| `MULTIQC` (1) | FastQC ZIPs, trimming logs, and flagstat reports | `FASTQC`, `TRIM`, `SAMTOOLS_FLAGSTAT` |
| `BAMCOVERAGE` (4) | Matched sorted BAM and BAI | `SAMTOOLS_SORT`, `SAMTOOLS_IDX` |
| `PLOTFINGERPRINT` (1) | All 4 sorted BAMs and their BAIs | `SAMTOOLS_SORT`, `SAMTOOLS_IDX` |
| `MULTIBWSUMMARY` (1) | All 4 bigWigs | `BAMCOVERAGE` |
| `PLOTCORRELATION` (1) | Coverage summary NPZ | `MULTIBWSUMMARY` |
| `COMPUTEMATRIX` (2) | 1 IP bigWig and hg38 gene BED | `BAMCOVERAGE` and configured gene BED |
| `PLOTPROFILE` (2) | IP gene-body coverage matrix | COMPUTEMATRIX |
| `TAGDIR` (4) | Coordinate-sorted BAM | SAMTOOLS_SORT |
| `FINDPEAKS` (2) | IP and matched INPUT tag directories | `TAGDIR`, joined by replicate number |
| `POS2BED` (2) | HOMER peak TXT | `FINDPEAKS` |
| `BEDTOOLS_INTERSECT` (1) | Replicate 1 and replicate 2 peak BEDs | `POS2BED` |
| `BEDTOOLS_REMOVE` (1) | Reproducible peak BED and blacklist BED | `BEDTOOLS_INTERSECT` and configured blacklist |
| `ANNOTATE` (1) | Filtered peak BED, GRCh38 FASTA, and GENCODE GTF | `BEDTOOLS_REMOVE` and configured FASTA and GTF |
| `FIND_MOTIFS_GENOME` (1) | Filtered peak BED and GRCh38 FASTA | `BEDTOOLS_REMOVE` and configured FASTA |

# Development Workflow

Every process defines a `stub:` run that produces placeholder output files. Sample-specific stub outputs retain the library names from the CSV. The subsampled data were used to test the real workflow through coverage, correlation, and fingerprint plotting. The complete workflow was then tested with `-profile local -stub-run -output-dir results_stub`, including the downstream peak-analysis steps and publishing. After the final stub test, the workflow was switched to `full_samplesheet.csv` and run on SCC with `-profile singularity,cluster`.

# Environment and Reproducibility
Tool containers are executed through Singularity. The recorded versions describe the original analysis. Container tags use `latest`, which does not lock the historical image contents.

| Tool | Env file | Version |
|---|---|---|
| Nextflow | SCC `nextflow_latest` Conda environment | 26.10.6 |
| Fastqc | `ghcr.io/bu-cds-bf528/fastqc:latest` | 0.12.1 |
| Trimmomatic | `ghcr.io/bu-cds-bf528/trimmomatic:latest` | 0.40 |
| Bowtie2 build and align | `ghcr.io/bu-cds-bf528/bowtie2:latest` | 2.5.5 |
| SAMtools sort, index, and flagstat | `ghcr.io/bu-cds-bf528/samtools:latest` | 1.23 |
| MultiQC | `ghcr.io/bu-cds-bf528/multiqc:latest` | 1.33 |
| deepTools coverage, fingerprint, correlation, and profiles | `ghcr.io/bu-cds-bf528/deeptools:latest` | 3.5.6 |
| HOMER tag directories, peak calling, BED coversion, annotation, and motifs | `ghcr.io/bu-cds-bf528/homer_samtools:latest` | 4.11 |
| BEDTools intersection and blacklist filtering | `ghcr.io/bu-cds-bf528/bedtools:latest` | 2.31.1 |

# Resource Requirements

| CPUs | RAM | Label | Rationale |
|---|---|---|---|
| 1 | No explicit request | `process_single` | Used for single-threaded tasks such as FastQC, BAM indexing, flagstat, and peak filtering |
| 4 | No explicit request | `process_low` | Used for tasks that can use multiple threads, such as Bowtie2 alignment, bigWig generation, and motif analysis |
| 8 | Unused | `process_medium` | Available for tasks needing more CPU capacity; no process in the workflow shown uses this label |
| 16 | No explicit request | `process_high` | Used to build the Bowtie2 index for the GRCh38 reference genome |

# Success Criteria

- Stub run. `nextflow run main.nf -profile local -stub-run -output-dir results_stub` completes end to end with four library-level tasks, two matched pairs for peak calling, two IP-only profiles, and correctly named published placeholders.
- Subsample run. The four libraries complete the real workflow through alignment QC and sample-level coverage plots. Trimming counts agree with aligner inputs and mapping-rate summaries agree across tools.
- Full-data run. `nextflow run main.nf -profile singularity,cluster` completes for the four libraries and publishes MultiQC, correlation and fingerprint plots, four bigWigs, two replicate peak call files, the filtered consensus BED, peak annotations, two gene-body profiles, and motif results.

# Out of Scope

RNA-seq integration, genome-browser comparisons, functional enrichment of genes associated with peaks, and comparison with the original publication are downstream report analyses performed outside this Nextflow workflow.

# Validation Table

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Adapter & quality trimming (Trimmomatic) | TruSeq3-SE matches the library adapter set. A 4-base window at Phred 15 trims low-quality tails, and a 36 bp minimum removes very short reads. | Medium | In subsampled `IP_rep2`, 9,580 of 10,000 reads survived. The adapter-like sequence flagged before trimming was no longer flagged by FastQC after trimming. |
| Alignment (Bowtie2) | GRCh38 matches the assembly used for the downstream reference files. Single-end input matches the FASTQs | High | All 4 full-data alignments completed. In the subsampled run, Bowtie2 received 9,580 reads for `IP_rep2`, matching the Trimmomatic output. |
| Alignment QC (samtools flagstat + MultiQC) |Single-end alignment matches the FASTQs. GRCh38 is consistent with the blacklist and downstream annotations. Aggregate raw QC, trimming, and mapped counts to compare libraries. | High | Bowtie2 and SAMtools flagstat mapping rates agreed for all four subsampled libraries. In the full-data run, 93.55–98.30% of retained reads mapped to GRCh38. |
| Coverage tracks (deepTools bamCoverage) | Unnormalized 50 bp bins retain local coverage detail. | High | 4 nonempty full-data bigWigs were published, 1 per library. |
| Sample correlation (multiBigwigSummary + plotCorrelation) | Spearman correlation compares coverage ranks across 10 kb bins. `--skipZeros` excludes bins with 0 coverage in all 4 tracks. | Medium | All 4 libraries appeared in the full-data matrix. INPUT replicates had ρ = 0.8417, IP replicates had ρ = 0.5737, and IP–INPUT comparisons ranged from 0.4448 to 0.6809. |
| Peak calling (HOMER findPeaks) | We used `-style factor` to call localized transcription-factor peaks and `-i` to supply the matched INPUT tag directory as the background control. | Medium | Replicate 1 yielded 89,038 peaks and replicate 2 yielded 22,847. The difference in totals and sample QC support caution when interpreting single-replicate calls. |
| Reproducible peaks (bedtools intersect) | `-f 0.50 -r` requires at least half of each interval to overlap. -u retains each qualifying replicate 1 interval once. | High | 5,045 replicate 1 peaks met the reciprocal overlap criterion. |
| Blacklist filtering (bedtools intersect -v) | `bedtools intersect -v` retains peaks with no overlap with the hg38 blacklist. | High | Counts fell from 5,045 to 5,022 after filtering, a reduction of 23 intervals. |
| Peak annotation (HOMER annotatePeaks) | Use the matching GRCh38 FASTA and GENCODE v45 GTF to assign nearby genomic features. | Medium | The annotation table contained 5,022 records. The notebook found 2,753 peaks within ±2 kb of the nearest TSS and extracted 2,614 unique Ensembl gene IDs from those records. |
| Motif finding (HOMER findMotifsGenome) | `-size given` searches the supplied filtered peak intervals. | High | The four highest-ranked known motifs belonged to the RUNX family. The top motif occurred in 29.77% of peaks versus 6.43% of background sequences. |