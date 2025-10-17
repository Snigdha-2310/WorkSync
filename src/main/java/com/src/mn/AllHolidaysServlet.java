package com.src.mn;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.src.dao.LeaveDaoImpl;

// CRITICAL: New WebServlet mapping for fetching all holidays
@WebServlet("/api/holidays/all") 
public class AllHolidaysServlet extends HttpServlet {
    
    // Note: LeaveDaoImpl must be available in the classpath
    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        
        try {
            // Use the newly added DAO method to get all future/current distinct holidays
            List<LocalDate> holidays = dao.getAllDistinctHolidays();
            
            // Convert list of LocalDate objects to JSON array of date strings
            String json = holidays.stream()
                                 .map(LocalDate::toString)
                                 .collect(Collectors.joining("\",\"", "[\"", "\"]"));
                                 
            resp.getWriter().print(json);
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error fetching holidays.");
            resp.getWriter().print("[]");
        }
    }
}