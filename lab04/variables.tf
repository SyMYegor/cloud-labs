# Sadkovyi Yehor: вхідні змінні середовища варіанта 2
variable "project_name" {
  description = "Префікс імен усіх ресурсів"
  type        = string
  default     = "sadkovyi-02"
}

variable "docker_host" {
  description = "Адреса сокета Docker Engine"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "app_context" {
  description = "Шлях до теки з кодом і Dockerfile застосунку"
  type        = string
  default     = "../lab01"
}

variable "app_image_tag" {
  description = "Повне ім'я образу застосунку з тегом"
  type        = string
  default     = "sadkovyi-02-app:1.0.0"
}

variable "app_port" {
  description = "Порт хоста, на якому публікується застосунок"
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port > 1024 && var.app_port < 65536
    error_message = "Порт має бути в межах від 1025 до 65535."
  }
}

variable "db_image" {
  description = "Образ бази даних"
  type        = string
  default     = "postgres:16-alpine"
}

variable "db_name" {
  description = "Ім'я бази даних"
  type        = string
  default     = "appdb"
}

variable "db_user" {
  description = "Користувач бази даних"
  type        = string
  default     = "appuser"
}

variable "db_password" {
  description = "Пароль бази даних (навчальний)"
  type        = string
  sensitive   = true
}
