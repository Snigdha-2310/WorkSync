package com.src.webservices;

import javax.ws.rs.GET;
import javax.ws.rs.Path;
import javax.ws.rs.PathParam;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;
import com.src.dao.LeaveDaoImpl;
import com.src.dao.LeaveDaoInterface;

import java.util.HashMap;
import java.util.Map;

@Path("/admin")
public class MyResource {

    private LeaveDaoInterface ldao = new LeaveDaoImpl();

    /**
     * ✅ REST API to get base salary of a user by empId
     * Example: GET /LeaveManagementSystem/api/admin/baseSalary/EMP001
     * Response: { "empId": "EMP001", "baseSalary": 60000 }
     */
    @GET
    @Path("/baseSalary/{empId}")
    @Produces(MediaType.APPLICATION_JSON)
    public Map<String, Object> getUserBaseSalary(@PathParam("empId") String empId) {
        Map<String, Object> response = new HashMap<>();
        try {
            int salary = ldao.getUserBaseSalary(empId);
            response.put("empId", empId);
            response.put("baseSalary", salary);
        } catch (Exception e) {
            response.put("error", "Unable to fetch base salary: " + e.getMessage());
        }
        return response;
    }
}
