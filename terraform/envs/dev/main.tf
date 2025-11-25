terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.40"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.40"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Beta provider needed for Discovery Engine
provider "google-beta" {
  project = var.project_id
  region  = var.region
}

locals {
  location      = var.region
  ar_repo_name  = "connectors"
  data_store_id = "retail-search-ds"
  collection_id = "default_collection"
}

module "networking" {
  source         = "/home/akaolisa/vertex-retail-search-full/terraform/modules/networking"
  project_id     = var.project_id
  region         = var.region
  vpc_name       = "retail-vpc"
  subnet_cidr    = "10.10.0.0/24"
  connector_name = "svpc-retail"
  connector_cidr = "10.8.0.0/28"
}

module "security" {
  source     = "/home/akaolisa/vertex-retail-search-full/terraform/modules/security"
  project_id = var.project_id
  location   = var.region
}

module "iam" {
  source     = "/home/akaolisa/vertex-retail-search-full/terraform/modules/iam"
  project_id = var.project_id
}

module "data_plane" {
  source        = "/home/akaolisa/vertex-retail-search-full/terraform/modules/data-plane"
  project_id    = var.project_id
  location      = var.region
  kms_key_id    = module.security.kms_key_id
  run_sa_email  = module.iam.run_sa_email
  ar_repo_name  = "connectors"
  vpc_connector = module.networking.serverless_vpc_connector

  connectors = {
    confluence = {
      image               = "${var.region}-docker.pkg.dev/${var.project_id}/connectors/confluence-pull:latest"
      config_secret_id    = "confluence-config"
      config_filename     = "confluence.yaml"
      initial_secret_data = <<-YAML
        source: confluence
        base_url: https://confluence.atlassian.com
        auth:
          method: none
        crawl:
          limit: 20
      YAML
    }
    jira = {
      image               = "${var.region}-docker.pkg.dev/${var.project_id}/connectors/jira-pull:latest"
      config_secret_id    = "jira-config"
      config_filename     = "jira.yaml"
      initial_secret_data = <<-YAML
        source: jira
        base_url: https://issues.apache.org/jira
        auth:
          method: none
        crawl:
          limit: 25
      YAML
    }
    bitbucket = {
      image               = "${var.region}-docker.pkg.dev/${var.project_id}/connectors/bitbucket-pull:latest"
      config_secret_id    = "bitbucket-config"
      config_filename     = "bitbucket.yaml"
      initial_secret_data = <<-YAML
        source: bitbucket
        auth:
          method: none
        crawl:
          org: atlassian
          limit: 10
      YAML
    }
    nero = {
      image               = "${var.region}-docker.pkg.dev/${var.project_id}/connectors/nero-pull:latest"
      config_secret_id    = "nero-config"
      config_filename     = "nero.yaml"
      initial_secret_data = <<-YAML
        source: nero
        auth:
          method: none
        crawl:
          limit: 10
      YAML
    }
  }
}




# envs/dev/main.tf  (module block)
module "discovery_engine" {
  source        = "/home/akaolisa/vertex-retail-search-full/terraform/modules/discovery-engine"
  project_id    = var.project_id
  location      = "global"
  data_store_id = "retail-search-ds-2025-11-10-v1"
}


module "monitoring" {
  source     = "/home/akaolisa/vertex-retail-search-full/terraform/modules/monitoring"
  project_id = var.project_id
  location   = var.region
  ui_host    = "google.com"
}
