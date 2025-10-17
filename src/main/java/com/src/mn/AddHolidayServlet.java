package com.src.mn;

import java.io.IOException;
import java.time.LocalDate;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.src.dao.LeaveDaoImpl;

@WebServlet("/addHoliday") 
public class AddHolidayServlet extends HttpServlet {
    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        // Tab persistence: Read the active tab ID from the hidden form field
        String activeTab = req.getParameter("activeTab");

        String dateStr = req.getParameter("holidayDate");
        String desc = req.getParameter("description");

        if (dateStr == null || dateStr.isEmpty()) {
            req.getSession().setAttribute("error", "Select a date for the holiday.");
            
            // Set tab before redirecting
            if (activeTab != null) req.getSession().setAttribute("activeTab", activeTab);
            resp.sendRedirect("adminDashboard.jsp");
            return;
        }

        try {
            LocalDate date = LocalDate.parse(dateStr);
            boolean ok = dao.addHoliday(date, desc); // This method now checks for duplicates in DAO
            
            if (ok) {
                req.getSession().setAttribute("message", "Holiday added successfully for " + date);
            } else {
                // This branch is hit if the DAO prevents a duplicate entry
                req.getSession().setAttribute("error", "Failed to add holiday. A holiday already exists on " + date);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.getSession().setAttribute("error", "Error processing holiday request.");
        }
        
        // CRITICAL: Set tab ID back into the session before redirect
        if (activeTab != null) {
            req.getSession().setAttribute("activeTab", activeTab);
        }
        
        resp.sendRedirect("adminDashboard.jsp");
    }
}
