
#!/usr/bin/env bash

set -euo pipefail
cd "$(dirname "$0")"

# Requires an active Conda environment with Python 3.11,
# PyTorch 2.11, and the main dependencies already installed.

# Download alpha-beta-CROWN if it is not already present.
if [ ! -d "alpha-beta-CROWN" ]; then
    git clone https://github.com/Verified-Intelligence/alpha-beta-CROWN.git
fi

# Checkout the exact version used in the experiments.
cd alpha-beta-CROWN
git checkout --detach "$(cat ../abcrown_commit.txt)"
git submodule update --init --recursive
cd ..

# Install additional project dependencies.
python -m pip install -r requirements.txt

# Install the pinned verification libraries without
# modifying dependencies managed by Conda.
python -m pip install --no-deps ./alpha-beta-CROWN/auto_LiRPA
python -m pip install --no-deps ./alpha-beta-CROWN

# Check dependency consistency and verifier imports.
python -m pip check

python -c "from auto_LiRPA import BoundedModule, BoundedTensor, PerturbationLpNorm; from abcrown import ABCrownSolver; print('Verifier imports successful')"

echo "Installation completed successfully."
