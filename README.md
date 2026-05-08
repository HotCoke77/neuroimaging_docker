# neuroimaging_docker

Docker image for neuroimaging preprocessing pipelines. Includes Python 3.11, FSL, ANTs, AFNI, MRtrix3, FreeSurfer, and HD-BET in a non-root-user environment.

Docker Hub: `hotcoke77/neuroimaging_py311_update:latest`

---

## Included tools

| Tool | Purpose |
|---|---|
| Python 3.11 (Miniconda) | nibabel, nilearn, dipy, pyAFQ, scikit-learn, scipy, pandas, matplotlib, seaborn |
| FSL | Diffusion/fMRI preprocessing (bet, eddy, topup, etc.) |
| ANTs | Registration and normalization |
| MRtrix3 | Tractography and diffusion processing |
| AFNI | fMRI analysis |
| FreeSurfer | Cortical surface reconstruction |
| HD-BET | Deep learning brain extraction |
| bc / dc | Command-line calculators required by pipeline scripts |

---

## Getting the image

**Option 1 — Pull from Docker Hub:**
```bash
docker pull hotcoke77/neuroimaging_py311_update:latest
```

**Option 2 — Load from shared storage** (faster on servers with shared disk):
```bash
docker load < /synapse_data/Guowen/neuroimaging_docker.tar.gz
```

**Save image to shared storage** (run once after pulling, so other servers can load without re-downloading):
```bash
docker save hotcoke77/neuroimaging_py311_update:latest | gzip -1 > /synapse_data/Guowen/neuroimaging_docker.tar.gz
```

---

## Running a pipeline

The container mounts your data at the same path as on the host so pipeline scripts need no modification. The `-w` flag sets the working directory so `$(pwd)`-based paths in scripts resolve correctly.

**Template (`run_docker.sh`):**
```bash
docker run --rm \
    -v /PATH/TO/DATA:/PATH/TO/DATA \
    -w /PATH/TO/WORKING/DIR \
    --user $(id -u):$(id -g) \
    hotcoke77/neuroimaging_py311_update:latest \
    /bin/bash -c "
        source /opt/fsl/etc/fslconf/fsl.sh && \
        export PATH=/opt/abin:\$PATH && \
        export PATH=/opt/mrtrix3/bin:\$PATH && \
        bash /PATH/TO/YOUR_SCRIPT.sh
    "
```

**Pipeline 1 example (`run_docker_pipeline1.sh`):**
```bash
bash run_docker_pipeline1.sh
```

---

## Interactive shell

Useful for debugging inside the container:
```bash
docker run --rm -it \
    -v /synapse_data:/synapse_data \
    --user $(id -u):$(id -g) \
    hotcoke77/neuroimaging_py311_update:latest bash
```

---

## Rebuilding the image

The Dockerfile (`neuroimaging_py311_update.Dockerfile`) builds on top of the published image and adds missing tools (`bc`, `dc`). **Build on a Linux/amd64 server only — not on Apple Silicon Mac.**

```bash
bash docker_build.sh
```

To push the updated image to Docker Hub:
```bash
docker push hotcoke77/neuroimaging_py311_update:latest
```

---

## Managing the image

```bash
# List images
docker images

# Stop a running container
docker ps
docker stop <CONTAINER_ID>

# Remove image
docker rmi hotcoke77/neuroimaging_py311_update:latest
```

---

## Notes

- The container runs as a non-root user matching your host UID/GID (`--user $(id -u):$(id -g)`), so output files are owned by you.
- Tool environment variables are set manually in the `docker run` command (`source fsl.sh`, `export PATH`) since the container does not auto-source them at startup.
- FreeSurfer license is expected at `/opt/freesurfer/license-1.txt` inside the container.
- `utils.py` is a patched version of pyAFQ's `definitions/utils.py` that fixes subject/session ID lookup for BIDS datasets.
