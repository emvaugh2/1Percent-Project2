## AWS Cloud Engineer

**Greetings! We'll be going over the tasks for Week 7 - Project 2 of the Cloud Engineering program. Lets get started!**

## Week 7 - Project 2: Action Steps
* Install Required Tools & Set Up AWS CLI Credentials
* Create the EKS Cluster & Verify Cluster Creation
* Install Helm, Deploy Microservices with HPA, & Verify Deployment
* Test Autoscaling Using Siege
* Connect to Your Wordpress Application

________________________

## Install Required Tools & Set Up AWS CLI Credentials

Welcome to our demonstration of Project 2: Deploying Microservices on Amazon EKS! This will be a compilation of all the skills we've recently developed so lets put in into action. So what is a microservice? A microservice is more of a design approach for breaking very large services into smaller, separated services that add back up to the larger service. Netflix is an "application" but it's really a large application (streaming TV media) that is comprised of a bunch of smaller services (DBs, cloud services, storage, etc). 

The advantage of microservices is it allows us to work on separate parts of a larger service individually. It also separates dependencies so if one thing breaks, the entire service doesn't go down. With microservices, we're able to containerize the larger service. 

In this project, we'll be using Elastic Kubernetes Service (EKS) which is a fully managed Kubernetes service. EKS allows AWS to handle deploying and maintaining the control plane (master node) which makes our job easier. We can focus on our containers instead of the underlying K8s infrastructure. 

Now, I deviated from the project a little bit. We were tasked with installing the AWS CLI, EKS commands (eksctl), kubectl, and Helm all on our local machine. My Dell laptop doesn't have the hardware resources to handle all of these installations so I opted to create a management jumpbox (mgmt) in AWS that will be the orchestrated of all of these commands so I can keep things clean and abstracted from my local machine.

The next deviation was using Terraform (TF) to provision all my infrastructure. I did this because I wanted to easily create and destroy my resources when I was finished with the project so I can keep the costs as low as possible. There were a lot of resources involved in this lab and I was afraid I wouldn't be able to keep track of everything outside of tagging them. 

The TF deployment prolonged this process but it was still fulfilling. Lets go over our TF deployment. I start with `terraform fmt -recursive`, `terraform validate`, and `terraform plan` to make sure my deployment would work. 

![TF fmt and validate](images/OnePercentWeek7Project2_Task1.png)


![TF plan](images/OnePercentWeek7Project2_Task2.png)

We're review at the end of this lab the problems I ran into regarding this deployment. It failed a few times at 35 minutes which was incredibly frustrating. Here's what the correct output should look like: 

![TF apply output](images/OnePercentWeek7Project2_Task3.png)

Now, lets SSH into our mgmt box and verify that we have both the AWS CLI and we're logged into AWS account. Use the Use `aws --version` to make sure you have the AWS CLI installed and use `aws sts get-caller-identity` to make sure you're logged into your AWS account. Now, how did I do this? The AWS Linux EC2 instance automatically has the AWS CLI installed. That's one of the reasons I did a mgmt jumpbox instead of installing it on my local machine. 

![Verifying AWS CLI and AWS Identity](images/OnePercentWeek7Project2_Task4.png)

How did I make sure the mgmt box automatically logged into my AWS account? I modified my TF EC2 instance module with AWS IAM resources to make sure it had that access. I created a mgmt_box role which had AdministratorAccess (I would lock this down more in prod), created an IAM instance for the EC2 instance to be able to use that role, and then created a resource block to attach the permissions to that role. It's a 3 part process because creating the role and attaching the permissions isn't enough. We also have to allow the EC2 instance to use that role. 

Once that's completed, the EC2 instance had Administrator Access and is able to cal the AWS profile information. Please review my EC2 instance module main.tf code to review the IAM policies. 

On to the EKS cluster!


## Create the EKS Cluster & Verify Cluster Creation

I stated in the previous section I automated all of my infrastructure deployment using TF so I also created the EKS cluster `enterprise-cluster` and node group `standard-workers` when my TF code deployed. Lets verify the cluster and nodes. Then, we'll review out EKS code. 

First, lets install `kubectl` to manage all of our EKS operations. I'll make a folder with the command you can run in order to install kubectl. Afterwards, lets make kubectl can talk to our AWS EKS resources using the command `aws eks update-kubeconfig --name enterprise-cluster`. Then, we'll run `kubectl config current-context` to check our cluster and `kubectl get nodes` to see our node group. 

![Kubectl install verification](images/OnePercentWeek7Project2_Task5.png)

Here's the output for when we run our commands. We should see 3 nodes since that's what we specificed in our TF code. Lets review that TF code while we're here. 

![EKS cluster and nodes verification](images/OnePercentWeek7Project2_Task6.png)

