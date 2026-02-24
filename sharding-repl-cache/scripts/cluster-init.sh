#!/bin/bash

set -e  # остановка при любой ошибке

docker compose up -d

echo "Ожидание готовности контейнеров (40 секунд)..."
sleep 40

echo "1. Инициализация конфигурационного replica set (configReplSet)..."
docker compose exec -T configSrv1 mongosh --port 27017 <<EOF
rs.initiate({
  _id: "configReplSet",
  configsvr: true,
  members: [
    { _id: 0, host: "configSrv1:27017" },
    { _id: 1, host: "configSrv2:27017" },
    { _id: 2, host: "configSrv3:27017" }
  ]
});
EOF

echo "Ожидание выборов primary (15 секунд)..."
sleep 15

echo "2. Инициализация replica set для shard1..."
docker compose exec -T shard11 mongosh --port 27018 <<EOF
rs.initiate({
  _id: "shard1",
  members: [
    { _id: 0, host: "shard11:27018" },
    { _id: 1, host: "shard12:27028" },
    { _id: 2, host: "shard13:27038" }
  ]
});
EOF

sleep 5

echo "3. Инициализация replica set для shard2..."
docker compose exec -T shard21 mongosh --port 27019 <<EOF
rs.initiate({
  _id: "shard2",
  members: [
    { _id: 0, host: "shard21:27019" },
    { _id: 1, host: "shard22:27029" },
    { _id: 2, host: "shard23:27039" }
  ]
});
EOF

sleep 5

echo "4. Добавление шардов через роутер mongos_router1..."
docker compose exec -T mongos_router1 mongosh --port 27020 <<EOF
sh.addShard("shard1/shard11:27018,shard12:27028,shard13:27038");
sh.addShard("shard2/shard21:27019,shard22:27029,shard23:27039");
EOF

sleep 1

echo "5. Включение шардирования для базы somedb и коллекции helloDoc..."
docker compose exec -T mongos_router1 mongosh --port 27020 <<EOF
sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name": "hashed" });
EOF

sleep 1

echo "6. Заполнение тестовыми данными (1000 документов)..."
docker compose exec -T mongos_router1 mongosh --port 27020 --quiet<<EOF
use somedb
for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})
EOF

echo "Инициализация кластера успешно завершена"
