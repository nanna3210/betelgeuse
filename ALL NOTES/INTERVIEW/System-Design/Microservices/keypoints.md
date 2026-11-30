---
notion_page_id: 3f5db6aa-17a8-8154-9557-c1c53ecb3a83
---
interservice communication -> feign client
external api communication ->webclient/restTemplate 
communication while security is there 
HttpEntity class 
RestTempalte class exchange method 
WebClient interface  LEC -71 ashok microservice
apigateway-> entrypoint (consist routing and filter )
service registry -> ms will register in service registry 
![screenshot 2023-12-08 063037.png](.assets/obsidian-1796022676920/prepare-microservice-files-Screenshot-2023-12-08-063037.png)
admin server --> ui   monitor and manage 
zipkin --> distributed log tracing 
![screenshot 2023-12-08 063733.png](.assets/obsidian-1796022676920/prepare-microservice-files-Screenshot-2023-12-08-063733.png)
yaml to properties class in spring boot
zipkin server and admin server 

 *feign client to access weather 
feign cleint practice*
question -> 
*changing log level without restarting the server-> admin servere*

api gateway -> filter and routing 
what is filter ? 
should you register with service registry for api gateway ?
api gateway vs zuulproxy .
apigateway dependency ->cloudgateway
@enableDiscoveryClient in apigateway
how to route in apigateway in yaml 
predicate Path  in route 
spring.cloud.gateway 
round robin mechanism load balancing 
**distributed cache **

	retrieving data from database is costlier  

* *global Exception Handling *









