FROM base:latest

USER hadoophieungo
WORKDIR /home/hadoophieungo

COPY --chown=hadoophieungo:hadoophieungo config/client/spark-defaults.conf ${SPARK_HOME}/conf/spark-defaults.conf
