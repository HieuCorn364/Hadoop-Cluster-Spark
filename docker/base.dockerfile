ARG HADOOP_VERSION=3.4.1
ARG SPARK_VERSION=3.5.6

# Base Image
FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    openjdk-11-jdk \
    wget \
    ssh \
    openssh-server \
    dos2unix \
    vim \
    sudo \
    telnet \
    iputils-ping && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN useradd --disabled-password --gecos "" --shell /bin/bash -m hadoophieungo && \
    usermod -aG sudo hadoophieungo && \
    echo "hadoophieungo ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER hadoophieungo
WORKDIR /home/hadoophieungo

ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
ENV HADOOP_VERSION=${HADOOP_VERSION}
ENV SPARK_VERSION=${SPARK_VERSION}
ENV HADOOP_HOME=/home/hadoophieungo/hadoop
ENV SPARK_HOME=/home/hadoophieungo/spark
ENV HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop
ENV PATH=${PATH}:${HADOOP_HOME}/bin:${HADOOP_HOME}/sbin:${SPARK_HOME}/bin:${SPARK_HOME}/sbin

ENV HADOOP_MAPRED_HOME=${HADOOP_HOME}
ENV HADOOP_COMMON_HOME=${HADOOP_HOME}
ENV HADOOP_HDFS_HOME=${HADOOP_HOME}
ENV HADOOP_YARN_HOME=${HADOOP_HOME}
ENV HADOOP_COMMON_LIB_NATIVE_DIR=${HADOOP_HOME}/lib/native
ENV HADOOP_OPTS="-Djava.library.path=${HADOOP_HOME}/lib/native"
ENV SPARK_DIST_CLASSPATH_FIRST=true
ENV SPARK_DIST_CLASSPATH=$(hadoop classpath)

# Install Hadoop
RUN wget "https://dlcdn.apache.org/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz" && \
    tar -xzf "hadoop-${HADOOP_VERSION}.tar.gz" && \
    mv "hadoop-${HADOOP_VERSION}" hadoop && \
    rm "hadoop-${HADOOP_VERSION}.tar.gz"

# Install Spark
RUN wget "https://dlcdn.apache.org/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-without-hadoop.tgz" && \
    tar -xzf "spark-${SPARK_VERSION}-bin-without-hadoop.tgz" && \
    mv "spark-${SPARK_VERSION}-bin-without-hadoop" spark && \
    rm "spark-${SPARK_VERSION}-bin-without-hadoop.tgz"

# Cập nhật JAVA_HOME cho Hadoop
RUN echo "export JAVA_HOME=${JAVA_HOME}" >> ${HADOOP_HOME}/etc/hadoop/hadoop-env.sh

# Cài đặt SSH Key
RUN ssh-keygen -t rsa -P '' -f /home/hadoophieungo/.ssh/id_rsa && \
    cat /home/hadoophieungo/.ssh/id_rsa.pub >> /home/hadoophieungo/.ssh/authorized_keys && \
    chmod 600 /home/hadoophieungo/.ssh/authorized_keys

COPY --chown=hadoophieungo:hadoophieungo config/base/core-site.xml ${HADOOP_CONF_DIR}/core-site.xml
COPY --chown=hadoophieungo:hadoophieungo config/base/mapred-site.xml ${HADOOP_CONF_DIR}/mapred-site.xml
COPY --chown=hadoophieungo:hadoophieungo config/base/yarn-site.xml ${HADOOP_CONF_DIR}/yarn-site.xml

USER root

COPY --chown=hadoophieungo:hadoophieungo config/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT [ "/entrypoint.sh" ]