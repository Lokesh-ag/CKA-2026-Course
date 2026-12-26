# common.sh: one helper used by all the parts (Day 9, CKA 2026 course)
e() { docker exec etcd etcdctl "$@"; }
