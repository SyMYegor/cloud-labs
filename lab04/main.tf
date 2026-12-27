# Sadkovyi Yehor: конфігурація середовища для варіанта 2 (після винесення модуля webapp)
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.5"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

# Ізольована мережа: контейнери бачать одне одного за іменем
resource "docker_network" "app" {
  name   = "${var.project_name}-net"
  driver = "bridge"
}

# Іменований том для даних бази - переживає видалення
# контейнера, але не переживає terraform destroy
resource "docker_volume" "db_data" {
  name = "${var.project_name}-db-data"
}

# Образ бази даних завантажується з реєстру
resource "docker_image" "db" {
  name         = var.db_image
  keep_locally = true
}

resource "docker_container" "db" {
  name    = "${var.project_name}-db"
  image   = docker_image.db.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name    = docker_network.app.name
    aliases = ["db"]
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user}"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }
}

# Sadkovyi Yehor: виклик модуля вебзастосунку та блоки переміщення стану
module "webapp" {
  source = "./modules/webapp"

  name          = "${var.project_name}-app"
  image_tag     = var.app_image_tag
  build_context = abspath(var.app_context)
  network_name  = docker_network.app.name
  external_port = var.app_port
  env           = ["APP_PORT=8080", "DATABASE_URL=${local.database_url}"]

  depends_on = [docker_container.db]
}

moved {
  from = docker_image.app
  to   = module.webapp.docker_image.this
}

moved {
  from = docker_container.app
  to   = module.webapp.docker_container.this
}

locals {
  database_url = format(
    "postgres://%s:%s@db:5432/%s",
    var.db_user, var.db_password, var.db_name
  )
}

resource "local_file" "inventory" {
  filename        = "${path.module}/generated/inventory.md"
  file_permission = "0644"
  content         = <<-EOT
    # Середовище ${var.project_name}

    Мережа:     ${docker_network.app.name}
    Том:        ${docker_volume.db_data.name}
    Образ БД:   ${var.db_image}
    Образ app:  ${var.app_image_tag}
    Порт хоста: ${var.app_port}
  EOT
}
