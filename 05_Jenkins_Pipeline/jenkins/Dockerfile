# Jenkins controller that runs the Robot tests with `docker build`.
#
# Base images come from Docker Hub (override with JENKINS_IMAGE / DOCKER_CLI_IMAGE).
ARG JENKINS_IMAGE=jenkins/jenkins:lts-jdk21
ARG DOCKER_CLI_IMAGE=docker:27-cli

FROM ${DOCKER_CLI_IMAGE} AS dockercli

FROM ${JENKINS_IMAGE}
# Docker CLI + buildx so pipelines can run `docker build --output`
COPY --from=dockercli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=dockercli /usr/local/libexec/docker/cli-plugins/docker-buildx /usr/local/libexec/docker/cli-plugins/docker-buildx

COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

# Configure Jenkins from YAML (users, credentials, job) and skip the setup wizard
COPY casc/ /usr/share/jenkins/casc/
ENV CASC_JENKINS_CONFIG=/usr/share/jenkins/casc/jenkins.yaml
# Empty CSP lets Robot's log.html/report.html run their JavaScript inside Jenkins
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false -Dhudson.model.DirectoryBrowserSupport.CSP="
