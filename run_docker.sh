#!/bin/bash
# Template script for running the neuroimaging Docker container.
# Copy and customize this for each pipeline/project.

# Optional: pull the latest image from Docker Hub
# docker pull hotcoke77/neuroimaging_py311_update:latest

# Optional: load from saved tar.gz on shared storage (faster than pull)
# docker load < /synapse_data/Guowen/neuroimaging_docker.tar.gz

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
