FROM base:latest

USER hadoophieungo
WORKDIR /home/hadoophieungo

COPY --chown=hadoophieungo:hadoophieungo config/worker/hdfs-site.xml ${HADOOP_CONF_DIR}/hdfs-site.xml