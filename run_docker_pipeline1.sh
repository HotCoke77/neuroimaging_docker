#!/bin/bash
# Runs Pipeline1_Preprocess_online_SE.sh inside the neuroimaging Docker container.
# The -w flag sets the working directory so $(pwd)-based output paths in the script
# resolve to the correct data folder instead of the container home directory.

docker run --rm \
    -v /synapse_data:/synapse_data \
    -w /synapse_data/Guowen/DRCSI/A02_data/HV09_20260501/20260501 \
    --user $(id -u):$(id -g) \
    hotcoke77/neuroimaging_py311_update:latest \
    /bin/bash -c "
        source /opt/fsl/etc/fslconf/fsl.sh && \
        export PATH=/opt/abin:\$PATH && \
        export PATH=/opt/mrtrix3/bin:\$PATH && \
        bash /synapse_data/Guowen/DRCSI/A01_code/preprocess/Pipeline1_Preprocess_online_SE.sh
    "
