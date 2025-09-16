#!/bin/bash

# Bất kỳ node nào cũng cần ssh để Hadoop master điều khiển
service ssh start

# Dựa vào biến HADOOP_NODE_TYPE để quyết định vai trò
if [ "$HADOOP_NODE_TYPE" == "master" ]; then
  echo ">>> DANG KHOI DONG MASTER NODE..."
  
  # Chỉ format HDFS ở lần chạy đầu tiên
  # Chạy lệnh với quyền của user 'hadoophieungo'
  if [ ! -d "/home/hadoophieungo/hadoop-data/dfs/name/current" ]; then
    echo "Formatting HDFS NameNode..."
    su - hadoophieungo -c "$HADOOP_HOME/bin/hdfs namenode -format"
  fi
  
  # Khởi động các dịch vụ của Hadoop master
  # Chạy lệnh với quyền của user 'hadoophieungo'
  su - hadoophieungo -c "$HADOOP_HOME/sbin/start-dfs.sh"
  su - hadoophieungo -c "$HADOOP_HOME/sbin/start-yarn.sh"

  su - hadoophieungo -c "$HADOOP_HOME/bin/hdfs dfs -mkdir -p /spark-logs"

elif [ "$HADOOP_NODE_TYPE" == "worker" ]; then
  echo ">>> DANG KHOI DONG WORKER NODE..."
  # Worker không cần làm gì cả, master sẽ tự khởi động dịch vụ trên worker thông qua SSH.
  # Nó chỉ cần chạy và chờ lệnh từ master.

elif [ "$HADOOP_NODE_TYPE" == "client" ]; then
  echo ">>> DANG KHOI DONG CLIENT NODE..."
  # Client cũng không cần chạy dịch vụ nền nào.
fi

# Lệnh cuối cùng để giữ container chạy mãi mãi
# và để bạn có thể dùng "docker exec" truy cập vào
tail -f /dev/null