I created an additional module strictly for EKS so we could reuse our EC2, Security Group (SG) and VPC modules. Once again, I'll speak in the Personal Notes section as far as the issues I ran into deploying the TF code but I'll briefly comment on a few things that were issues. We needed Availability Zones (AZs) for our EKS deployment so I had to go back and create an additional private subnet. Then, I didn't realize the EKS nodes needed to talk to the internet for certain operations so I had to deploy a NAT gateway which became convoluted. I opted with just creating another public subnet since I already had an internet gateway (IGW). Each public subnet had to be in a different region. 

Next, there were additional IAM roles for both the cluster (control plane) and the worker nodes. Simplying creating them wasn't enough. Assign the cluster the EKS cluster policy and attach it to the resource. The worker nodes needed 3 policies attached to their resource. Also, within the resource, we were able to determine the min and max replicas & the update policy. One thing I had to go back and add was an EKS cluster admin policy to my jumpbox so it can run commands against the cluster. This lab made me implement a lot of IAM policies. 

![EKS module and IAM policies](images/OnePercentWeek7Project2_Task7.png)

For the sake of brevity, I'll speak more about this in the Personal Notes section. Lets move the Helm section of the project. 


## Install Helm, Deploy Microservices with HPA, & Verify Deployment

Lets get started with Helm! Now what is Helm? Helm is package manager for K8s. I think of Helm as keeping all of our pertinent K8s files like deployment, service, ingress, configmap, hpa, etc all in one place instead of us managing it all ourselves. Once we install Helm, we're going to create a directory for our Word Press microservice app, create a running instance of it, and then verify it's working. I'm going to note a few things before we get started. Helm is going to generate a values.yaml file that basically acts a variables file. This file will put all of parameters into the other important files like deployment and service. It's dynamic which just makes our job easier to do. Another thing is the Helm chart automatically creates an HPA file which the project stated we should create manually. There's not need for that. Now, lets install Helm. 


![Install Helm and view values.yaml file](images/OnePercentWeek7Project2_Task8.png)

Once that's installed and your create your Word Press Helm chart, navigate to the `wordpress` tree and vim into your values.yaml file. Here are some of the things I altered in the file:

- I changed the image to wordpress and the tag to "latest"
- I changed the service type to LoadBalancer
- I updated the resources section. I believe I also removed the {} from this section as well
- I completed commented out the Probe section
- I updated the autoscaling section which I'll review in the HPA section of this project. 

![View values.yaml file](images/OnePercentWeek7Project2_Task9.png)

Make sure you use `helm template <instance-name> .` to make sure your formatting is correct. You must be in your helm directory (wordpress in our scenario) to make sure you get the correct output. 

![helm template check](images/OnePercentWeek7Project2_Task10.png)

Once you make sure your syntax is working properly, it's time to create the K8s deployment for our wordpress Helm chart. Run `helm install wordpress-prod .` to get this started. The naming is arbitrary but make sure you reference the Helm chart you want to create the deployment from. Afterwards, you can use `helm status` to see if our deployment worked and I also used `kubectl get endpoints` to make sure our deployment was reachable. 

![helm install and endpoints](images/OnePercentWeek7Project2_Task11.png)

If you run `kubectl get svc`, you'll see that our Word Press deployment has an AWS ELB public endpoint URL. You can test if the Word Press site is up by either curling to that site or putting the site in your web browser. I did both but here's the web browser output:

![kubectl get svc](images/OnePercentWeek7Project2_Task12.png)

![Word Press website verification](images/OnePercentWeek7Project2_Task13.png)

Now, we ran into a DB issue because we never created a DB for the website but that's okay. If we would've created one, we would've reached the same web page as we did in the previous project. This confirms our deployment is working! So lets make sure our HPA set up is working last but not least. 


## Test Autoscaling Using Siege

One of the great things about K8s container orchestration is that if one of our pods or nodes is having a difficult time, we can replace it or scale up another resource to balance the load. We went over this already in our K8s lab but we're going to test our Horizontal Pod Autoscaler (HPA) function to make sure our deployments spins up another pod once we reach 20% CPU Utilization rate. 

In our values.yaml file, we defined our autoscaler section as enabled, minReplicas: 1, maxReplicas: 5, and to start when our pod gets to 20% utilization rate. So we should see more pods come up once we hit that 20% mark. How do we test this?

Lets first start by observing our current environment. Since the Word Press site isn't being used, we should realistically only have 1 pod running right now. Use the following commands to see the current environment:

`kubectl get pods`
`kubectl get demployments`
`kubectl get hpa`

These commands will show that you have 1/1, 2/2, 3/3, etc pods running for a microservice. HPA will also show you the percent utilization. Before you're apple to see if, you need to install a metric server. 

