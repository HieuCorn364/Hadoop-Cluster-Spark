#!/bin/bash
# File: config/entrypoint.sh

# Chạy với quyền root, không cần sudo nữa vì entrypoint đã chạy với root
mkdir -p /run/sshd
chmod 755 /run/sshd
service ssh start

if [ "$HADOOP_NODE_TYPE" == "master" ]; then
  echo ">>> MASTER NODE: Waiting for SSH on all workers to be ready..."
  
  ALL_NODES="master $(cat ${HADOOP_HOME}/etc/hadoop/workers)"
  
  for node in ${ALL_NODES}; do
    echo "Checking SSH on: ${node}"
    until ssh-keyscan ${node} 2>/dev/null; do
      echo "SSH on ${node} is not ready yet, waiting 2 seconds..."
      sleep 2
    done
    echo "SSH on ${node} is ready."
  done
  
  echo ">>> ALL NODES ARE READY. Starting Hadoop cluster..."
  
  if [ ! -d "/home/hadoophieungo/hadoop-data/dfs/name/current" ]; then
    echo "Formatting HDFS NameNode..."
    sudo -u hadoophieungo $HADOOP_HOME/bin/hdfs namenode -format
  fi
  
  sudo -u hadoophieungo $HADOOP_HOME/sbin/start-dfs.sh
  sudo -u hadoophieungo $HADOOP_HOME/sbin/start-yarn.sh
  sudo -u hadoophieungo $HADOOP_HOME/bin/hdfs dfs -mkdir -p /spark-logs

elif [ "$HADOOP_NODE_TYPE" == "worker" ]; then
  echo ">>> WORKER NODE is running and waiting for commands from master."

elif [ "$HADOOP_NODE_TYPE" == "client" ]; then
  echo ">>> CLIENT NODE is running."
fi

echo ">>> Container is running. Use 'docker exec -it <container_name> bash' to access."
tail -f /dev/null