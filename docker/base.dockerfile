FROM ubuntu:22.04

# --- THAY ĐỔI ---
# Hardcode các phiên bản để phù hợp với URL tải xuống mới
ARG HADOOP_VERSION=3.4.1
ARG SPARK_VERSION=3.5.6

# Chạy với quyền root để cài đặt các gói cần thiết
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    openjdk-11-jdk \
    wget \
    ssh \
    openssh-server \
    sudo \
    iputils-ping && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Tạo user 'hadoophieungo' và cấp quyền sudo không cần mật khẩu
RUN adduser --disabled-password --gecos "" hadoophieungo && \
    usermod -aG sudo hadoophieungo && \
    echo "hadoophieungo ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Chuyển sang user 'hadoophieungo' cho các tác vụ của user
USER hadoophieungo
WORKDIR /home/hadoophieungo

# Thiết lập các biến môi trường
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

# --- THAY ĐỔI ---
# Tải và cài đặt Hadoop với URL mới
RUN wget "https://dlcdn.apache.org/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz" && \
    tar -xzf "hadoop-${HADOOP_VERSION}.tar.gz" && \
    mv "hadoop-${HADOOP_VERSION}" hadoop && \
    rm "hadoop-${HADOOP_VERSION}.tar.gz"

# Tải và cài đặt Spark với URL mới
RUN wget "https://dlcdn.apache.org/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-without-hadoop.tgz" && \
    tar -xzf "spark-${SPARK_VERSION}-bin-without-hadoop.tgz" && \
    mv "spark-${SPARK_VERSION}-bin-without-hadoop" spark && \
    rm "spark-${SPARK_VERSION}-bin-without-hadoop.tgz"

# Cập nhật JAVA_HOME cho Hadoop
RUN echo "export JAVA_HOME=${JAVA_HOME}" >> ${HADOOP_HOME}/etc/hadoop/hadoop-env.sh

# Ghi các biến môi trường vào .bashrc của hadoophieungo để đảm bảo chúng luôn được tải
RUN echo '' >> /home/hadoophieungo/.bashrc && \
    echo '# Hadoop and Spark Environment Variables' >> /home/hadoophieungo/.bashrc && \
    echo 'export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64' >> /home/hadoophieungo/.bashrc && \
    echo 'export HADOOP_HOME=/home/hadoophieungo/hadoop' >> /home/hadoophieungo/.bashrc && \
    echo 'export SPARK_HOME=/home/hadoophieungo/spark' >> /home/hadoophieungo/.bashrc && \
    echo 'export HADOOP_CONF_DIR=$HADOOP_HOME/etc/hadoop' >> /home/hadoophieungo/.bashrc && \
    echo 'export PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$SPARK_HOME/bin' >> /home/hadoophieungo/.bashrc && \
    echo 'export SPARK_DIST_CLASSPATH=$(hadoop classpath)' >> /home/hadoophieungo/.bashrc


# Cài đặt SSH Key cho 'hadoophieungo'
RUN ssh-keygen -t rsa -P '' -f /home/hadoophieungo/.ssh/id_rsa && \
    cat /home/hadoophieungo/.ssh/id_rsa.pub >> /home/hadoophieungo/.ssh/authorized_keys && \
    chmod 600 /home/hadoophieungo/.ssh/authorized_keys

# Copy các file cấu hình và đảm bảo chúng thuộc sở hữu của 'hadoophieungo'
COPY --chown=hadoophieungo:hadoophieungo config/base/core-site.xml ${HADOOP_CONF_DIR}/core-site.xml
COPY --chown=hadoophieungo:hadoophieungo config/base/mapred-site.xml ${HADOOP_CONF_DIR}/mapred-site.xml
COPY --chown=hadoophieungo:hadoophieungo config/base/yarn-site.xml ${HADOOP_CONF_DIR}/yarn-site.xml

# Chuyển về root để cài đặt và ra lệnh cho ENTRYPOINT
USER root

COPY --chown=root:root config/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT [ "/entrypoint.sh" ]