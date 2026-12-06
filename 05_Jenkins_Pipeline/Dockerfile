# Robot Framework test image for the Jenkins pipeline.
# Build context = this folder (05_Jenkins_Pipeline):
#   docker build --target robot_report --output type=local,dest=results .
#
# Stages:
#   base         Python + Robot libraries + headless Chromium (for Q2 web tests)
#   robot_test   copy testscript/ (Q1, Q2, Q3) and run robot
#   robot_report only the result files (exported with --output)

ARG ROBOT_BASE_IMAGE=python:3.12-slim

FROM ${ROBOT_BASE_IMAGE} AS base
RUN apt-get update \
 && apt-get install -y --no-install-recommends chromium chromium-driver \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /work
COPY requirements.txt .
RUN python3 -m venv /opt/robot \
 && /opt/robot/bin/pip install --no-cache-dir -r requirements.txt
ENV PATH="/opt/robot/bin:${PATH}"

FROM base AS robot_test
COPY testscript/ testscript/
COPY robot-ci.args .
# Change per build (e.g. BUILD_NUMBER) so tests always re-run instead of using cache
ARG CACHE_BUST=0
# Optional tag to run only some tests (q1, q2, q3); empty = all
ARG INCLUDE_TAG=
# robot exits with the number of failed tests; keep the build going and save the code
RUN echo "run ${CACHE_BUST}" && mkdir -p /results \
 && set +e; \
    robot --argumentfile robot-ci.args --outputdir /results --xunit xunit.xml \
          ${INCLUDE_TAG:+--include "$INCLUDE_TAG"} testscript; \
    echo $? > /results/robot_rc.txt; \
    exit 0

FROM scratch AS robot_report
COPY --from=robot_test /results/ /
