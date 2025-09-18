# File: docker/master.dockerfile
FROM base:latest

USER hadoophieungo
WORKDIR /home/hadoophieungo

COPY --chown=hadoophieungo:hadoophieungo config/master/hdfs-site.xml ${HADOOP_CONF_DIR}/hdfs-site.xml
COPY --chown=hadoophieungo:hadoophieungo config/master/workers ${HADOOP_CONF_DIR}/workers

# --- THÊM DÒNG NÀY ---
USER root