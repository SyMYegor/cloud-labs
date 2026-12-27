# Sadkovyi Yehor: вихідні значення модуля webapp
output "container_name" {
  value = docker_container.this.name
}

output "image_id" {
  value = docker_image.this.image_id
}
