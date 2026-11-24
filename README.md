# CS454 Project 3 


## Prerequisites
- Docker Desktop
- Terraform
- curl

 
## Part A:) Declare and Provision 

```bash
docker build -t cs454-project3-api:1.0 ./app
```

## Part B:) Parameterize and Evolve 

Likely a placeholder/draft:

To see what happens during a change, I decided to change the "host_port" value (within the "terraform.tfvars" file) from 8080 to 8081. Pretty much, this changes the external port that is used to access the HTTP API without changing the internal port (3000). 

I then ran terraform plan, which noted that there would need be a forced replacement for the API container (docker_container.api), but the Redis container and Redis volume would not need to be changed since their configurations were not changed. 

Running terraform apply shows that the API was accessible through http://localhost:8081, and was still able to communicate with Redis without trouble.

Running "curl http://localhost:8081" shows that the redisCount value was not reset and continues to count upwards from the previous value (in the screenshot, it has gone from the previous value of 3 up to 4), and that the localCount value was reset (instead of being 4 like redisCount, it is 1 now). 

Running docker ps also shows that the project3-dev-api container was remade, while the project3-dev-redis remains the same. This can be seen by looking at the difference between times in the "STATUS" column. 

## Part C:) State, Persistence, and Lifecycle


## Part D:) Engineering Explanation
Screenshots and actual explanations will be added soon, I swear!


## Part E:) Evidence and Repository Hygiene

