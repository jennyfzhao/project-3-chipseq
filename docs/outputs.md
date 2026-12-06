# Pipeline Outputs

Each process defines a stub that creates placeholders matching its declared outputs. The table describes the per-library, per-replicate, and run-level outputs. `sample_id` identifies a library and `rep` identifies its matched IP–INPUT replicate.

| Step | Module | Process | Runs | Files produced |
|------|--------|---------|------|----------------|
| QC | `fastqc` | `FASTQC` | per sample | `${sample_id}_fastqc.zip`, `${sample_id}_fastqc.html` |
| Trimming | `trimmomatic` | `TRIM` | per sample | `${sample_id}_trimmed.fastq.gz`, `${sample_id}_trim.log` |
| Index genome | `bowtie2_build` | `BOWTIE2_BUILD` | once | `bowtie2_index/` (directory) |
| Alignment | `bowtie2_align` | `BOWTIE2_ALIGN` | per sample | `${sample_id}.bam` |
| Sort | `samtools_sort` | `SAMTOOLS_SORT` | per sample | `${sample_id}.sorted.bam` |
| Index BAM | `samtools_idx` | `SAMTOOLS_IDX` | per sample | `${sample_id}.sorted.bam.bai` |
| Alignment stats | `samtools_flagstat` | `SAMTOOLS_FLAGSTAT` | per sample | `${sample_id}_flagstat.txt` |
| Aggregate QC | `multiqc` | `MULTIQC` | once | `multiqc_report.html` |
| Coverage tracks | `deeptools_bamcoverage` | `BAMCOVERAGE` | per sample | `${sample_id}.bw` |
| Summarize bigWigs | `deeptools_multibwsummary` | `MULTIBWSUMMARY` | once | `bw_all.npz` |
| Correlation plot | `deeptools_plotcorrelation` | `PLOTCORRELATION` | once | `correlation_plot.png` |
| Fingerprint plot | `deeptools_plotfingerprint` | `PLOTFINGERPRINT` | per sample | `${sample_id}_fingerprint.png` |
| Tag directories | `homer_maketagdir` | `TAGDIR` | per sample | `${sample_id}_tags/` (directory) |
| Peak calling | `homer_findpeaks` | `FINDPEAKS` | per replicate (IP + INPUT pair) | `${rep}_peaks.txt` |
| Peaks to BED | `homer_pos2bed` | `POS2BED` | per replicate | `${rep}_peaks.bed` |
| Reproducible peaks | `bedtools_intersect` | `BEDTOOLS_INTERSECT` | once | `repr_peaks.bed` |
| Blacklist filtering | `bedtools_remove` | `BEDTOOLS_REMOVE` | once | `repr_peaks_filtered.bed` |
| Annotate peaks | `homer_annotatepeaks` | `ANNOTATE` | once | `annotated_peaks.txt` |
| Motif finding | `homer_findmotifsgenome` | `FIND_MOTIFS_GENOME` | once | `motifs/` (directory) |
| Signal matrix | `deeptools_computematrix` | `COMPUTEMATRIX` | per IP sample | `${sample_id}_matrix.gz` |
| Signal profile | `deeptools_plotprofile` | `PLOTPROFILE` | per IP sample | `${sample_id}_signal_coverage.png` |

## Output organization

Peak calling pairs IP_rep1 with INPUT_rep1 and IP_rep2 with INPUT_rep2. Peak-call names identify the replicate. Library-level records retain the sample ID. Stub blocks create directory placeholders for the index, tag directories, and motifs, and file placeholders for other declared outputs.

The published portfolio includes selected QC, profiles, peak, and motif results. Large intermediate alignments and coverage binaries are external files. See the [reproduction guide](reproduction.md) for the role of the RNA-seq table and bigWig tracks.
