# GitHub Actions Deployment Setup

This repository contains a GitHub Actions workflow that automatically builds and deploys your .NET application as a container to Azure App Service.

## Prerequisites

Before the workflow can run successfully, you need to configure the following GitHub secrets and variables:

### Required GitHub Secrets

1. **AZURE_CREDENTIALS** - Azure service principal credentials for authentication

   To create this secret:

   ```bash
   # Create a service principal with contributor access to your resource group
   az ad sp create-for-rbac --name "github-actions-sp" \
     --role contributor \
     --scopes /subscriptions/{subscription-id}/resourceGroups/{resource-group-name} \
     --json-auth
   ```

   Copy the entire JSON output and paste it as the value for the `AZURE_CREDENTIALS` secret.

### Required GitHub Variables

1. **AZURE_CONTAINER_REGISTRY_NAME** - The name of your Azure Container Registry (without .azurecr.io)
   - For this project: `acr7i3qtw42mmr22`

2. **AZURE_APP_SERVICE_NAME** - The name of your Azure App Service
   - For this project: `app-zavastore-dev-7i3qtw42mmr22`

### How to Configure Secrets and Variables

1. Go to your GitHub repository
2. Click on **Settings** → **Secrets and variables** → **Actions**
3. Add the secret under the **Secrets** tab
4. Add the variables under the **Variables** tab

### Service Principal Permissions

The service principal needs the following permissions:
- **Contributor** role on the resource group (for App Service deployment)
- **AcrPush** role on the Azure Container Registry (for pushing container images)

To assign the ACR role:
```bash
az role assignment create \
  --assignee {service-principal-client-id} \
  --role AcrPush \
  --scope /subscriptions/{subscription-id}/resourceGroups/rg-zavastore-dev-westus3/providers/Microsoft.ContainerRegistry/registries/acr7i3qtw42mmr22
```

## Workflow Behavior

The workflow triggers on:
- Push to `main` branch (only when files in `src/` directory change)
- Pull requests to any branch
- Manual trigger via GitHub UI

The workflow will:
1. Build your .NET application as a Docker container
2. Push the container to your Azure Container Registry
3. Deploy the container to your Azure App Service

## Finding Your Resource Names

You can find your resource names by running:
```bash
# List your resource groups
az group list --output table

# List resources in your resource group
az resource list --resource-group rg-zavastore-dev-westus3 --output table
```

Look for resources with types:
- `Microsoft.ContainerRegistry/registries` (for ACR name)
- `Microsoft.Web/sites` (for App Service name)

## Quick Setup Commands

For your current deployment, use these values:
- Resource Group: `rg-zavastore-dev-westus3`
- ACR Name: `acr7i3qtw42mmr22`
- App Service Name: `app-zavastore-dev-7i3qtw42mmr22`
- Subscription ID: `08608efd-deb6-42fa-8c1b-3bb2919b41cc`

Create the service principal:
```bash
az ad sp create-for-rbac --name "github-actions-zavastore" \
  --role contributor \
  --scopes /subscriptions/08608efd-deb6-42fa-8c1b-3bb2919b41cc/resourceGroups/rg-zavastore-dev-westus3 \
  --json-auth
```

Assign ACR push permissions (replace {service-principal-client-id} with the appId from above):
```bash
az role assignment create \
  --assignee {service-principal-client-id} \
  --role AcrPush \
  --scope /subscriptions/08608efd-deb6-42fa-8c1b-3bb2919b41cc/resourceGroups/rg-zavastore-dev-westus3/providers/Microsoft.ContainerRegistry/registries/acr7i3qtw42mmr22
```
