#!/bin/bash

###
# Инициализация БД в шардированном кластере MongoDB
# Вставляем 1000 тестовых документов в коллекцию helloDoc базы somedb
###

echo "Waiting for mongos router to be ready..."
sleep 5

docker compose exec -T mongos_router1 mongosh --port 27020 --quiet<<EOF
use somedb
for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})
EOF

echo "Database initialized successfully."
