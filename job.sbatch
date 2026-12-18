#!/bin/bash
# One CP2K run with 2 MPI ranks x 16 OpenMP threads on one node of Noctua 2 (Paderborn), as used for all runs here.
#SBATCH -N 1 --exclusive --ntasks-per-node=2 --cpus-per-task=16 -t 05:00:00
export OMP_NUM_THREADS=16 OMP_PLACES=cores OMP_PROC_BIND=close OPENBLAS_NUM_THREADS=1 OMP_STACKSIZE=256M
srun --cpu-bind=cores cp2k.psmp -i run.inp -o run.out
