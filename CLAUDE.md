# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Docker environment for neuroimaging preprocessing pipelines. The image `hotcoke77/neuroimaging_py311_update:latest` on Docker Hub bundles FSL, ANTs, AFNI, MRtrix3, FreeSurfer, HD-BET, and Python 3.11 with neuroimaging packages.

## Key commands

**Build the image** (run on Linux/amd64 server only, not Apple Silicon Mac):
```bash
bash docker_build.sh
```

**Run a pipeline** (on the server):
```bash
bash run_docker_pipeline1.sh
```

**Push updated image to Docker Hub:**
```bash
docker push hotcoke77/neuroimaging_py311_update:latest
```

**Save image to shared storage** (so other servers can load without re-downloading):
```bash
docker save hotcoke77/neuroimaging_py311_update:latest | gzip -1 > /synapse_data/Guowen/neuroimaging_docker.tar.gz
```

**Load image from shared storage on another server:**
```bash
docker load < /synapse_data/Guowen/neuroimaging_docker.tar.gz
```

## Architecture

The Dockerfile (`neuroimaging_py311_update.Dockerfile`) is a thin layer on top of the published base image. Almost all content is commented out historical reference — only the final active block matters:

- Pulls `hotcoke77/neuroimaging_py311_update:latest` as base
- Installs `bc` and `dc` (required by pipeline bash scripts)
- Sets `LD_LIBRARY_PATH` for libxp6 and libpng12 compatibility libraries
- Creates a non-root user matching the host UID/GID at build time via `--build-arg USER_ID/GROUP_ID/U`

**Critical docker run flags:**
- `-v /synapse_data:/synapse_data` — mount shared storage at the same path so pipeline scripts need no path changes
- `-w /path/to/data` — sets working directory so `$(pwd)`-based output paths in pipeline scripts resolve correctly
- `--user $(id -u):$(id -g)` — run as host user so output files aren't owned by root
- Tool environments must be sourced manually: `source /opt/fsl/etc/fslconf/fsl.sh`, `export PATH=/opt/abin:$PATH`, `export PATH=/opt/mrtrix3/bin:$PATH`

**Tool paths inside container:**
- FSL: `/opt/fsl`
- AFNI: `/opt/abin`
- MRtrix3: `/opt/mrtrix3/bin`
- Miniconda/Python: `/opt/conda/miniconda`
- HD-BET: `/opt/HD-BET`
- FreeSurfer: `/opt/freesurfer` (license at `/opt/freesurfer/license-1.txt`)

**`utils.py`** is a patched version of pyAFQ's `AFQ/definitions/utils.py` that fixes subject/session ID lookup for BIDS datasets. It gets copied into the conda environment during image build.

**`run.py`** is a wrapper for HD-BET, expecting `HDBET_Input/` and `HDBET_Output/` subdirectories under the path argument.

## Platform note

The base image is `linux/amd64`. Building or running on Apple Silicon Mac requires `--platform linux/amd64` and Docker's Rosetta emulation — use the server instead.
