CREATE USER IF NOT EXISTS 'wso2user'@'%' IDENTIFIED BY 'wso2pass123';
GRANT ALL PRIVILEGES ON apim_db.* TO 'wso2user'@'%';
GRANT ALL PRIVILEGES ON apim_shared_db.* TO 'wso2user'@'%';

CREATE USER IF NOT EXISTS 'springuser'@'%' IDENTIFIED BY 'springpass123';
GRANT ALL PRIVILEGES ON orders_db.* TO 'springuser'@'%';
GRANT ALL PRIVILEGES ON integration_db.* TO 'springuser'@'%';

FLUSH PRIVILEGES;