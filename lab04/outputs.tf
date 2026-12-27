# Sadkovyi Yehor: вихідні значення інфраструктури ЛР 4 (з модулем webapp)
output "app_url" {
  description = "Адреса застосунку на хості"
  value       = "http://localhost:${var.app_port}"
}

output "container_names" {
  description = "Імена створених контейнерів"
  value       = [docker_container.db.name, module.webapp.container_name]
}

output "network_id" {
  description = "Ідентифікатор мережі Docker"
  value       = docker_network.app.id
}

output "database_url" {
  description = "Рядок підключення до бази даних"
  value       = local.database_url
  sensitive   = true
}
