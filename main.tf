terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
  required_version = ">= 1.0.0"
}

provider "docker" {}

resource "docker_network" "ia_network" {
  name   = "ia-network"
  driver = "bridge"
}

resource "docker_volume" "ollama_storage" {
  name = "ollama_storage"
}

resource "docker_volume" "webui_storage" {
  name = "webui_storage"
}

resource "docker_container" "ollama" {
  name  = "ollama"
  image = "ollama/ollama:latest"
  restart = "always"

  networks_advanced {
    name = docker_network.ia_network.name
  }

  ports {
    internal = 11434
    external = 11434
  }

  mounts {
    target = "/root/.ollama"
    source = docker_volume.ollama_storage.name
    type   = "volume"
  }
}

resource "docker_container" "webui" {
  name  = "open-webui"
  image = "ghcr.io/open-webui/open-webui:main"
  restart = "always"

  networks_advanced {
    name = docker_network.ia_network.name
  }

  ports {
    internal = 8080
    external = 3000
  }

  env = [
    "OLLAMA_BASE_URL=http://ollama:11434"
  ]

  mounts {
    target = "/app/backend/data"
    source = docker_volume.webui_storage.name
    type   = "volume"
  }

  depends_on = [
    docker_container.ollama
  ]
}

output "network_name" {
  value = docker_network.ia_network.name
}

output "ollama_container_id" {
  value = docker_container.ollama.id
}

output "webui_container_id" {
  value = docker_container.webui.id
}
