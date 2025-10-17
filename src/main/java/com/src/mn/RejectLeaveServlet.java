package com.src.mn;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.src.dao.LeaveDaoImpl;
import com.src.model.User;

@WebServlet("/RejectLeaveServlet")
public class RejectLeaveServlet extends HttpServlet {

    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Verify admin session
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect("index.jsp");
            return;
        }

        User admin = (User) session.getAttribute("user");
        String adminName = admin.getName();
        
        // CRITICAL: Get active tab for persistence
        String activeTab = req.getParameter("activeTab");

        try {
            long leaveId = Long.parseLong(req.getParameter("leaveId"));
            String status = "REJECTED";

            // Update leave status in DB
            boolean updated = dao.updateLeaveStatus(leaveId, status, adminName);

            if (updated) {
                session.setAttribute("message", "Leave rejected successfully by admin.");
            } else {
                session.setAttribute("error", "Failed to reject leave. Please try again.");
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Error while rejecting leave: " + e.getMessage());
        }

        // CRITICAL: Set active tab before redirect
        if (activeTab != null) {
            session.setAttribute("activeTab", activeTab);
        }
        
        resp.sendRedirect("adminDashboard.jsp");
    }
}