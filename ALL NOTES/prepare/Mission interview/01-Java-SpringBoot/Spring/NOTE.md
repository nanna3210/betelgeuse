---
notion_page_id: 3f5db6aa-17a8-81b9-90c4-d273f82f7071
---
#### paas iaas saas
paas -> elastic beanstalk
iaas => vms ec2 
saas => salesforce , CRM 
#### observability and performance monitoring
#### spring batch
#### 12 factor app
	The 12 factors that define a 12-factor app are as follows:

1. Codebase: Each application should have a single codebase tracked in a version control system, promoting code visibility and collaboration.
    
2. Dependencies: Application dependencies should be explicitly declared and isolated, allowing for reproducible builds and easy management of dependencies.
    
3. Configurations: Configuration settings should be stored in the environment and not hard-coded in the application code, allowing for easy configuration management across different environments.
    
4. Backing Services: External services, such as databases, message queues, or caching systems, should be treated as attached resources and accessed through well-defined APIs, enabling easy replacement and scaling of these services.
    
5. Build, Release, Run: Build, release, and run stages should be separate and well-defined processes. This allows for reproducible builds, atomic deployments, and easy rollbacks.
    
6. Processes: Applications should be executed as stateless processes, with all the necessary data stored in the backing services. This allows for easy scalability and fault tolerance.
    
7. Port Binding: Applications should be self-contained and should export services through a well-defined interface, such as HTTP, and bind to a port dynamically assigned by the execution environment.
    
8. Concurrency: Applications should be designed to scale horizontally by employing a process model that allows multiple concurrent instances. These instances should be able to share nothing and communicate via services or message passing.
    
9. Disposability: Applications should be designed for easy and fast startup and shutdown, enabling efficient scaling, high availability, and resilience in dynamic environments.
    
10. Dev/Prod Parity: The development, staging, and production environments should be as similar as possible to reduce deployment-related issues and ensure consistency across environments.
    
11. Logs: Applications should treat logs as event streams, outputting them to the standard output. This allows for better visibility, centralization, and aggregation of logs.
    
12. Admin Processes: Administrative tasks, such as database migrations or one-time scripts, should be treated as one-off processes, separate from the main application codebase.
    

Following the 12-factor app principles promotes portability, scalability, maintainability, and ease of collaboration in building and deploying cloud-native applications. It provides a framework for designing applications that are well-suited for modern cloud environments and can easily adapt to changing requirements