# Terraform Cloud Project : infrastructure AWS avec CI/CD

Projet « Terraform 5 » (parcours Cloud et Réseaux). Plateforme Web hautement disponible sur AWS, décrite en modules Terraform, déployable en dev, test et prod, avec pipeline GitHub Actions.

## 1. Architecture

- VPC réparti sur 2 zones de disponibilité (`us-east-1a` et `us-east-1b`).
- 2 sous-réseaux publics (ALB, NAT Gateway), 2 sous-réseaux privés applicatifs, 2 sous-réseaux privés base de données.
- Internet Gateway pour les sous-réseaux publics, NAT Gateway pour la sortie contrôlée des instances privées.
- Application Load Balancer, Target Group et health checks.
- Launch Template (nginx via `user_data`) et Auto Scaling Group (min 2, max 4) avec politique de scaling CPU.
- RDS MySQL dans un groupe de sous-réseaux privés, mot de passe géré par Secrets Manager.
- Backend Terraform distant : bucket S3 chiffré, versionné, privé, avec verrouillage (`use_lockfile`).

Chaîne de sécurité : Internet, puis Security Group ALB (80/443), puis Security Group applicatif (80 depuis l'ALB uniquement), puis Security Group base de données (3306 depuis l'application uniquement).

## 2. Structure du dépôt

```
.github/workflows/terraform.yml   pipeline CI/CD
modules/{network,security,load-balancer,compute,database}
environments/{dev,test,prod}      un état et des variables par environnement
scripts/bootstrap-backend.sh      création du bucket d'état
docs/                             documentation complémentaire
```

| Environnement | CIDR du VPC | Clé d'état |
|---|---|---|
| dev | 10.20.0.0/16 | `dev/terraform.tfstate` |
| test | 10.30.0.0/16 | `test/terraform.tfstate` |
| prod | 10.40.0.0/16 | `prod/terraform.tfstate` |

## 3. Prérequis

- Terraform >= 1.10 (testé avec 1.16.1), provider AWS `~> 5.0`.
- AWS CLI v2, Git.
- Un compte AWS. Le projet a été réalisé avec un AWS Learner Lab (rôle `voclabs`, région `us-east-1`).
- Environ 1 Go de disque pour le provider AWS. Conseil : `export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"` pour ne le stocker qu'une fois.

## 4. Authentification (sans secret dans Git)

Les identifiants ne sont jamais versionnés.

