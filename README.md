# deepkoala_container

Apptainer and Docker image of **DeepKOALA v0.4-beta** (pinned Git tag) on **PyTorch 2.9.0** (CUDA 12.8 build).
DeepKOALA assigns KEGG Orthology (KO) numbers to proteins with a small GRU network.
Upstream: https://github.com/zhaoxi120/deepkoala (MIT). Paper: https://doi.org/10.1093/bib/bbag445

This version is a pre-release. DeepKOALA is not on PyPI or conda, so the build clones the tag and
checks the commit. The build records every package in `/opt/deepkoala_conda_list.txt`.

The models are not in the image. KEGG publishes them at `https://www.genome.jp/ftp/db/deepkoala/<YYYYMM>/`,
and KEGG terms cover the KO definitions. Bind the folder that holds the `<YYYYMM>` folders to
`/opt/deepkoala/resources`. On the UCR HPCC: `/srv/projects/db/deepkoala`.

## Build

GitHub Actions builds the Docker image on every push to `main` and pushes it to
`ghcr.io/hyphaltip/deepkoala_container:0.4-beta` (and `:latest`).
On the HPCC, convert the OCI image to a SIF:

    ./pull_sif.sh

To build from the definition file instead: `apptainer build --fakeroot deepkoala-0.4-beta.sif deepkoala.def`.

## Test

    ./smoke_test.sh deepkoala-0.4-beta.sif /srv/projects/db/deepkoala 202612

## Use

    module load apptainer
    apptainer exec --nv --bind /srv/projects/db/deepkoala:/opt/deepkoala/resources deepkoala-0.4-beta.sif \
        deepkoala -i proteins.faa -o proteins.deepkoala.csv -d 202612 --detail

- `--detail` columns: `name, predict_label, probability, threshold, annotate`. `*` = at or above the KO's threshold.
- Name the model with `-d`. The default takes the newest folder, so results could change when a model is added.
- Remove a trailing `*` from proteins first: the program reads it as an unknown residue.
- One KO per protein by default (`--topk` or `--multi` for more). `--multi` also needs KOfam profiles.

## Docker

    docker build -t deepkoala_container:$(cat VERSION) .
