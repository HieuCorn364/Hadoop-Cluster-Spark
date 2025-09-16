FROM base:latest

USER hadoophieungo
WORKDIR /home/hadoophieungo

# Chỉ cần copy các file cấu hình của master
COPY --chown=hadoophieungo:hadoophieungo config/master/hdfs-site.xml ${HADOOP_CONF_DIR}/hdfs-site.xml
COPY --chown=hadoophieungo:hadoophieungo config/master/workers ${HADOOP_CONF_DIR}/workers