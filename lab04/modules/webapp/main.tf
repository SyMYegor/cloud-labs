# Sadkovyi Yehor: модуль розгортання вебзастосунку
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.5"
    }
  }
}

resource "docker_image" "this" {
  name = var.image_tag

  build {
    context = var.build_context
    tag     = [var.image_tag]
  }

  triggers = {
    dockerfile = filesha256("${var.build_context}/Dockerfile")
  }
}

resource "docker_container" "this" {
  name    = var.name
  image   = docker_image.this.image_id
  restart = "unless-stopped"
  env     = var.env

  ports {
    internal = 8080
    external = var.external_port
  }

  networks_advanced {
    name    = var.network_name
    aliases = ["app"]
  }
}
