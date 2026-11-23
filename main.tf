
# Use the Docker provider declared in versions.tf to provision the existing
# application with Redis. Do not use docker compose up for the submitted stack.
#


# Requirements:
#   1. A private Docker network shared by the API and Redis.
#   2. A named Docker volume for Redis data.
#   3. A Redis 7-alpine image and running Redis container attached to the network.
#   4. The prebuilt cs454-project3-api:1.0 image and running API container.
#   5. API environment: REDIS_HOST must resolve to the Redis container on
#      the shared Docker network; SERVICE_NAME can identify your environment.
#   6. Publish only the API's internal port 3000 to var.host_port.
#   7. No Redis host port publication.
#
# Consult Exercise 06 for Terraform resource syntax and lifecycle.


#
# TODO: docker_network
resource "docker_network" "project_network" {
  name = "project3-${var.environment}-network"
}


#
# TODO: docker_volume
resource "docker_volume" "redis_data" {
  name = "project3-${var.environment}-redis-data"
}


#
# TODO: docker_image for Redis (and/or the prebuilt API image)
resource "docker_image" "redis" {
  name = "redis:7-alpine"
}

#
# TODO: docker_container for Redis, with its /data volume mount
resource "docker_container" "redis" {
  name = "project3-${var.environment}-redis"
  image = docker_image.redis.image_id

  networks_advanced {
    name = docker_network.project_network.name
  }

  volumes {
    volume_name = docker_volume.redis_data.name
    container_path = "/data"
  }
}

#
# TODO: docker_container for the API, with environment and port mappings
resource "docker_container" "api" {
  name = "project3-${var.environment}-api"
  image = "cs454-project3-api:1.0"

  env = [ 
    "PORT=3000", 
    "SERVICE_NAME=project3-${var.environment}-api",
    "REDIS_HOST=project3-${var.environment}-redis",
    "REDIS_PORT=6379"
  ]

  networks_advanced {
    name = docker_network.project_network.name
  }

  ports {
    internal = 3000
    external = var.host_port
  }
  depends_on = [docker_container.redis]
}

#
# NOTE: An API container depends on Redis DNS availability and eventual
# readiness. Explain startup ordering / retry behavior in your README.
