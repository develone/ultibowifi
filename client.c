#include <stdio.h>
#include <sys/socket.h>
#include <netinet/in.h>
 
#include <string.h>
 
int main() {
    int clientSocket;
    
    char buffer[1024];
    struct sockaddr_in serverAddr;
    const char *toserver = "Hello from client";
    // Create socket
    clientSocket = socket(PF_INET, SOCK_STREAM, 0);
    
    uint16_t host_port = 5000;
    printf("0x%x \n",host_port);
    
    // Set server address
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_port = htons(host_port); // same port as server
    serverAddr.sin_addr.s_addr = inet_addr("192.168.12.237"); // localhost

    // Connect to server
    if (connect(clientSocket, (struct sockaddr *)&serverAddr, sizeof(serverAddr)) == -1) {
        printf("Connection failed\n");
        return 1;
    }else printf("Connection ok\n");
    
    send(clientSocket, toserver, strlen(toserver), 0);
    printf("Reply sent to client.\n");

    // Receive message from server
    recv(clientSocket, buffer, sizeof(buffer), 0);
    printf("Message from server: %s\n", buffer);

    close(clientSocket);
    return 0;
}