![Pod environment before stress test](images/OnePercentWeek7Project2_Task14.png)

Notice how in the HPA command, the cpu: line says <unknown>. We'll be able to see the percentage once we install the metric server. 

![Metric server installation ](images/OnePercentWeek7Project2_Task15.png)

It may take a second for the metric server to spin up but once it does, run the HPA command again and you should see a percentage instead of unknown. Now, we can start testing siege. 

![HPA metric verification](images/OnePercentWeek7Project2_Task16.png)

What is siege? Siege is a load-testing tool that simulates a bunch of users hitting your application. It's actually a Linux application so we're going to use a very small Ubuntu container spun up on our K8s deployment to run the tests. Verify that the pod was spun up using `kubectl get pods` and then connect into it using `kubectl exec -it siege -- bash` which is very similar to our Docker command, isn't it?

![Siege pod](images/OnePercentWeek7Project2_Task17.png)

Once you're in your siege pod, run `apt update` and `apt install siege -y` to get the Linux tool. Verify it's on your pod using `siege --version`.


![Siege install verification](images/OnePercentWeek7Project2_Task18.png)

Before we run our load test, lets create a real-time monitoring session of our pods. Open another terminal to your mgmt box, get the Word Press endpoint using `kubectl get svc`, and then run `kubectl get hpa -w`. This will create the real-time monitoring session. Essentially, we should see the utilization increase and the pods should also increase. 

![HPA real-time monitoring session](images/OnePercentWeek7Project2_Task19.png)

Now lets go back to our siege pod and run the siege command. The -c flag says simulate 250 users. The -t flag says simulate this for 10 minutes. We're using HTTP since we're on port 80 and also insert our Word Press URL. 

![Siege command](images/OnePercentWeek7Project2_Task20.png)

Notice how the number of replicas scales up to 3 once our CPU utilization % went to 51%. Our threshold was 20% so once we reach 40%, we should have at least 3 replicas. 

![HPA exercise confirmation](images/OnePercentWeek7Project2_Task21.png)

You can also verify the existence of the additional pods using `kubectl get pods` and `kubectl get deployments`. 

![Additional pods confirmatino](images/OnePercentWeek7Project2_Task22.png)

This confirms our loading test! 

## Connect to Your Wordpress Application

We already showed our Word Press site is up and running. We need to connect it to a DB backend but that's not really the point of this project so I'll leave it here. 

![Word Press website verification](images/OnePercentWeek7Project2_Task13.png)

That completes Project 2! Congratulations. You really know Kubernetes. 

## Personal Notes

This project was riddled with so many obstacles. I previously spoke on many of them with the IAM access. I'll leave some space here to further elaborate on it because there was also a mgmt box authentication issue that I don't believe I discussed above. 

Once we actually did reach the Helm part of the project, I ran into a few deployment issues. I utilized `kubectl get deployments <wordpress-pod>` to check the events of the deployment. This is like the log equivalent for the pod, not the application the pod is running. The first issue I ran into was an ImagePullLoop or something like that. Apparently, Helm couldn't pull the wordpress image because it was forced to retrieve version 1.16.0 or something similiar. I had to change the tag in the values.yaml file to "latest" and this fixed the issue. Once the values.yaml file updated, we updated the Helm deployment and tried again. We ran into an ImageCrash type of error message. We looked at the events again and noticed the probes were saying the pods weren't alive or something similar to that. I figured we would need to comment out the probe section because that's usually what probes do. They stop deployments or make alerts if something is off. Once we commented out that section and updated the Helm chart again, the deployment worked but I still didn't get an endpoint for some reason. I forgot what the workaround for this was. I think I just uninstalled Helm and reinstalled it. Then deployed my microservice again. Then I got the endpoint

That's when everything started working and I had to jump over to my siege pod. The first siege pod I tried to spin up didn't work. Well, that's not true. I wasn't able to update the packages and install siege. It was something to that nature so we switched to an Ubuntu image instead. Siege worked after that. I also had to up the siege load to spin up more replicas because the project initially called for a 50% CPU utilization rate. That was too high for siege since the Word Press site dropped a lot of traffic as it showed a DB error. There wasn't much load to put on the website. So I did get one additional replica to spin up but that's also why I decreased the threshold to 20%. 

I also forgot to destroy my deployment over the weekend and it ate up $10 just sitting idle. This is why I put everything in Terraform so I wouldn't have this issue. Another thing was many of these kubectl commands start to sound the same. Nods, pods, deployment, svc, hpa, etc. There's a lot you can do here and it was interesting seeing kubectl act like docker or podman in spinning up a container instance. All in all this was a very insightful project. 
