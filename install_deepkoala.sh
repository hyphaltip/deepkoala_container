#!/usr/bin/env bash
# Install DeepKOALA from its pinned Git tag into /opt/deepkoala. Used by the Dockerfile and deepkoala.def.
# The program reads models from <code dir>/resources/<YYYYMM>, so it runs from /opt/deepkoala and
# resources/ is left empty as a bind point. The bundled 202502 model and KO definitions are removed:
# KEGG terms, not the MIT license, cover the KO data, and this image is public.
# Usage: install_deepkoala.sh <version>
set -euo pipefail
VERSION="$1"
COMMIT=8f4ba21d1fd0c45db9c9fc89967ba252e0d19478   # tag v0.4-beta
git clone -q --depth 1 --branch "v${VERSION}" https://github.com/zhaoxi120/deepkoala /opt/deepkoala
if [ "$(git -C /opt/deepkoala rev-parse HEAD)" != "$COMMIT" ]; then
    echo "tag v${VERSION} is not commit ${COMMIT}" >&2
    exit 1
fi
rm -rf /opt/deepkoala/.git /opt/deepkoala/resources /opt/deepkoala/tests /opt/deepkoala/figures
mkdir /opt/deepkoala/resources
echo "$VERSION $COMMIT" > /opt/deepkoala/BUILD_VERSION
cat > /usr/local/bin/deepkoala <<'WRAPPER'
#!/bin/sh
export PYTHONPATH="/opt/deepkoala${PYTHONPATH:+:$PYTHONPATH}"
exec /opt/conda/envs/deepkoala/bin/python -m deepkoala.cli "$@"
WRAPPER
chmod 755 /usr/local/bin/deepkoala
