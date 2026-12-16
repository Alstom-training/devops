package com.example;

import com.sun.net.httpserver.HttpServer;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

public class App {
    static String status() {
        return "inventory-app 1.0.0 is running";
    }

    public static void main(String[] args) throws Exception {
        System.out.println(status());

        // Day 4 capstone: "serve" keeps the app running and answers HTTP requests on port 8080,
        // so Kubernetes can run it as a Deployment behind a Service. Without it, the app prints and exits.
        if (args.length > 0 && args[0].equals("serve")) {
            HttpServer server = HttpServer.create(new InetSocketAddress(8080), 0);
            server.createContext("/", exchange -> {
                byte[] body = (status() + "\n").getBytes(StandardCharsets.UTF_8);
                exchange.sendResponseHeaders(200, body.length);
                try (OutputStream out = exchange.getResponseBody()) {
                    out.write(body);
                }
            });
            server.start();
            System.out.println("serving on port 8080");
        }
    }
}
