package com.src.webservices;

import javax.ws.rs.ApplicationPath;
import javax.ws.rs.core.Application;

/**
 * This class activates JAX-RS in your project.
 * It tells Tomcat: “All REST endpoints live under /api/*”
 *
 * Example:
 *   @ApplicationPath("/api")
 *   @Path("/admin")
 *   public class MyResource { ... }
 *
 * → Full URL:
 *   http://localhost:8080/WorkSync3/api/admin/baseSalary/EMP001
 */
@ApplicationPath("/api")
public class RestApplication extends Application {
    // No need to override anything.
    // Jersey automatically scans your project for classes annotated with @Path.
}