
Virtualization in software development

Author: András Szabolcs Nagy

# Introduction

In this course, we will learn:

1. what is operating-system-level virtualization or container-based virtualization,
1. what are the currently available OS level virtualization technologies,
1. how recent technologies can be used in software development,
1. the docker technology.

# Operating-system-level virtualization

There are many types and subtypes of virtualization, from which the most common one is the platform level virtualization.
Platform level virtualization runs a whole operating system on a virtualization software as shown on figure 1.
Just think about VMware Player, Oracle VirtualBox, DOSBox or any hyper-visors (operating system for running virtual machines) such as VMware ESXi or Hyper-V to name the most popular technologies.

![Platform level virtualization](docker/vm.png)

[source](https://www.docker.com/whatisdocker)

Operating-system-level virtualization *uses the same kernel* as the host operating system as shown on figure 2.
These operating systems, which share the same kernel are called (software) containers.
Applications can be installed and can be run in the same way as on a full operating system.

![Operating system level virtualization](docker/container.png)

[source](https://www.docker.com/whatisdocker)

Advantages of OS level virtualization:
* Has minimal overhead.
* Uses less storage.
* -> Scales well if dozens or hundreds of guests are needed.
* Updates, modifications to the host will be instantly applied to the guests as well.

Disadvantages
* The guest OS cannot differ from the host OS in kernel level, even in kernel version.
* A concrete OS virtualization technology is heavily OS dependent.

# Docker

![Docker logo](docker/Docker-logo.png)

[Docker](http://docker.com) is an emerging, [open-source](https://github.com/docker) OS level virtualization technology primarly for Unix systems and is written in the Go programming language.
Installing it needs a few commands but there is an [official script](https://get.docker.com) which takes care of everything (upgrades docker if already installed). 
It is recommended to download and execute it right away.
You can check if you have the latest docker with the `docker version` command (1.12.2 as of October 2016).

Docker is also available for Windows and for Mac with the Docker Toolbox.
It uses Oracle VirtualBox to run a lightweight Linux virtual machine called Docker VM, which is specifically designed to run Docker (indeed, it has higher overhead on Windows) but seamlessly integrates into Windows with a client.
For more details look at the [documentation](https://docs.docker.com/installation/windows).

In 2016 Docker released Docker for Windows and Docker for Mac.
They no longer use VirtualBox, rather Hyper-V on Windows and xhyve on Mac.

## Basics in bulletpoints

* Docker runs as a daemon in the background.
* Every command starts with the `docker` keyword.
* An **image** is a blueprint for starting a **container**.
* Multiple containers can run from the same image at the same time.
* `docker images` lists the available images.
* `docker ps [-a]` lists the containers and their status.
* You can `pull` images from the Docker Hub repository, e.g. `docker pull ubuntu` will download an image called ubuntu.
* `docker run [image-name]` will `create` and `start` a new container (also pulls the image if not present).
* A container will preserve the changes made to it if the container is stopped and started again.
* Images can be preconfigured and shared via a text file called **Dockerfile**.
* Images are built on top of each other, called **layers**.
* Each image and container has a unique hexadecimal ID.

Please also go through [this getting started tutorial](https://docs.docker.com/linux/started/).
If you can, do the instructions and try out Docker.



## Configure a Docker image

A Docker image can be created with a configuration file called _Dockerfile_. Please read [this tutorial](https://docs.docker.com/linux/step_four/) to understand its structure, if haven't already done so.

You can find the full reference [here](https://docs.docker.com/reference/builder/).
You may need it through out the laboratory.

Also you may want to check the [best practices](https://docs.docker.com/articles/dockerfile_best-practices/) when writing a _Dockerfile_.

## Docker Hub

At [Docker Hub](https://hub.docker.com) you can share these configuration files with others.
It's worth to explore a bit what images are available publicly.
For example there are images for a simple Ubuntu with only Java installed or even complete LAMP servers.
Also you can check their _Dockerfiles_ on-line and learn from them.

## Set up a WordPress website with MySQL and phpMyAdmin in two minutes using Docker

```
docker run --name db -e MYSQL_ROOT_PASSWORD=1234 -e MYSQL_DATABASE=wordpressdb -d mysql
docker run --name ws -e WORDPRESS_DB_PASSWORD=1234 -e WORDPRESS_DB_NAME=wordpressdb --link db:mysql -p 127.0.0.2:80:80 -d wordpress
docker inspect db
docker run --name dbadmin -e MYSQL_ROOT_PASSWORD=1234 -e PMA_HOST=<INSERT THE IP ADDRESS HERE> --link db -p 127.0.0.3:80:80 -d phpmyadmin/phpmyadmin
```

You can reach your WordPress website by typing the IP address 127.0.0.2 to your browser.
Similarly phpMyAdmin will bee reachable at 127.0.0.3.

# Why use these technologies

The followings are from [this](http://martinfowler.com/articles/microservices.html) post. It's worth reading at least the titles.

In short, the **microservice** architectural style is an approach to develop a single application as a suite of small services, each running in its own process and communicating with lightweight mechanisms, often an HTTP API.
These services are built around business capabilities and independently deployable by fully automated deployment machinery.
There is a bare minimum of centralized management of these services, which may be written in different programming languages and use different data storage technologies.

Advantages over a monolithic architecture
* Flexibility: services (components) are independently deployable, replaceable and upgradeable.
* Services organized around business capability. Consequently the teams are cross-functional, including the full range of skills required for the development (e.g. user-experience, database, and project management).
* Services are more like products rather than projects.
* Better fault tolerance if services designed to tolerate the failure of other services.


Limitations, best practices
* If the components do not compose cleanly, then all you are doing is shifting complexity from inside a component to the connections between components.
* Remote calls are more expensive than in-process calls, and thus remote APIs need to be coarser-grained, which is often more awkward to use.
* You shouldn't start with a microservices architecture. Instead begin with a monolith, keep it modular, and split it into microservices once the monolith becomes a problem.


Fun quote from Melvyn Conway, 1967: any organization that designs a system (defined broadly) will produce a design whose structure is a copy of the organization's communication structure.

Docker-like frameworks make a microservices architecture easy to deploy and maintain and is useful in many areas, for example:

* Development environment: developers may only need to execute a docker command to get a full development environment of a project or to get a test data base up and running on their machine.
* Test environment for integration test. 
* Production environment: after integration test, the images can be deployed in production environment with the same process.


![Docker in test then production environment](docker/docker-in-production.png)
[source](https://blog.giantswarm.io/getting-started-with-docker-and-meanjs/)




# Aim of this laboratory

In previous laboratories, you created a distributed version of the running example using Akka, Thrift and RabbitMQ.
In this laboratory, you can choose any of these solutions to start with.
The aim of the laboratory is to get that code deployable with Docker, hence write a proper Dockerfile.
You may put a good use of this [Docker cheat sheet](https://github.com/wsargent/docker-cheat-sheet#dockerfile).

**To finish the laboratory** you have to write a Dockerfile, write a script that builds and runs the docker image and write a documentation. Don't push the Dockerfile to the public Docker Hub!
Please provide some details on what was the main steps you took in finishing the laboratory, what were the difficulties you had to face and how to build and run your docker image(s).
Also provide brief comments where needed in the Dockerfile and in the script.
We will try out your docker images, hence make sure it works perfectly.

**To get a full grade**, you have to separate your services into at least two containers.

**Not required for full grade (1)**: Use [Docker Compose](https://www.docker.com/docker-compose) to manage your containers as one container.

**Not required for full grade (2)**: Make the configuration parameterizable with any input (string, text file) or make it usable by running it in detached mode.

# Related technologies

## Windows

*[Spoon](https://spoon.net)* is similar to Docker but is native to Windows, very different in the details (as Unix and Windows kernels are different) and isn't open-source, while it also has free services, like an image registry (similar to Docker Hub). If you are interested, check [this](https://spoon.net/docs/getting-started/spoon-and-docker) out.

*VMware ThinApp* is also an OS level virtualization technology for Windows but it's a fully commercial product and has no free solution/service.

Microsoft also has its own technology called Microsoft AppV.

## Unix

Just to name a few: FreeBSD jail, LXC (Docker used to build on this technology), Linux-VServer, OpenVZ, Solaris Containers.

## Other

[Vagrant](https://www.vagrantup.com/) has very similar services you have learnt in Docker but it works with platform level virtualization (by default with Virtual box, but can work with VMware too with commercial plugins).


# Questions

1. What is the difference between the platform and OS level virtualization?
1. In what language Docker is written?
1. What is the difference between a container and an image?
1. List 3 Docker commands and tell what they do!
1. What is the Dockerfile?
1. What is the purpose of the ADD and EXPOSE commands?
1. What is Docker Hub?
1. What is a layer?
1. What are microservices?
1. Where can you use Docker effectively?