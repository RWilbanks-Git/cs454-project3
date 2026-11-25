# CS454 Project 3 


## Prerequisites
- Docker Desktop (Make sure it is open/running before starting!)
- Terraform (Version 1.5.0 or later)
- curl
//////////////////////////////////////////////////////////////////////////////////////////////////
## General Walkthrough Draft
### Stuff For Part A

First, build the application using the following:
```bash
docker build -t cs454-project3-api:1.0 ./app
```

In this repository, only a ".example" file was given to help avoid any potential privacy concerns from the creator. We want a ".tfvars" file, so we will copy the contents of the ".example" file into a new ".tfvars" file. 
Use the following to copy the contents into a new ".tfvars" file:
```bash
Copy-Item .\terraform.tfvars.example .\terraform.tfvars
```

Let's start by initializing Terraform:
```bash
terraform init
```
You should be able to see a ".terraform" folder in your directory now (if this ran as expected).

Now, let's format and validate the Terraform files: 
```bash
terraform fmt
terraform validate
```

Let's take a look at what Terraform wants to create/change at the moment:
```bash
terraform plan
```
Now, apply the changes mentioned in "terraform plan" using the following:
```bash
terraform apply
```
PowerShell/Terminal will ask if you would like to perform these actions. 
Reply specifically with "yes" (no quotes) as it requests in order to continue. 

After everything finishes, the changes mentioned in "terraform plan" should have been made. 

Now let's take a look at the the address we're going to use to access the API (should be http://localhost:8080), and test it out with curl:
```bash
terraform output
curl http://localhost:8080
```
In my evidence file, I have already run it once before, so my "localCount" and "redisCount" values are both at 2, but, if this is the first time running this, both should be at 1 and continue to count upwards as you use it (things will change a bit in a minute when we start messing with files though). 




//// END OF PART A (I think)
//// START OF PART B (I think)

Now, let's mess with the files a bit and see what happens.
To be more specific, let's check and see what happens if we change the the value of an input variable that is used/referenced by the "outputs.tf" file. 
Here, the "terraform.tfvars" file (or whatever you named your copy of the "terraform.tfvars.example") contains an input variable named "host_port", which has the value of 8080 by default. That value (the 8080) is used to determine what port is used to access the API  (you can see this in what we ran with curl earlier (http://localhost:8080)). 

Change the host_port value in "terraform.tfvars" to a different value (I picked 8081) before continuing.
Since we changed an important value, let's see how terraform plans to deal with it, and apply said changes. Once again, you will need to reply "yes" when running "terraform apply". Also, check the output to ensure that a change was made (it should include the changed port number (8081 instead of 8080 for me)). 
```bash
terraform plan
terraform apply
terraform output
```

Use curl to look for any changes that might've been made due to changing the input value.
```bash
curl http://localhost:8081
```

If done correctly, you should notice that the "localCount" value seems to have been reset, while the "redisCount" has not. This is because the API container had to be replaced due to a change in port mapping due to us changing the port value of "host_port" from 8080 to 8081 (or whatever you changed it to). The reason why the redis container did not have to be replaced is because the change in port had no direct affect on the redis container or how it is meant/intended to run.
If you want a better look at how the API container had to be replaced and the redis container did not, you can run "docker ps" and compare the current "CREATED" and "STATUS" values between the two containers:
```bash
docker ps
```


// I believe this is the END OF PART B
// STARTING PART C

To take a look and see what Terraform believes it owns, we can take a look at its state list:
```bash
terraform state list
```
Results should look similar, if not identical, to the screenshot below.

<img width="943" height="182" alt="13 ) docker_state_list" src="https://github.com/user-attachments/assets/5519d5d2-c216-4b27-9c08-16c5a2eb340d" />


To replace an application-container, we can run the following: 
```bash
terraform apply -replace="docker_container.api
```
The name mentioned is taken from the results from "terraform state list".
To check and/or prove that the Redis container survived the change and still works as before, we can run the following:
```bash
docker ps
curl http://localhost:8081
```


An explanation for what would be needed to show Redis durability across replacement of the Redis container, the difference of configuration and state, and what happens if a resource is changed manually outside Terraform can be found in the /////////////Extra Questions & Answers File (name will likely change)/////////////////////

When finally done with resources, we can use "terraform destroy" to destroy the project, then check to make sure everything was destroyed by using "docker ps" to check for containers, and/or "terraform state list" to see if anything remains for terraform. It is a good idea to check that none of the resources used (especially ones like "redis:7-alpine") are being used by any older projects or containers, as you are likely to get an error if so (this happened to me on one of my first attempts). 
```bash
terraform destroy
docker ps
terraform state list
```



##








////////////////////////////////////////////////////////////////////////////////////////////////
## Part B:) Parameterize and Evolve 

Likely a placeholder/draft:

To see what happens during a change, I decided to change the "host_port" value (within the "terraform.tfvars" file) from 8080 to 8081. Pretty much, this changes the external port that is used to access the HTTP API without changing the internal port (3000). 

I then ran terraform plan, which noted that there would need be a forced replacement for the API container (docker_container.api), but the Redis container and Redis volume would not need to be changed since their configurations were not changed. 

Running terraform apply shows that the API was accessible through http://localhost:8081, and was still able to communicate with Redis without trouble.

Running "curl http://localhost:8081" shows that the redisCount value was not reset and continues to count upwards from the previous value (in the screenshot, it has gone from the previous value of 3 up to 4), and that the localCount value was reset (instead of being 4 like redisCount, it is 1 now). 

Running docker ps also shows that the project3-dev-api container was remade, while the project3-dev-redis remains the same. This can be seen by looking at the difference between times in the "STATUS" column. 
