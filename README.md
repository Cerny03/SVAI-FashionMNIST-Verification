# Fashion-MNIST robustness verification — SVAI Project V1

A study of adversarial robustness and formal neural-network verification for the **Safe and Verified Artificial Intelligence** course (2026/27). The application uses a Fashion-MNIST MLP (784 → 128 ReLU → 64 ReLU → 10 logits; 192 ReLU units). The model is trained on 50,000 examples and selected using a 10,000-image validation split; the untouched test split is not used to select the model.

## What the project investigates

- **PGD:** empirical falsification of local classification robustness.
- **IBP, CROWN and α-CROWN:** increasingly tight margin lower bounds.
- **α,β-CROWN:** complete verification with ReLU branch-and-bound on inconclusive cases.
- **Pairwise targeted properties:** true-class vs. specified competing-class logits.
- **Localized corruption:** arbitrary pixels in a fixed 4×4 or 8×8 patch, with all other pixels unchanged.
- **Radius analysis:** grid-based certified lower / attack-based upper bounds.

All experiments use the same deliberately stratified **100-image validation benchmark** (ten initially correctly classified images per class, with low/medium/high initial margins). These are **benchmark outcomes, not population-level robustness estimates**.

## Main results

| Local robustness ε | Verified | PGD falsified | Unknown |
|---:|---:|---:|---:|
| 0.00 | 100 | 0 | 0 |
| 0.01 | 70 | 30 | 0 |
| 0.02 | 69 | 31 | 0 |
| 0.05 | 43 | 57 | 0 |
| 0.10 | 14 | 84 | 2 |
| 0.20 | 0 | 99 | 1 |

Across 600 image–epsilon instances, **296 were verified**, **301 falsified** and **3 unknown**. α,β-CROWN certified 22 of the 25 instances left unresolved by the preceding methods; three hit a 30-second per-instance timeout.

The 90 targeted pairwise properties yielded **37 verified, 40 pairwise falsified, 13 unknown**; 35 attacks actually predicted the requested target class. The 400 localized-corruption tests yielded **170 verified, 210 falsified, 20 unknown**. Among 99 images with a PGD upper bound, the median grid-based certification–attack gap was **0.03**.

![Formal verification outcomes](results/final_verification_outcomes.png)

![Method comparison](results/crown_method_comparison.png)

![Localized corruption](results/patch_robustness_comparison.png)

## Prerequisites and environment (Linux / WSL, CPU)

On Linux or WSL, install Conda and Git, then run these commands from the V1/ directory:

```bash
# Create and activate one environment for the full project.
conda create -n svai-lirpa python=3.11 -y
conda activate svai-lirpa

# Install PyTorch and core scientific libraries (batch 1).
conda install -c conda-forge --strict-channel-priority \
  'pytorch=2.11.*' 'pytorch-cpu=2.11.*' 'torchvision=0.26.*' \
  numpy matplotlib pandas scipy pyyaml packaging tqdm appdirs -y

# Install ONNX, notebook and verifier support libraries (batch 2).
conda install -c conda-forge --strict-channel-priority \
  onnx onnx2pytorch onnxoptimizer onnxruntime onnxscript skl2onnx \
  sortedcontainers termcolor python-graphviz ipykernel jupyter -y

# Pin Gurobi to a version supported by abcrown 0.8.1 (gurobipy < 13).
conda install -c gurobi -c conda-forge 'gurobi=12.0.3' -y

# Dependencies declared by abcrown 0.8.1, including test/development tools.
conda install -c conda-forge --strict-channel-priority \
  pylint pytest pytest-asyncio pytest-mock pytest-order -y

# Fetch the pinned verification libraries and check the installation.
bash setup.sh
```

setup.sh reads abcrown_commit.txt, clones the official α,β-CROWN repository (including auto_LiRPA) if necessary, installs those tools without replacing Conda-managed PyTorch, installs the packages listed in requirements.txt, runs pip check, and checks the verifier imports.
Check the environment with:

```bash
python -m pip check
python -c "import torch; from auto_LiRPA import BoundedModule; from abcrown import ABCrownSolver; print('Environment OK:', torch.__version__)"
```
