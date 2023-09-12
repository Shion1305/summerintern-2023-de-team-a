ssh -i .ssh/churastore-key.pem -N -L 3306:churastore-db-instance-1.c3aii0qnykhw.ap-northeast-1.rds.amazonaws.com:3306 ec2-user@18.183.145.39
mysql -h 127.0.0.1 -P 3306 -u admin -p