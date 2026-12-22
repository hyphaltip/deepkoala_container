# OCI counterpart of deepkoala.def (same base, same env file, same install script, same PATH).
# Build: docker build -t deepkoala_container:$(cat VERSION) .
# Run:   docker run --rm --gpus all -v /path/to/deepkoala_models:/opt/deepkoala/resources -v "$PWD":/data \
#            deepkoala_container:0.4-beta deepkoala -i proteins.faa -o out.csv
FROM continuumio/miniconda3

ARG DEEPKOALA_VERSION=0.4-beta

COPY deepkoala.yml install_deepkoala.sh /opt/

RUN conda env create -f /opt/deepkoala.yml \
    && PATH="/opt/conda/envs/deepkoala/bin:${PATH}" bash /opt/install_deepkoala.sh "${DEEPKOALA_VERSION}" \
    && conda list -n deepkoala > /opt/deepkoala_conda_list.txt \
    && conda clean --all -y \
    && rm -rf /opt/deepkoala.yml /opt/install_deepkoala.sh /root/.cache/pip

ENV PATH="/usr/local/bin:/opt/conda/envs/deepkoala/bin:${PATH}" \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PYTHONNOUSERSITE=1

WORKDIR /data

LABEL org.opencontainers.image.title="deepkoala"
LABEL org.opencontainers.image.description="DeepKOALA ${DEEPKOALA_VERSION} (pinned Git tag) on PyTorch 2.9.0: KEGG Orthology assignment. Models not included."
LABEL org.opencontainers.image.version="${DEEPKOALA_VERSION}"
LABEL org.opencontainers.image.source="https://github.com/zhaoxi120/deepkoala"
LABEL org.opencontainers.image.authors="jason.stajich@ucr.edu"

CMD ["bash"]
