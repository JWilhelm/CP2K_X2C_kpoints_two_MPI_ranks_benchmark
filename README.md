# X2C with k-points: crash with few MPI ranks in large cells

Benchmark for the CP2K pull request that sends the X2C integral blocks in rounds.

## Issue

X2C with k-points (`&DFT &RELATIVISTIC METHOD X2C`) computes the integral blocks of all atom pairs and cell images
(overlap, kinetic energy, nuclear attraction, pV·p, Darwin term) on the rank that computes them and sends them to the
rank that owns the block in one `alltoall`. The number of values and their positions in the send buffer are default
integers. With few MPI ranks and a large basis with many cell images, one rank sends more than 2³¹ numbers: the counts
overflow and the run stops with

    The requested neighbor node is not associated     qs_neighbor_list_types.F:1051

or crashes in `free()`.

## Test cases

Diamond (2 atoms, a = 3.567 Å), all-electron carbon, GAPW, PBE, X2C, Monkhorst-Pack `3x3x3` k-points, 2 MPI ranks x 16
OpenMP threads on one node.

| Run | Basis | EPS_DEFAULT | Current CP2K master | This pull request |
|---|---|---|---|---|
| `diamond_aug-DZVP-tier-2_merged_2ranks_eps12` | C aug-DZVP-MOLOPT-GTH tier 2 | 1e-12 | stops: neighbor node not associated | pending |
| `diamond_aug-TZVP-tier-1_original_2ranks_eps10` | C aug-TZVP-MOLOPT-GTH tier 1 (original file) | 1e-10 | crashes: `free(): invalid pointer` | pending |
| `diamond_aug-TZVP-tier-1_merged_2ranks_eps10` | C aug-TZVP-MOLOPT-GTH tier 1 (equal exponents merged) | 1e-10 | stops: neighbor node not associated | pending |

All runs of the current CP2K master stop about one minute after the start, in `primitive_matrices_real_space`.

## Files

- `runs/<case>/run.inp`: input; `runs/<case>/current_master/`: output of the current CP2K master;
  `runs/<case>/this_pull_request/`: output with the pull request.
- `basis/`: the carbon basis sets (all-electron, core and valence functions separated at exponent 20) and the
  all-electron potential.
- `job.sbatch`: Slurm script.
