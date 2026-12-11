#!/usr/bin/env bash
set -e

grep -q "hadoop-master" /etc/hosts || echo "172.28.0.10 hadoop-master" >> /etc/hosts
grep -q "hadoop-slave1" /etc/hosts || echo "172.28.0.11 hadoop-slave1" >> /etc/hosts
grep -q "hadoop-slave2" /etc/hosts || echo "172.28.0.12 hadoop-slave2" >> /etc/hosts

/usr/sbin/sshd

exec sleep infinity
