This repository contains code associated with the paper “Sexually dimorphic neurons in the Drosophila whole-brain connectome” by David Deutsch et al., currently available as a bioRxiv preprint (PMID: 40661468; doi: 10.1101/2025.06.10.658788).

## Repository structure

```
Supplemental_table1_neuron_annotations.csv   dsx/fru neuron annotations (public subset)
Supplemental_table2_cellType_clustering.csv  cell-type cluster assignments
data/                                        supporting data used by the MATLAB analysis
src/matlab/                                  MATLAB analysis and figure-generation scripts
src/python/                                  supporting Python plotting utilities
```

Standalone Figure 7D mean post-window and S7–S1F analyses and merged
workbooks are in `src/matlab/Figure7D/` and `src/matlab/S7_S1F/`; see those
folders' READMEs for usage.

## Reproducing the figures

The MATLAB scripts generate analyses and plots underlying the main and supplementary figures:

- `src/matlab/FruDsx_analysis.m` generates the analyses underlying Figures 1, 3, 4, and 7 and
  associated Supplementary Figures.
- `src/matlab/FruDsx_Network_Layout.m` generates the 27-cluster network underlying Supplementary
  Figure 5-S2.

The scripts use descriptive output folders rather than manuscript figure numbers. See
[`src/matlab/README.md`](src/matlab/README.md) for setup and the output-folder-to-figure mapping,
including exact panel mappings where established.

`src/python/plots.py` provides supporting plotting and clustering utilities (network
graphs, connectivity heatmaps, hierarchical clustering, Cytoscape export) used during
analysis. It includes a runnable example on synthetic data
(`python src/python/plots.py`) but does not itself reproduce a specific paper figure from
real data. See [`src/python/README.md`](src/python/README.md) for setup.

## Data availability

Small and medium-sized data files used directly by the analysis are included in this
repository (`data/`, and the `Supplemental_table*` files at the repository root). Larger
files - a published external annotation dataset and several CODEX connectome exports -
are not included; `src/matlab/README.md` documents their exact source/version and how to
obtain them.

## License

Code in this repository is released under the [MIT License](LICENSE).

## Contributors to the code

- David Deutsch (University of Haifa, Israel)
- Arie Matsliah (Princeton University, NJ, USA)
- Sven Dorkenwald (MIT, MA, USA)

Claude Code (Anthropic) assisted in organizing this repository and its documentation
and in preparing the scripts for reproducibility. All analyses were designed
and verified by the authors.
