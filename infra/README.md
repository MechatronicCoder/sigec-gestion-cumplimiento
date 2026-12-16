# Infraestructura como código (Terraform + Azure)

Toda la infraestructura de SIGEC se crea con Terraform. Nada se configura a mano en el portal.

## Estructura

```text
infra/
├── bootstrap/            Storage Account del estado remoto (se aplica una sola vez)
├── compartido/           MySQL (una base por ambiente) e identidad de GitHub Actions
├── modules/
│   ├── mysql/            Servidor MySQL Flexible y sus bases
│   ├── log_analytics/    Logs y métricas (fuente de Grafana)
│   ├── identity/         Managed Identity de la app
│   ├── key_vault/        Key Vault con RBAC y secretos
│   ├── container_apps/   Container Apps Environment + Container App
│   └── stack/            Compone los módulos y arma los nombres de un ambiente
└── envs/
    ├── dev/              dev.tfvars
    ├── test/             test.tfvars
    └── prod/             prod.tfvars
```

- **Nomenclatura de Azure:** `<tipo>-<workload>-<entorno>-<región>-<instancia>`, por ejemplo `rg-sigec-dev-eastus2-001`. Ningún nombre está escrito a mano en los recursos: los arma `modules/stack` a partir de las variables.
- **Secretos:** el `APP_KEY` de Laravel, la contraseña de MySQL y la de los usuarios iniciales las genera Terraform. La Container App las lee del Key Vault con su Managed Identity.
- **Estado remoto:** cada ambiente guarda su `tfstate` en el Storage Account creado por `bootstrap/`.
- **Sin datos sensibles en el repo:** la suscripción llega por la variable de entorno `ARM_SUBSCRIPTION_ID`. Los `.tfvars` de cada ambiente solo tienen valores no sensibles.

## Requisitos

- Terraform 1.8 o superior y Azure CLI
- `az login` hecho en la suscripción del proyecto

## Uso (PowerShell)

```powershell
# 1. Suscripción (una vez por terminal)
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)

# 2. Estado remoto (solo la primera vez en todo el proyecto)
cd infra/bootstrap
terraform init
terraform apply
#    Genera envs/<ambiente>/backend.hcl con los datos del Storage Account

# 3. Recursos compartidos (solo la primera vez)
cd ../compartido
terraform init -backend-config=backend.hcl
terraform apply
terraform output -raw github_client_id   # valor del secreto AZURE_CLIENT_ID en GitHub
```

Los ambientes los aplica el pipeline de CD (`.github/workflows/cd.yml`): `develop` despliega en dev y test, y `main` en prod con aprobación. No hace falta ejecutarlos a mano.

```powershell
# Contraseña de los usuarios iniciales de un ambiente
az keyvault secret show --vault-name <key vault del ambiente> --name clave-inicial --query value -o tsv

# Apagar MySQL cuando no se use (solo se paga el disco)
az mysql flexible-server stop -g rg-sigec-shared-eastus2-001 -n mysql-sigec-shared-eastus2-001
```

> El estado de `bootstrap/` es local (`bootstrap/terraform.tfstate`, fuera de Git). No lo borres mientras exista el Storage Account del estado remoto.
