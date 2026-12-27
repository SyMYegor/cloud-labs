# Sadkovyi Yehor: вхідні змінні модуля webapp
variable "name" {
  description = "Ім'я контейнера застосунку"
  type        = string
}

variable "image_tag" {
  description = "Ім'я образу з тегом"
  type        = string
}

variable "build_context" {
  description = "Абсолютний шлях до контексту складання"
  type        = string
}

variable "network_name" {
  description = "Ім'я мережі Docker"
  type        = string
}

variable "external_port" {
  description = "Порт хоста"
  type        = number
  default     = 8080
}

variable "env" {
  description = "Змінні середовища у форматі KEY=VALUE"
  type        = list(string)
  default     = []
}