- En local : `~/.aws/credentials` (ou variables d'environnement `AWS_*`). Dans le Learner Lab, les identifiants sont temporaires (session token) et à renouveler à chaque session.
- Dans le pipeline : secrets du dépôt GitHub `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` et `AWS_SESSION_TOKEN`. L'identité fédérée (OIDC) n'est pas utilisable dans le Learner Lab.
- `terraform.tfvars` est ignoré par Git. Seul `terraform.tfvars.example` (sans secret) est versionné.

Vérification : `aws sts get-caller-identity`.

## 5. Utilisation

### 5.1 Backend (une seule fois)

```bash
./scripts/bootstrap-backend.sh
```

Crée `cloud5-tfstate-<ID_COMPTE>` (versioning, chiffrement AES256, accès public bloqué, TLS obligatoire). Le nom du bucket dans `environments/*/backend.tf` doit correspondre à celui de ton compte.

### 5.2 Déploiement d'un environnement

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Sortie : `alb_url`, `asg_name`, `db_endpoint`, `vpc_id`. L'URL de l'ALB affiche l'hôte, l'identifiant d'instance et la zone.

### 5.3 Destruction (obligatoire après la démonstration)

```bash
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```

## 6. Modules

| Module | Rôle |
|---|---|
| network | VPC, 6 sous-réseaux, IGW, NAT, tables de routage |
| security | 3 Security Groups en chaîne, IAM optionnel |
| load-balancer | ALB, listeners HTTP (HTTPS optionnel), Target Group, health checks |
| compute | Launch Template, `user_data` nginx, ASG, scaling CPU |
| database | RDS MySQL, subnet group, groupe de paramètres, mot de passe Secrets Manager |

## 7. Variables principales

| Variable | Défaut | Description |
|---|---|---|
| `aws_region` | us-east-1 | Région |
| `project_name` | cloud5 | Préfixe de nommage |
| `environment` | dev, test ou prod | Environnement (validé) |
| `owner` | moez | Tag Owner |
| `vpc_cidr` | 10.20.0.0/16 | Bloc réseau (change par environnement) |
| `instance_type` | t3.micro | Type d'instance |
| `min_size` / `max_size` | 2 / 4 | Capacité de l'ASG |
| `db_instance_class` | db.t3.micro | Classe RDS |
| `create_instance_profile` | true | `false` si IAM est restreint (Learner Lab) |
| `existing_instance_profile_name` | null | Profil existant (ex. `LabInstanceProfile`) |

Outputs : `alb_url`, `asg_name`, `db_endpoint`, `vpc_id`. Tags communs : `Project`, `Environment`, `Owner`, `ManagedBy`.

## 8. CI/CD (GitHub Actions)

Fichier : `.github/workflows/terraform.yml`.

- À chaque Pull Request et push sur `main` : `terraform fmt -check -recursive`, puis pour dev, test et prod : `init`, `validate`, `plan`. Le résumé du plan est affiché dans le run et le `plan.txt` est publié en artefact.
- `apply` : uniquement par déclenchement manuel (*Run workflow*), depuis `main`, avec la case « Appliquer le plan » cochée. Il passe par un GitHub Environment : relecteur obligatoire pour test et prod, et prod limité à la branche `main`.
- Le pipeline utilise `terraform.tfvars.example` comme variables (sans secret).

## 9. Tests réalisés (environnement dev)

| Test | Résultat |
|---|---|
| fmt, validate, plan | OK (local et pipeline), 40 ressources |
| Accès Web | Page de l'ALB disponible |
| Répartition | 5 requêtes sur chaque instance, 2 zones |
| Panne | Instance arrêtée : service maintenu (quelques erreurs transitoires au début), instance remplacée par l'ASG |
| Auto Scaling | 2 vers 3 vers 2 instances |
| Sécurité DB | Non accessible publiquement, port 3306 refusé depuis Internet |
| Destruction | 40 ressources supprimées, plus aucune ressource facturée |

## 10. Coûts

Ressources facturées à l'heure : NAT Gateway, Application Load Balancer, RDS, instances EC2 et IP élastique. Un environnement déployé doit être détruit dès la démonstration terminée. Estimation détaillée : `docs/`.

## 11. Limites connues

- Le module `storage` (S3 applicatif) n'est pas implémenté : dans le Learner Lab, la ressource `aws_s3_bucket` échoue (restriction sur `s3:GetBucketObjectLockConfiguration`).
- Le bucket d'état est créé par un script AWS CLI, car Terraform ne peut pas créer son propre backend (problème de l'œuf et de la poule).
- La création de rôles IAM est interdite dans le Learner Lab : on utilise `LabInstanceProfile`. Sur un compte standard, `create_instance_profile = true` crée un rôle limité à SSM.
- Une seule NAT Gateway (économie de coût), donc un point de défaillance pour la sortie Internet des instances privées.
- HTTP uniquement par défaut (HTTPS prévu dans le module, non activé sans certificat).
- Les environnements test et prod sont validés par `plan` (40 ressources) mais n'ont pas été déployés.
- Identifiants du lab temporaires : les secrets GitHub doivent être renouvelés à chaque session.

## 12. Dépannage

| Problème | Solution |
|---|---|
| `ExpiredToken` ou `Could not load credentials` | Relancer le lab, mettre à jour `~/.aws/credentials` et les 3 secrets GitHub |
| `InvalidParameterValue` sur la description d'un Security Group | Pas d'apostrophe ni d'accent dans les descriptions (caractères autorisés : `a-zA-Z0-9. _-:/()#,@[]+=&;{}!$*`) |
| `No space left on device` | Utiliser `TF_PLUGIN_CACHE_DIR`, supprimer les `.terraform` inutiles |
| Erreur de verrou d'état | Vérifier qu'aucun autre `apply` ne tourne, puis `terraform force-unlock <ID>` |
| `502` ou `503` juste après l'apply | Attendre 2 à 5 minutes que les instances passent `healthy` |
| `apply` partiel après une erreur | Corriger puis relancer `plan` et `apply` : Terraform ne crée que ce qui manque |
