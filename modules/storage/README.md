# Module `storage` (non implémenté)

Ce module est prévu par l'énoncé (bucket S3 avec versioning, chiffrement et règles de cycle de vie) mais **n'est pas déployé dans ce projet**.

## Raison

Dans le AWS Learner Lab, la ressource Terraform `aws_s3_bucket` échoue : le fournisseur lit la configuration Object Lock du bucket (`s3:GetBucketObjectLockConfiguration`), action refusée par la politique du lab. Le bucket ne peut donc pas être géré par Terraform dans cet environnement.

## Contournement existant

Le bucket d'état Terraform (chiffré, versionné, privé, TLS obligatoire) est créé par `scripts/bootstrap-backend.sh` avec l'AWS CLI.

## Piste sur un compte standard

Un module avec `aws_s3_bucket`, `aws_s3_bucket_versioning`, `aws_s3_bucket_server_side_encryption_configuration`, `aws_s3_bucket_public_access_block` et `aws_s3_bucket_lifecycle_configuration`, appelé depuis `environments/*/main.tf`.
